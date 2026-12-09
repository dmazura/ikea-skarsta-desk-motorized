#pragma once
// ============================================================================
// SKARSTA desk controller - pure C++ state machine (no ESPHome dependencies).
//
// ESPHome only feeds Inputs every ~20 ms and applies Outputs (PWM duty + DIR).
// Keeping the logic here makes it unit-testable on a PC:
//     c++ -std=c++17 -I firmware firmware/test/sim_test.cpp -o /tmp/sim && /tmp/sim
//
// Conventions
//   dir  +1 = up, -1 = down, 0 = stopped
//   count  = signed quadrature count (x4), increases when the desk goes up
//   height = h_home + (count - home_count) / counts_per_cm
// ============================================================================

#include <cmath>
#include <cstdint>
#include <algorithm>
#include <cstdio>
#include <cstring>

namespace skarsta {

enum State : uint8_t {
  NOT_HOMED = 0,  // idle, position unknown -> only slow jog + homing allowed
  IDLE,           // idle, homed
  MOVING_UP,
  MOVING_DOWN,
  HOMING,
  STOPPING,       // PWM = 0, waiting until the motor really stands still
  BACKOFF,        // short escape move after a collision
  FAULT,          // latched, needs clear_fault()
};

inline const char *state_name(State s) {
  switch (s) {
    case NOT_HOMED: return "NOT_HOMED";
    case IDLE: return "IDLE";
    case MOVING_UP: return "MOVING_UP";
    case MOVING_DOWN: return "MOVING_DOWN";
    case HOMING: return "HOMING";
    case STOPPING: return "STOPPING";
    case BACKOFF: return "BACKOFF";
    case FAULT: return "FAULT";
  }
  return "?";
}

struct Config {
  // geometry / calibration
  float counts_per_cm = 20400.0f;  // x4 quadrature counts per cm of desk travel: 17 PPR x 4 x 150 x 2 turns/cm,
                                   // Chihai CHR-GM37-550ABHL 1:150, NOMINAL (calibrate in stage 2)
  float h_home = 66.0f;            // height at the bottom limit switch trip point (MEASURE)
  float h_min = 67.0f;             // soft limits (homed only)
  float h_max = 118.0f;            // >= 2.5 cm below the IKEA top stop
  // motion
  float duty_start = 0.20f;        // duty at the first tick
  float duty_min = 0.35f;          // never crawl slower than this while moving (load!)
  float duty_max = 0.90f;          // cruise, caps IKEA gearbox rpm
  float duty_homing = 0.60f;
  float duty_unhomed = 0.50f;      // jog speed while position unknown
  float ramp_per_s = 1.0f;         // duty units per second (0 -> 1 in 1 s)
  float decel_cm = 2.0f;           // start slowing down this far from target
  float stop_early_cm = 0.05f;     // coast compensation
  float backoff_cm = 1.5f;
  float backoff_up_cm = 1.5f;      // downward escape after an upward collision
  float homing_clear_cm = 1.0f;    // homing: drive this far above the released switch
  // protection
  float bot_wrong_height_cm = 3.0f;  // R1: switch tripped this far above h_home while homed -> FAULT
  float bot_release_max_cm = 5.0f;   // R2: upward move with the switch still tripped after this -> FAULT
  float duty_floor = 0.20f;        // floor for I_motor = I_supply / max(sample duty, floor)
  float i_limit_up = 2.4f;         // A motor current, sustained -> FAULT (deployed default). ESTIMATE, verify in stage 3:
                                   // ~1.38 Nm/A at output on (I - 0.65 A no-load): 1.2 Nm = 1.5 A, 2.4 A = 2.4 Nm, 3.4 Nm gearbox limit = 3.1 A
  float i_limit_down = 2.0f;       // A motor current, sustained down -> collision + backoff
  float i_abs_max = 3.0f;          // A motor current, single sample after inrush grace -> FAULT (ESTIMATE: 3.0 A = 3.2 Nm, below 3.4 Nm gearbox limit)
  float i_supply_max = 3.0f;       // A raw INA226 supply current, immediate PSU guard (see apply_psu_profile)
  float i_min_coupled = 0.0f;      // A motor current, 0 = disabled; below -> "decoupled"
  float v_bus_min = 16.0f;         // V, below while moving -> FAULT (PSU sag / OCP; see apply_psu_profile)
  float collision_speed_ratio = 0.6f;  // down move: speed < ratio*reference -> collision
  // SR-4: 120 ms inrush grace. Afterwards the YAML INA226 timing is at most
  // 8.8 ms conversion + 15 ms publish cadence + <3 ms for four 100 kHz I2C
  // reads + 100 ms dwell + 20 ms loop = <146.8 ms.
  uint32_t current_inrush_grace_ms = 120;
  uint32_t oc_ms = 100;
  uint32_t sensor_fresh_ms = 100;  // deployed ina_fresh_ms (margin for Wi-Fi jitter)
  uint32_t stall_grace_ms = 600;   // no stall check right after start
  uint32_t stall_window_ms = 300;  // no encoder movement for this long -> stall
  int32_t stall_min_counts = 20;   // ~0.3 motor-shaft turn (68 counts/turn at 17 PPR); unchanged for the 1:150 motor
  int32_t wrong_dir_counts = 400;  // moved this far against command -> FAULT (0.020 cm at 20400 counts/cm; ~6 motor turns, above gear backlash)
  uint32_t max_run_ms = 180000;     // full stroke ~52 cm: ~70 s at 24 V (100 rpm), ~85-95 s at 20 V loaded (0.69 cm/s free), heavy ~2 min; 180 s is a safety margin (sim T30)
  uint32_t homing_max_run_ms = 240000;
  uint32_t backoff_max_ms = 6000;   // was 3000: free speed is now ~0.69 cm/s (1:150), a 1.5 cm backoff takes ~2x longer
  uint32_t settle_ms = 150;        // standstill time to leave STOPPING
  uint32_t stopping_timeout_ms = 1500;

  // ---- build stage gating (set by apply_build_stage(), default = everything) ----
  uint8_t build_stage = 5;         // 1..5, see apply_build_stage()
  bool allow_homing = true;        // stage >= 2
  bool allow_targets = true;       // stage >= 3: goto_cm (presets, HA slider)
  bool allow_remote = true;        // stage >= 4: moves requested over the API / HA
  bool require_limits = true;      // stage >= 2: bottom-switch plausibility checks required
  bool require_current = true;     // stage >= 3: INA226 must deliver fresh samples
  bool persist = true;             // stage >= 3: restore / save position in flash
  uint32_t jog_max_ms = 0;         // stage 1: per-press run time cap, 0 = off
};

// ---------------------------------------------------------------------------
// Power supply profiles. The Lenovo 20 V / 3.25 A laptop brick is the primary
// PSU (Rev D), the Mean Well GST90A24 24 V / 3.75 A is the backup.
//   LENOVO20:  v_bus_min 16 V (20 V nominal, sag/OCP -> output collapses),
//              i_supply_max 3.0 A (below the ~3.25 A rating / OCP),
//              motor ~17 % slower (20/24 V).
//   MEANWELL24: v_bus_min 20 V, i_supply_max 4.0 A (hiccup starts at 4.1 A).
// ---------------------------------------------------------------------------
enum PsuProfile : uint8_t { PSU_LENOVO20 = 0, PSU_MEANWELL24 = 1 };

inline void apply_psu_profile(Config &k, PsuProfile p) {
  if (p == PSU_MEANWELL24) {
    k.v_bus_min = 20.0f;
    k.i_supply_max = 4.0f;
  } else {
    k.v_bus_min = 16.0f;
    k.i_supply_max = 3.0f;
  }
}

// ---------------------------------------------------------------------------
// Staged build. Call AFTER all other Config values are set: the
// stage only ever makes things more restrictive, never less.
//   1: hold-to-run jog only, duty <= 0.5, max 15 s per press, no homing /
//      targets / presets / HA moves; limit switches and INA226 optional
//      (if they deliver data, they are enforced).
//   2: + homing and bottom-switch plausibility checks; duty <= 0.7; targets still off.
//   3: + INA226 required, presets / goto targets, position persistence.
//   4, 5: everything (HA remote moves still gated by the "Remote" switch).
// ---------------------------------------------------------------------------
inline void apply_build_stage(Config &k, int stage) {
  if (stage < 1) stage = 1;
  if (stage > 5) stage = 5;
  k.build_stage = (uint8_t) stage;
  k.allow_homing = stage >= 2;
  k.allow_targets = stage >= 3;
  k.allow_remote = stage >= 4;
  k.require_limits = stage >= 2;
  k.require_current = stage >= 3;
  k.persist = stage >= 3;
  k.jog_max_ms = stage == 1 ? 15000 : 0;
  float cap = stage == 1 ? 0.50f : stage == 2 ? 0.70f : 1.0f;
  k.duty_max = std::min(k.duty_max, cap);
  k.duty_homing = std::min(k.duty_homing, cap);
  k.duty_unhomed = std::min(k.duty_unhomed, cap);
  k.duty_min = std::min(k.duty_min, k.duty_max);
}

// Short ASCII status for OLED / HA (the OLED font has no diacritics).
inline const char *stage_text(uint8_t stage) {
  switch (stage) {
    case 1: return "STAGE 1 - hold-to-move only";
    case 2: return "STAGE 2 - bottom limit switch, no presets";
    case 3: return "STAGE 3 - no control from HA";
    default: return "";
  }
}

enum FaultReasonCode : uint8_t {
  FAULT_REASON_NONE = 0,
  FAULT_REASON_UNKNOWN,
  FAULT_REASON_OTA,
  FAULT_REASON_BOTH_LIMITS,       // Rev J: unused (no top switch), kept so persisted codes keep their values
  FAULT_REASON_DID_NOT_STOP,
  FAULT_REASON_BACKOFF_TIMEOUT,
  FAULT_REASON_COLLISION_UP,
  FAULT_REASON_HOMING_SWITCH,     // Rev J: unused (now FAULT_REASON_BOTTOM_DOES_NOT_RELEASE), text kept for old records
  FAULT_REASON_MAX_RUN,
  FAULT_REASON_MOTOR_NOT_ENGAGED,
  FAULT_REASON_CURRENT_UNAVAILABLE,
  FAULT_REASON_VOLTAGE_UNAVAILABLE,
  FAULT_REASON_VOLTAGE_SAG,
  FAULT_REASON_ENCODER_DIRECTION,
  FAULT_REASON_STALL_BACKOFF,
  FAULT_REASON_STALL_HOMING,
  FAULT_REASON_STALL,
  FAULT_REASON_OVERCURRENT_SUPPLY,
  FAULT_REASON_OVERCURRENT_ABS,
  FAULT_REASON_OVERCURRENT,
  FAULT_REASON_CURRENT_DECOUPLED,
  FAULT_REASON_CURRENT_ZERO,
  FAULT_REASON_FLASH_WRITE,
  FAULT_REASON_BOTTOM_WRONG_HEIGHT,
  FAULT_REASON_BOTTOM_DOES_NOT_RELEASE,
};

inline uint8_t fault_reason_code(const char *reason) {
  if (reason == nullptr) return FAULT_REASON_UNKNOWN;
  if (std::strcmp(reason, "OTA started while moving") == 0) return FAULT_REASON_OTA;
  if (std::strcmp(reason, "Did not stop") == 0) return FAULT_REASON_DID_NOT_STOP;
  if (std::strcmp(reason, "Backoff timeout") == 0) return FAULT_REASON_BACKOFF_TIMEOUT;
  if (std::strcmp(reason, "Collision going up - backed off") == 0) return FAULT_REASON_COLLISION_UP;
  if (std::strcmp(reason, "Homing: bottom switch does not release") == 0) return FAULT_REASON_HOMING_SWITCH;
  if (std::strcmp(reason, "Max run time") == 0) return FAULT_REASON_MAX_RUN;
  if (std::strcmp(reason, "Motor not engaged") == 0) return FAULT_REASON_MOTOR_NOT_ENGAGED;
  if (std::strcmp(reason, "Current sensor unavailable") == 0) return FAULT_REASON_CURRENT_UNAVAILABLE;
  if (std::strcmp(reason, "Voltage sensor unavailable") == 0) return FAULT_REASON_VOLTAGE_UNAVAILABLE;
  if (std::strcmp(reason, "Supply voltage sag (PSU overload?)") == 0) return FAULT_REASON_VOLTAGE_SAG;
  if (std::strcmp(reason, "Encoder direction mismatch") == 0) return FAULT_REASON_ENCODER_DIRECTION;
  if (std::strcmp(reason, "Stall during backoff") == 0) return FAULT_REASON_STALL_BACKOFF;
  if (std::strcmp(reason, "Stall while homing (no bottom switch?)") == 0) return FAULT_REASON_STALL_HOMING;
  if (std::strcmp(reason, "Stall") == 0) return FAULT_REASON_STALL;
  if (std::strcmp(reason, "Overcurrent (supply)") == 0) return FAULT_REASON_OVERCURRENT_SUPPLY;
  if (std::strcmp(reason, "Overcurrent (abs)") == 0) return FAULT_REASON_OVERCURRENT_ABS;
  if (std::strcmp(reason, "Overcurrent") == 0) return FAULT_REASON_OVERCURRENT;
  if (std::strcmp(reason, "Current too low - motor decoupled?") == 0) return FAULT_REASON_CURRENT_DECOUPLED;
  if (std::strcmp(reason, "Current sensor reads zero") == 0) return FAULT_REASON_CURRENT_ZERO;
  if (std::strcmp(reason, "Flash write failed") == 0) return FAULT_REASON_FLASH_WRITE;
  if (std::strcmp(reason, "Bottom limit at wrong height - check wiring") == 0) return FAULT_REASON_BOTTOM_WRONG_HEIGHT;
  if (std::strcmp(reason, "Bottom switch does not release - check wiring") == 0) return FAULT_REASON_BOTTOM_DOES_NOT_RELEASE;
  return FAULT_REASON_UNKNOWN;
}

inline const char *fault_reason_text(uint8_t code) {
  switch (code) {
    case FAULT_REASON_OTA: return "OTA started while moving";
    case FAULT_REASON_DID_NOT_STOP: return "Did not stop";
    case FAULT_REASON_BACKOFF_TIMEOUT: return "Backoff timeout";
    case FAULT_REASON_COLLISION_UP: return "Collision going up - backed off";
    case FAULT_REASON_HOMING_SWITCH: return "Homing: bottom switch does not release";
    case FAULT_REASON_MAX_RUN: return "Max run time";
    case FAULT_REASON_MOTOR_NOT_ENGAGED: return "Motor not engaged";
    case FAULT_REASON_CURRENT_UNAVAILABLE: return "Current sensor unavailable";
    case FAULT_REASON_VOLTAGE_UNAVAILABLE: return "Voltage sensor unavailable";
    case FAULT_REASON_VOLTAGE_SAG: return "Supply voltage sag (PSU overload?)";
    case FAULT_REASON_ENCODER_DIRECTION: return "Encoder direction mismatch";
    case FAULT_REASON_STALL_BACKOFF: return "Stall during backoff";
    case FAULT_REASON_STALL_HOMING: return "Stall while homing (no bottom switch?)";
    case FAULT_REASON_STALL: return "Stall";
    case FAULT_REASON_OVERCURRENT_SUPPLY: return "Overcurrent (supply)";
    case FAULT_REASON_OVERCURRENT_ABS: return "Overcurrent (abs)";
    case FAULT_REASON_OVERCURRENT: return "Overcurrent";
    case FAULT_REASON_CURRENT_DECOUPLED: return "Current too low - motor decoupled?";
    case FAULT_REASON_CURRENT_ZERO: return "Current sensor reads zero";
    case FAULT_REASON_FLASH_WRITE: return "Flash write failed";
    case FAULT_REASON_BOTTOM_WRONG_HEIGHT: return "Bottom limit at wrong height - check wiring";
    case FAULT_REASON_BOTTOM_DOES_NOT_RELEASE: return "Bottom switch does not release - check wiring";
    default: return "Unknown fault";
  }
}

// Persisted to flash (NVS) by the YAML layer on motion boundaries and fault
// transitions. The fault flag is independent of position validity/build stage.
struct Persist {
  int32_t pos_counts;  // position relative to home
  uint8_t valid;       // 1 = desk was standing still and homed when written
  uint8_t magic;       // 0x5A
  uint8_t fault;       // 1 = a latched FAULT must survive restart
  uint8_t fault_reason;
};

struct Inputs {
  uint32_t now_ms = 0;
  int32_t count = 0;
  float current_a = NAN;  // supply-side (INA226), NaN if unavailable
  float current_duty = NAN;  // duty actually applied when current_a was published
  uint32_t current_age_ms = 0;
  float bus_v = NAN;
  uint32_t bus_age_ms = 0;
  bool bot_ok = true;     // true = switch NOT tripped (NC closed)
  bool engaged = true;    // optional "motor engaged" switch; true if not fitted
};

struct Outputs {
  float duty = 0.0f;
  int8_t dir = 0;         // last commanded direction (kept while braking)
};

class Controller {
 public:
  Config cfg;

  // ---------------------------------------------------------------- queries
  State state() const { return state_; }
  const char *reason() const { return reason_; }
  bool homed() const { return homed_; }
  bool moving() const {
    return state_ == MOVING_UP || state_ == MOVING_DOWN || state_ == HOMING || state_ == BACKOFF;
  }
  bool busy() const { return moving() || state_ == STOPPING; }
  float height_cm(int32_t count) const { return cfg.h_home + (count - home_count_) / cfg.counts_per_cm; }
  float height_cm() const { return height_cm(last_count_); }
  int32_t pos_counts() const { return last_count_ - home_count_; }
  float speed_cm_s() const { return speed_cps_ / cfg.counts_per_cm; }
  int8_t dir() const { return dir_; }
  float duty() const { return duty_; }
  float motor_current_a() const { return motor_current_a_; }
  // Idle status text: the stage warning while the build is incomplete.
  void announce_stage() {
    if (cfg.build_stage < 4 && !busy() && state_ != FAULT) set_state_(state_, stage_text(cfg.build_stage));
  }
  // one-shot flags for the persistence layer (read-and-clear)
  bool take_invalidate_request() { bool r = invalidate_req_; invalidate_req_ = false; return r; }
  bool take_save_request() { bool r = save_req_; save_req_ = false; return r; }
  bool take_changed() { bool r = changed_; changed_ = false; return r; }
  bool take_loop_stall() { bool r = loop_stall_; loop_stall_ = false; return r; }
  bool take_fault_persist_request() { bool r = fault_persist_req_; fault_persist_req_ = false; return r; }
  uint32_t loop_stall_count() const { return loop_stall_count_; }
  uint8_t persisted_fault_reason() const { return fault_reason_code_; }

  // --------------------------------------------------------------- commands
  // Restore after boot from flash (pos relative to home). Call once after the
  // first step() so last_count_ is valid.
  bool restore_position(int32_t pos_counts) {
    if (!cfg.persist) return false;  // stages 1-2: position is never trusted after boot
    home_count_ = last_count_ - pos_counts;
    homed_ = true;
    set_state_(IDLE, "Ready (restored)");
    return true;
  }

  void restore_fault(uint8_t reason_code) {
    fault_reason_code_ = reason_code == FAULT_REASON_NONE ? FAULT_REASON_UNKNOWN : reason_code;
    std::snprintf(boot_fault_reason_, sizeof(boot_fault_reason_), "Fault before restart: %s",
                  fault_reason_text(fault_reason_code_));
    duty_ = 0.0f;
    fault_waiting_for_settle_ = false;
    set_state_(FAULT, boot_fault_reason_);
    fault_persist_req_ = false;  // already present in the record that caused this restore
  }

  void invalidate_position(const char *why) {
    homed_ = false;
    invalidate_req_ = true;
    if (busy()) {
      stop(why);
      return;
    }
    if (state_ != FAULT) set_state_(NOT_HOMED, why);
  }

  // Go to absolute height. remote = command came over the API/HA.
  bool goto_cm(float target, bool remote, bool remote_allowed) {
    if (!can_start_("goto")) return false;
    if (!cfg.allow_targets) return reject_(stage_reject_());
    if (remote && !cfg.allow_remote) return reject_("Stage < 4: control from HA disabled");
    if (remote && !remote_allowed) return reject_("Remote moves disabled");
    if (!homed_) return reject_("Not homed - home first");
    target = std::max(cfg.h_min, std::min(cfg.h_max, target));
    float h = height_cm();
    if (std::fabs(target - h) < 0.2f) return reject_("Already there");
    target_ = target;
    jog_ = false;
    start_(target > h ? +1 : -1, target > h ? MOVING_UP : MOVING_DOWN, "Moving");
    return true;
  }

  // Hold-to-run (local buttons only). release with jog_release().
  bool jog(int d) {
    if (!can_start_("jog")) return false;
    if (homed_) {
      float h = height_cm();
      if (d > 0 && h >= cfg.h_max - 0.05f) return reject_("At top soft limit");
      if (d < 0 && h <= cfg.h_min + 0.05f) return reject_("At bottom soft limit");
    }
    jog_ = true;
    target_ = d > 0 ? 1e6f : -1e6f;
    start_(d, d > 0 ? MOVING_UP : MOVING_DOWN, "Jogging");
    return true;
  }
  void jog_release() {
    if (jog_ && (state_ == MOVING_UP || state_ == MOVING_DOWN)) stop("Stopped");
  }

  // Homing: always approach the bottom switch from above at duty_homing.
  // If the switch is already pressed, first drive up until it is released
  // plus homing_clear_cm, then come back down (repeatable trip point).
  bool home() {
    if (!can_start_("home")) return false;
    if (!cfg.allow_homing) return reject_("Stage 1: homing disabled");
    jog_ = false;
    if (!last_bot_ok_) {
      homing_phase_ = 0;
      homing_release_seen_ = false;
      start_(+1, HOMING, "Homing - leaving switch");
    } else {
      homing_phase_ = 1;
      start_(-1, HOMING, "Homing");
    }
    return true;
  }
  float last_drift_cm() const { return last_drift_cm_; }

  void stop(const char *why) {
    if (state_ == BACKOFF && backoff_fault_after_) {
      // The upward overload is latched even if the user interrupts its escape.
      fault("Collision going up - backed off");
      return;
    }
    if (moving()) {
      duty_ = 0.0f;
      stop_since_ = now_;
      still_since_ = now_;
      set_state_(STOPPING, why);
    } else if (state_ == STOPPING) {
      if (after_stop_up_backoff_) {
        // Do not cancel the safety reversal queued by an upward collision.
        reason_ = "Collision going up - backing off";
        changed_ = true;
        return;
      }
      // An explicit STOP while settling always cancels a queued reversal.
      after_stop_backoff_ = false;
      after_stop_up_backoff_ = false;
      after_stop_home_down_ = false;
      reason_ = why;
      changed_ = true;
    } else if (state_ != FAULT) {
      reason_ = why;
      changed_ = true;
    }
  }

  void fault(const char *why) {
    uint8_t code = fault_reason_code(why);
    if (state_ != FAULT || code != fault_reason_code_) {
      fault_reason_code_ = code;
      fault_persist_req_ = true;
    }
    bool active = moving() || state_ == STOPPING;
    duty_ = 0.0f;
    after_stop_backoff_ = false;
    after_stop_up_backoff_ = false;
    after_stop_home_down_ = false;
    backoff_fault_after_ = false;
    if (active) {
      // Never persist a moving count as valid. Keep observing the encoder in
      // FAULT and save the final count only after the normal standstill dwell.
      invalidate_req_ = true;
      save_req_ = false;
      fault_waiting_for_settle_ = true;
      still_since_ = now_;
    }
    set_state_(FAULT, why);
  }

  void clear_fault() {
    if (state_ != FAULT) return;
    if (fault_waiting_for_settle_) {
      // desk still coasting: keep FAULT until standstill so the final
      // count gets saved and no new move starts while rolling
      reason_ = "Wait - desk still moving";
      changed_ = true;
      return;
    }
    fault_reason_code_ = FAULT_REASON_NONE;
    fault_persist_req_ = true;
    set_state_(homed_ ? IDLE : NOT_HOMED, "Fault cleared");
  }

  void set_ota_lock(bool l) {
    ota_lock_ = l;
    if (l && busy()) fault("OTA started while moving");
  }

  // ------------------------------------------------------------------- step
  Outputs step(const Inputs &in) {
    uint32_t dt = (first_ ? 20 : in.now_ms - now_);
    if (dt > 1000) dt = 1000;
    bool stalled_loop = !first_ && busy() && dt > cfg.sensor_fresh_ms;
    if (stalled_loop) {
      loop_stall_ = true;
      loop_stall_count_++;
    }
    now_ = in.now_ms;
    // 2026-12-07: start_() called from a button or HA handler sees the now_ of the previous
    // step, which a loop stall (OLED frame ~0.1 s at rest) can make >120 ms old. The inrush
    // grace and the stall window were then already used up on the first step, and a loaded
    // start up tripped "Overcurrent (abs)" at once. Both clocks start at the first step that
    // actually drives the motor.
    if (start_pending_) {
      start_pending_ = false;
      run_start_ = now_;
      stall_ref_time_ = now_;
    }
    int32_t dc = first_ ? 0 : in.count - last_count_;
    last_count_ = in.count;
    first_ = false;

    // speed estimate (EMA, ~100 ms)
    float inst = dt > 0 ? dc * 1000.0f / dt : 0.0f;
    speed_cps_ += (inst - speed_cps_) * std::min(1.0f, dt / 100.0f);

    bot_released_edge_ = in.bot_ok && !last_bot_ok_;
    last_bot_ok_ = in.bot_ok;

    // ---- checks valid in every state -------------------------------------
    if (!std::isnan(in.current_a)) seen_current_ = true;
    if (!std::isnan(in.bus_v)) seen_bus_ = true;
    if (!std::isnan(in.current_a)) {
      float sample_duty = std::isnan(in.current_duty) ? duty_ : in.current_duty;
      motor_current_a_ = std::fabs(in.current_a) / std::max(cfg.duty_floor, sample_duty);
    } else {
      motor_current_a_ = NAN;
    }

    // R1 is global so it also catches a broken wire in IDLE/NOT_HOMED/STOPPING.
    // This runs before run_(), therefore it cannot turn a high broken-wire trip
    // into a false re-home while moving down.
    if (cfg.require_limits && homed_ && state_ != FAULT && !in.bot_ok &&
        height_cm() > cfg.h_home + cfg.bot_wrong_height_cm) {
      fault("Bottom limit at wrong height - check wiring");
      return out_();
    }
    if (!in.engaged && homed_) invalidate_position("Motor disengaged - re-home");

    switch (state_) {
      case NOT_HOMED:
      case IDLE:
        duty_ = 0.0f;
        break;

      case FAULT:
        duty_ = 0.0f;
        if (fault_waiting_for_settle_) {
          if (std::fabs(speed_cps_) > cfg.counts_per_cm * 0.05f) still_since_ = now_;
          if (now_ - still_since_ >= cfg.settle_ms) {
            fault_waiting_for_settle_ = false;
            save_req_ = true;
          }
        }
        break;

      case STOPPING: {
        duty_ = 0.0f;
        if (std::fabs(speed_cps_) > cfg.counts_per_cm * 0.05f) still_since_ = now_;
        bool settled = (now_ - still_since_) >= cfg.settle_ms;
        if (settled) {
          if (after_stop_home_down_) {
            after_stop_home_down_ = false;
            homing_phase_ = 1;
            start_(-1, HOMING, "Homing");
          } else if (after_stop_up_backoff_) {
            after_stop_up_backoff_ = false;
            backoff_fault_after_ = true;
            start_(-1, BACKOFF, "Collision going up - backing off");
            backoff_start_ = last_count_;
          } else if (after_stop_backoff_) {
            after_stop_backoff_ = false;
            backoff_fault_after_ = false;
            start_(+1, BACKOFF, "Collision - backing off");
            backoff_start_ = last_count_;
          } else {
            set_state_(homed_ ? IDLE : NOT_HOMED, reason_);
            save_req_ = true;
          }
        } else if (now_ - stop_since_ > cfg.stopping_timeout_ms) {
          after_stop_home_down_ = false;
          after_stop_backoff_ = false;
          after_stop_up_backoff_ = false;
          fault("Did not stop");
        }
        break;
      }

      case MOVING_UP:
      case MOVING_DOWN:
      case HOMING:
      case BACKOFF:
        run_(in, dt);
        break;
    }
    return out_();
  }

 protected:
  bool can_start_(const char *) {
    if (state_ == FAULT) return reject_("FAULT - clear first");
    if (ota_lock_) return reject_("OTA in progress");
    if (busy()) {
      stop("Stopped (new command while moving)");
      return false;
    }
    return true;
  }
  const char *stage_reject_() const {
    return cfg.build_stage == 1 ? "Stage 1: hold-to-move only (targets disabled)"
                                : "Stage 2: presets/targets disabled";
  }
  bool reject_(const char *why) {
    reason_ = why;
    changed_ = true;
    return false;
  }

  void start_(int d, State s, const char *why) {
    dir_ = (int8_t) d;
    duty_ = 0.0f;
    run_start_ = now_;
    start_pending_ = true;  // re-taken from the next step's fresh clock (see step())
    ref_speed_ = 0.0f;
    oc_since_ = 0;
    uc_since_ = 0;
    zero_current_active_ = false;
    stall_ref_count_ = last_count_;
    stall_ref_time_ = now_;
    move_start_count_ = last_count_;
    cruise_since_ = 0;
    set_state_(s, why);
    invalidate_req_ = true;  // power loss during motion -> position unknown after boot
  }

  void set_state_(State s, const char *why) {
    state_ = s;
    reason_ = why;
    changed_ = true;
  }

  Outputs out_() const {
    Outputs o;
    o.duty = duty_;
    o.dir = dir_;
    return o;
  }

  void run_(const Inputs &in, uint32_t dt) {
    const uint32_t run_ms = now_ - run_start_;
    const int d = dir_;

    if (state_ == BACKOFF && backoff_fault_after_ && run_ms > cfg.backoff_max_ms) {
      fault("Backoff timeout");
      return;
    }

    // R2: on every upward move, a tripped bottom switch must release within
    // the configured travel. Stage 1 deliberately leaves this check disabled.
    if (cfg.require_limits && d > 0 && !in.bot_ok &&
        (last_count_ - move_start_count_) > cfg.bot_release_max_cm * cfg.counts_per_cm) {
      fault("Bottom switch does not release - check wiring");
      return;
    }

    // ---- hard bottom limit (the HW interlock blocks downward PWM too) ------
    if (d < 0 && !in.bot_ok) {
      if (homed_) last_drift_cm_ = pos_counts() / cfg.counts_per_cm;  // logged by YAML
      home_count_ = last_count_;
      homed_ = true;
      if (state_ == BACKOFF && backoff_fault_after_) {
        fault("Collision going up - backed off");
        return;
      }
      stop(state_ == HOMING ? "Homed" : "Bottom limit - homed");
      return;
    }

    // ---- homing phase 0: leaving the pressed bottom switch upward ---------
    if (state_ == HOMING && homing_phase_ == 0) {
      if (bot_released_edge_) {
        homing_release_count_ = last_count_;
        homing_release_seen_ = true;
      }
      if (homing_release_seen_ &&
          (last_count_ - homing_release_count_) > cfg.homing_clear_cm * cfg.counts_per_cm) {
        after_stop_home_down_ = true;
        stop("Homing - switch released");
        return;
      }
    }

    // ---- watchdogs --------------------------------------------------------
    uint32_t max_run = (state_ == HOMING) ? cfg.homing_max_run_ms : cfg.max_run_ms;
    if (run_ms > max_run) { fault("Max run time"); return; }
    if (jog_ && cfg.jog_max_ms && run_ms > cfg.jog_max_ms) {
      stop("Stage 1: max 15 s per press - release and press again");
      return;
    }
    if (!in.engaged) { fault("Motor not engaged"); return; }
    // Stages 1-2: INA226 optional. Once it has delivered data it is enforced.
    const bool need_cur = cfg.require_current || seen_current_;
    const bool need_bus = cfg.require_current || seen_bus_;
    const bool stale_cur = need_cur && std::isnan(in.current_a) && in.current_age_ms >= cfg.sensor_fresh_ms;
    const bool stale_bus = need_bus && std::isnan(in.bus_v) && in.bus_age_ms >= cfg.sensor_fresh_ms;
    if (stale_cur || stale_bus) {
      bool just_armed = false;
      if (dt > cfg.sensor_fresh_ms && sensor_grace_steps_ == 0) {
        sensor_grace_steps_ = 3;
        sensor_grace_until_ = now_ + 60;
        just_armed = true;
      }
      if (!just_armed && sensor_grace_steps_ > 0) {
        sensor_grace_steps_--;
        if (sensor_grace_steps_ == 0 || (int32_t) (now_ - sensor_grace_until_) >= 0) {
          fault(stale_cur ? "Current sensor unavailable" : "Voltage sensor unavailable");
          return;
        }
      } else if (!just_armed) {
        fault(stale_cur ? "Current sensor unavailable" : "Voltage sensor unavailable");
        return;
      }
    } else {
      sensor_grace_steps_ = 0;
    }
    if (!std::isnan(in.bus_v) && run_ms > 300 && in.bus_v < cfg.v_bus_min) {
      fault("Supply voltage sag (PSU overload?)");
      return;
    }

    // direction sanity (catches swapped motor or encoder wires)
    int32_t moved = last_count_ - move_start_count_;
    if (moved * d < -cfg.wrong_dir_counts) {
      position_fault_("Encoder direction mismatch");
      return;
    }

    // stall: no encoder movement although driven
    if (std::abs(last_count_ - stall_ref_count_) >= cfg.stall_min_counts) {
      stall_ref_count_ = last_count_;
      stall_ref_time_ = now_;
    } else if (run_ms > cfg.stall_grace_ms && duty_ >= cfg.duty_min * 0.9f &&
               now_ - stall_ref_time_ > cfg.stall_window_ms) {
      if (state_ == BACKOFF) { position_fault_("Stall during backoff"); return; }
      if (state_ == MOVING_UP) { collision_up_("Stall on the way up"); return; }
      if (d < 0 && state_ == MOVING_DOWN) { collision_("Stall on the way down"); return; }
      position_fault_(state_ == HOMING ? "Stall while homing (no bottom switch?)" : "Stall");
      return;
    }

    // INA226 is on the MD13S supply. With sign-magnitude drive and braking
    // during PWM low, I_supply ~= duty * I_motor; use the duty captured with
    // the sample, not the newly calculated duty for the next 20 ms period.
    bool cur_ok = !std::isnan(in.current_a);
    float sample_duty = std::isnan(in.current_duty) ? duty_ : in.current_duty;
    float motor_current_a = motor_current_a_;
    bool reads_zero = cfg.require_current && cur_ok && sample_duty >= 0.30f && std::fabs(in.current_a) < 0.03f;
    if (reads_zero) {
      if (!zero_current_active_) {
        zero_current_active_ = true;
        zero_current_since_ = now_;
      } else if (now_ - zero_current_since_ >= 300) {
        fault("Current sensor reads zero");
        return;
      }
    } else {
      zero_current_active_ = false;
    }
    if (cur_ok && std::fabs(in.current_a) > cfg.i_supply_max) {
      if (state_ == MOVING_UP) { collision_up_("Overcurrent (supply)"); return; }
      fault("Overcurrent (supply)");
      return;
    }
    bool past_inrush = run_ms > cfg.current_inrush_grace_ms;
    if (cur_ok && past_inrush && motor_current_a > cfg.i_abs_max) {
      if (state_ == MOVING_UP) { collision_up_("Overcurrent (abs)"); return; }
      if (d < 0 && state_ == MOVING_DOWN) { collision_("Collision (current peak)"); return; }
      fault("Overcurrent (abs)");
      return;
    }
    float ilim = d > 0 ? cfg.i_limit_up : cfg.i_limit_down;
    if (cur_ok && past_inrush && motor_current_a > ilim) {
      if (oc_since_ == 0) oc_since_ = now_;
      if (now_ - oc_since_ >= cfg.oc_ms) {
        if (state_ == MOVING_UP) { collision_up_("Overcurrent"); return; }
        if (d < 0 && state_ == MOVING_DOWN) { collision_("Collision (current)"); return; }
        fault("Overcurrent");
        return;
      }
    } else {
      oc_since_ = 0;
    }

    // ---- target / trajectory ---------------------------------------------
    float h = height_cm();
    float rem = 1e6f;  // remaining distance in the direction of travel (cm)
    float vmax = cfg.duty_max;
    if (state_ == HOMING) {
      vmax = cfg.duty_homing;
    } else if (state_ == BACKOFF) {
      float distance = backoff_fault_after_ ? cfg.backoff_up_cm : cfg.backoff_cm;
      rem = distance - (last_count_ - backoff_start_) * d / cfg.counts_per_cm;
      // homed: the escape never leaves the soft limits. 2026-12-07 on the desk: a false down
      // collision at h_max (115) backed off up 1.5 cm to 116.3, 2 mm below the IKEA stop.
      if (homed_)
        rem = std::min(rem, backoff_fault_after_ ? h - cfg.h_min : cfg.h_max - h);
      vmax = cfg.duty_homing;
    } else if (!homed_) {
      vmax = cfg.duty_unhomed;
    } else {
      // homed: soft limits always apply
      float lim_rem = d > 0 ? (cfg.h_max - h) : (h - cfg.h_min);
      rem = jog_ ? lim_rem : std::min(lim_rem, (target_ - h) * d);
    }
    if (rem <= cfg.stop_early_cm) {
      if (state_ == BACKOFF) {
        if (backoff_fault_after_) fault("Collision going up - backed off");
        else stop("Collision - backed off");
        return;
      }
      stop(jog_ ? "Soft limit" : "At target");
      return;
    }

    float cap = vmax;
    if (rem < cfg.decel_cm)
      cap = std::min(vmax, cfg.duty_min + (vmax - cfg.duty_min) * (rem / cfg.decel_cm));
    cap = std::max(cap, std::min(cfg.duty_min, vmax));
    if (duty_ < cfg.duty_start) duty_ = cfg.duty_start;
    else duty_ = std::min(cap, duty_ + cfg.ramp_per_s * dt / 1000.0f);
    if (duty_ > cap) duty_ = cap;

    // ---- collision by speed drop on the way down (after reaching cruise) --
    bool cruising = duty_ >= vmax - 1e-3f && rem > cfg.decel_cm;
    if (cruising) {
      if (cruise_since_ == 0) cruise_since_ = now_;
    } else {
      cruise_since_ = 0;
    }
    float spd = std::fabs(speed_cps_);
    if (cruise_since_ && now_ - cruise_since_ > 500) {
      ref_speed_ = std::max(ref_speed_ * 0.999f, spd);
      if (d < 0 && state_ == MOVING_DOWN && spd < cfg.collision_speed_ratio * ref_speed_) {
        collision_("Collision (speed drop)");
        return;
      }
      // decoupled detection (motor spins freely)
      if (cfg.i_min_coupled > 0 && cur_ok && motor_current_a < cfg.i_min_coupled) {
        if (uc_since_ == 0) uc_since_ = now_;
        if (now_ - uc_since_ > 1000) {
          position_fault_("Current too low - motor decoupled?");
          return;
        }
      } else {
        uc_since_ = 0;
      }
    }
  }

  void collision_(const char *why) {
    stop(why);
    after_stop_backoff_ = true;
  }

  void collision_up_(const char *why) {
    stop(why);
    after_stop_up_backoff_ = true;
  }

  void position_fault_(const char *why) {
    homed_ = false;
    invalidate_req_ = true;
    fault(why);
  }

  // state
  State state_{NOT_HOMED};
  const char *reason_{"Boot - not homed"};
  bool homed_{false};
  bool jog_{false};
  bool ota_lock_{false};
  bool first_{true};
  bool invalidate_req_{false};
  bool save_req_{false};
  bool changed_{true};
  bool after_stop_backoff_{false};
  bool after_stop_up_backoff_{false};
  bool after_stop_home_down_{false};
  bool backoff_fault_after_{false};
  bool fault_waiting_for_settle_{false};
  bool fault_persist_req_{false};
  bool loop_stall_{false};
  bool start_pending_{false};
  bool seen_current_{false};
  bool seen_bus_{false};
  bool last_bot_ok_{true};
  bool bot_released_edge_{false};
  bool homing_release_seen_{false};
  bool zero_current_active_{false};
  float last_drift_cm_{0.0f};
  float motor_current_a_{NAN};
  int homing_phase_{0};
  int8_t dir_{0};
  float duty_{0.0f};
  float target_{0.0f};
  float speed_cps_{0.0f};
  float ref_speed_{0.0f};
  uint32_t now_{0};
  uint32_t run_start_{0};
  uint32_t stop_since_{0};
  uint32_t still_since_{0};
  uint32_t oc_since_{0};
  uint32_t uc_since_{0};
  uint32_t zero_current_since_{0};
  uint32_t cruise_since_{0};
  uint32_t sensor_grace_until_{0};
  uint32_t loop_stall_count_{0};
  uint8_t sensor_grace_steps_{0};
  uint32_t stall_ref_time_{0};
  int32_t stall_ref_count_{0};
  int32_t move_start_count_{0};
  int32_t homing_release_count_{0};
  int32_t backoff_start_{0};
  int32_t last_count_{0};
  int32_t home_count_{0};
  uint8_t fault_reason_code_{FAULT_REASON_NONE};
  char boot_fault_reason_[96]{};
};

// Single global instance used by the ESPHome lambdas (ESPHome emits `globals:`
// storage before `includes:`, so a custom type cannot live in `globals:`).
inline Controller &ctrl() {
  static Controller c;
  return c;
}

}  // namespace skarsta
