// Host-side simulation test of skarsta_logic.h (no hardware needed).
//   c++ -std=c++17 -Wall -I firmware firmware/test/sim_test.cpp -o /tmp/sim && /tmp/sim
#include "skarsta_logic.h"
#include "buttons_logic.h"
#include "backlight_logic.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <functional>
#include <string>

using namespace skarsta;

struct Desk {
  // physical model (rough): counts_per_cm from 2 turns/cm * 150 * 17 PPR * 4 (Chihai CHR-GM37-550ABHL 1:150)
  double cpc = 20400;
  double h = 90.0;              // true height cm
  double h_bottom_sw = 66.0;    // bottom switch trips at/below
  double h_mech_min = 65.5, h_mech_max = 120.5;
  double free_cps = 17000;      // 100 rpm output (10200 counts/rev) at duty 1 and 24 V; ~83 rpm = 14100 counts/s at 20 V
  double volts = 20.0;          // PSU voltage: Lenovo 20 V (primary, Rev D); Mean Well = 24
  double psu_limit_a = 3.9;     // PSU current limit: Lenovo ~3.25 A * 1.2 [J]; Mean Well ~5 A
  double load_up = 0.10;        // measured M-2 normal load: ~1.5 A motor current up (estimate ~1.38 Nm/A at output on I - 0.65 A: 1.2 Nm = 1.5 A, 2 Nm = 2.1 A)
  double current_down = 0.30;   // measured M-2 normal cruise current down
  double obstacle = -1;         // cm, blocks downward travel (collision)
  double jam_up = -1;           // cm, blocks upward travel
  bool invert_encoder = false;
  bool encoder_dead = false;
  int32_t dead_count = 0;
  bool bot_wire_broken = false;
  bool brake_failed = false;
  double v = 0;                 // cm/s
  double current = 0;
  double applied_duty = 0;
  bool bot_ok() const { return !bot_wire_broken && h > h_bottom_sw; }
  int32_t live_count() const { return (int32_t) ((invert_encoder ? -1 : 1) * (h - 60.0) * cpc); }
  int32_t count() const { return encoder_dead ? dead_count : live_count(); }
  void kill_encoder() { dead_count = live_count(); encoder_dead = true; }
  void step(const Outputs &o, double dt, bool interlock) {
    double duty = o.duty;
    // Rev J hardware interlock (74HCT153 mux): up always passes; down needs BOT_OK.
    if (interlock && o.dir < 0 && !bot_ok()) duty = 0;
    double load = o.dir > 0 ? load_up : 0.15;  // fraction of motor stall torque
    if (o.dir < 0 && obstacle > 0 && h <= obstacle) load = std::min(1.0, 0.15 + (obstacle - h) / 0.5);
    double target_v = duty * (volts / 24.0) * free_cps / cpc * (1 - load) * (o.dir);
    bool blocked = false;
    if (o.dir < 0 && obstacle > 0 && obstacle - h > 0.5) blocked = true;  // compliant obstacle, 5 mm
    if (o.dir > 0 && jam_up > 0 && h >= jam_up) blocked = true;
    if (h <= h_mech_min && o.dir < 0) blocked = true;
    if (h >= h_mech_max && o.dir > 0) blocked = true;
    // first-order motor response (~50 ms), braking when duty = 0
    if (!(brake_failed && duty == 0)) v += (target_v - v) * std::min(1.0, dt / 0.05);
    if (blocked) v = 0;
    h += v * dt;
    h = std::max(h_mech_min, std::min(h_mech_max, h));
    double i_motor = blocked ? 8.5 : (o.dir > 0 ? 0.65 + load * 8.5 : current_down);
    if (duty * i_motor > psu_limit_a) i_motor = psu_limit_a / std::max(duty, 0.01);  // PSU limit
    current = duty > 0 ? duty * i_motor : 0.05;
    applied_duty = duty;
  }
};

struct Sim {
  Controller c;
  Desk d;
  uint32_t t = 0;
  bool interlock = true;
  bool current_available = true;
  bool current_reads_zero = false;
  bool bus_available = true;
  uint32_t current_last_good = 0;
  uint32_t bus_last_good = 0;
  uint8_t persisted_valid = 0;
  int32_t persisted_pos = 0;
  uint8_t persisted_fault = 0;
  uint8_t persisted_fault_reason = FAULT_REASON_NONE;
  float max_motor_current = 0.0f;
  bool valid_while_busy_seen = false;
  bool saw_backoff = false;
  bool saw_down_backoff = false;
  bool saw_homing_down = false;
  Inputs in() {
    Inputs i;
    i.now_ms = t;
    i.count = d.count();
    if (current_available) {
      current_last_good = t;
      i.current_a = current_reads_zero ? 0.0f : (float) d.current;
      i.current_duty = (float) d.applied_duty;
      i.current_age_ms = 0;
    } else {
      i.current_a = NAN;
      i.current_duty = NAN;
      i.current_age_ms = t - current_last_good;
    }
    if (bus_available) {
      bus_last_good = t;
      i.bus_v = (float) d.volts;
      i.bus_age_ms = 0;
    } else {
      i.bus_v = NAN;
      i.bus_age_ms = t - bus_last_good;
    }
    i.bot_ok = d.bot_ok();
    return i;
  }
  void tick() {
    Outputs o = c.step(in());
    if (!std::isnan(c.motor_current_a())) max_motor_current = std::max(max_motor_current, c.motor_current_a());
    // Mirror the YAML exactly: save, then invalidate, both before nonzero PWM.
    if (c.take_save_request()) {
      persisted_pos = c.pos_counts();
      persisted_valid = c.homed() ? 1 : 0;
    }
    if (c.take_invalidate_request()) {
      persisted_pos = c.pos_counts();
      persisted_valid = 0;
    }
    if (c.take_fault_persist_request()) {
      persisted_fault = c.state() == FAULT ? 1 : 0;
      persisted_fault_reason = c.persisted_fault_reason();
    }
    if (c.busy() && persisted_valid) valid_while_busy_seen = true;
    if (c.state() == BACKOFF) {
      saw_backoff = true;
      if (c.dir() < 0) saw_down_backoff = true;
    }
    if (c.state() == HOMING && c.dir() < 0) saw_homing_down = true;
    d.step(o, 0.020, interlock);
    t += 20;
  }
  void run(double seconds, std::function<bool()> until = nullptr) {
    uint32_t end = t + (uint32_t) (seconds * 1000);
    while (t < end) {
      tick();
      if (until && until()) break;
    }
  }
  void settle() {
    run(200, [&] { return !c.busy(); });
    run(0.5);
  }
};

// Front-panel arrows (buttons_logic.h) driving the simulated controller,
// mirroring the YAML (script arrow_act + 20 ms button interval).
struct Panel {
  Sim s;
  skarsta_btn::Arrows a;
  int stops = 0, chords = 0;
  void act(skarsta_btn::Action x) {
    using namespace skarsta_btn;
    if (x == STOP) { stops++; s.c.stop("Stopped (button)"); }
    else if (x == JOG_UP) s.c.jog(+1);
    else if (x == JOG_DOWN) s.c.jog(-1);
    else if (x == JOG_RELEASE) s.c.jog_release();
    else if (x == CHORD) {
      chords++;
      if (s.c.state() == FAULT) s.c.clear_fault();
      else s.c.home();
    }
  }
  void press(int dir) { act(a.press(dir, s.t, s.c.busy())); }
  void release(int dir) { act(a.release(dir, s.t)); }
  void run(double seconds) {
    uint32_t end = s.t + (uint32_t) (seconds * 1000);
    while (s.t < end) {
      act(a.tick(s.t, s.c.busy()));
      s.tick();
    }
  }
  void homed_at(double h) {
    s.d.h = h;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.run(0.1);
  }
};

static int fails = 0;
#define CHECK(cond, ...) do { if (!(cond)) { fails++; printf("  FAIL: " __VA_ARGS__); printf("\n"); } else { printf("  ok:   " __VA_ARGS__); printf("\n"); } } while (0)

int main() {
  {
    printf("T1 boot -> not homed, goto rejected, homing\n");
    Sim s;
    s.run(0.1);
    CHECK(s.c.state() == NOT_HOMED, "state NOT_HOMED at boot");
    CHECK(!s.c.goto_cm(100, false, true), "goto rejected when not homed (%s)", s.c.reason());
    s.c.home();
    uint32_t t0 = s.t;
    s.settle();
    CHECK(s.c.homed() && s.c.state() == IDLE, "homed, IDLE (%s, %s)", state_name(s.c.state()), s.c.reason());
    CHECK(std::fabs(s.d.h - 66.0) < 0.2, "stopped near bottom switch h=%.2f (%.1f s)", s.d.h, (s.t - t0) / 1000.0);
    CHECK(s.d.h > s.d.h_mech_min, "did not hit mechanical stop");

    printf("T2 goto 110 / 72\n");
    t0 = s.t;
    s.c.goto_cm(110, true, true);
    s.settle();
    CHECK(std::fabs(s.d.h - 110) < 0.25, "at 110: true h=%.2f, reported %.2f, %.1f s (%s)", s.d.h, s.c.height_cm(),
          (s.t - t0) / 1000.0, s.c.reason());
    CHECK(!s.c.goto_cm(100, true, false), "remote move rejected when remote disabled");
    s.c.goto_cm(72, false, true);
    s.settle();
    CHECK(std::fabs(s.d.h - 72) < 0.25, "at 72: h=%.2f (%s)", s.d.h, s.c.reason());
    CHECK(std::fabs(s.c.height_cm() - s.d.h) < 0.05, "reported height matches");

    printf("T3 collision on the way down\n");
    s.c.goto_cm(110, false, true);
    s.settle();
    s.d.obstacle = 95;
    s.valid_while_busy_seen = false;
    s.saw_backoff = false;
    s.c.goto_cm(70, false, true);
    s.settle();
    CHECK(s.c.state() == IDLE && std::strstr(s.c.reason(), "backed off"), "collision -> backoff (%s)", s.c.reason());
    CHECK(s.d.h > 95.5 && s.d.h < 97.5, "backed off to h=%.2f", s.d.h);
    CHECK(s.saw_backoff && !s.valid_while_busy_seen, "persisted record stayed invalid through BACKOFF");
    s.d.obstacle = -1;

    printf("T4 stall on the way up -> backoff + FAULT\n");
    s.c.cfg.i_limit_up = 100;
    s.c.cfg.i_abs_max = 100;
    s.c.cfg.i_supply_max = 100;
    s.d.h = 100;
    s.run(0.02);  // update encoder before the new move
    s.d.jam_up = 100;
    t0 = s.t;
    s.c.goto_cm(115, false, true);
    s.run(12, [&] { return s.c.state() == FAULT; });  // 12 s (was 6): free speed is now ~0.69 cm/s (1:150)
    CHECK(s.c.state() == FAULT, "Stall backoff -> FAULT (%s) at h=%.2f", s.c.reason(), s.d.h);
    CHECK(s.saw_backoff && s.t - t0 <= 10000, "stall backed off and faulted in %u ms", s.t - t0);
    CHECK(s.c.homed() && !s.persisted_valid, "controlled backoff keeps runtime position; moving record is invalid");
    CHECK(!s.c.goto_cm(80, false, true), "move rejected while FAULT");
    s.run(0.5);
    s.c.clear_fault();
    s.d.jam_up = -1;
    CHECK(s.c.state() == IDLE, "clear stall fault -> IDLE");
    s.persisted_valid = 1;
    s.c.cfg.i_limit_up = 2.4f;
    s.c.cfg.i_abs_max = 3.0f;
    s.c.cfg.i_supply_max = 3.0f;  // Lenovo profile default

    printf("T5 soft limit on jog\n");
    s.c.jog(+1);
    s.run(120, [&] { return !s.c.busy(); });
    s.settle();
    CHECK(s.d.h <= 118.2 && s.d.h > 117.5, "jog up stops at soft limit h=%.2f (%s)", s.d.h, s.c.reason());

    printf("T6 homing while already on bottom switch\n");
    s.c.goto_cm(67, false, true);
    s.settle();
    s.c.invalidate_position("test");  // e.g. after manual cranking
    s.c.jog(-1);  // unhomed jog down runs onto the switch (and re-homes)
    s.settle();
    CHECK(!s.d.bot_ok(), "on switch (h=%.2f, %s)", s.d.h, s.c.reason());
    s.valid_while_busy_seen = false;
    s.saw_homing_down = false;
    s.c.home();
    s.settle();
    CHECK(s.c.state() == IDLE && std::fabs(s.d.h - 66.0) < 0.2, "re-homed from switch h=%.2f (%s)", s.d.h, s.c.reason());
    CHECK(s.saw_homing_down && !s.valid_while_busy_seen, "persisted record stayed invalid through chained homing");
  }
  {
    printf("T7 unhomed jog up into mechanical top stop -> backoff + FAULT\n");
    Sim s;
    s.d.h = 118.0;
    s.run(0.1);
    s.c.jog(+1);
    bool contacted = false, stopped_after_contact = false;
    uint32_t contact_at = 0, stopped_at = 0;
    double contact_h = s.d.h;
    uint32_t end = s.t + 30000;
    while (s.t < end && s.c.state() != FAULT) {
      s.tick();
      bool driving_up = s.d.applied_duty > 0.0 && s.c.dir() > 0;
      if (!contacted && s.d.h >= s.d.h_mech_max - 0.01 && driving_up) {
        contacted = true;
        contact_at = s.t;
        contact_h = s.d.h;
      }
      if (contacted && !stopped_after_contact && s.d.applied_duty == 0.0) {
        stopped_after_contact = true;
        stopped_at = s.t;
      }
    }
    double backed_off = contact_h - s.d.h;
    CHECK(contacted && stopped_after_contact && stopped_at - contact_at <= 1000,
          "drive stopped %u ms after first top contact", stopped_after_contact ? stopped_at - contact_at : 999999U);
    CHECK(backed_off >= 1.0, "backed off %.2f cm downward", backed_off);
    CHECK(s.c.state() == FAULT && std::strcmp(s.c.reason(), "Collision going up - backed off") == 0,
          "ends in required FAULT (%s)", s.c.reason());
  }
  {
    printf("T8 frozen firmware at duty 0.9 up stays below mechanical top for 2 s\n");
    for (double volts : {20.0, 24.0}) {
      Desk d;
      d.h = 118.0;
      d.volts = volts;
      Outputs frozen;
      frozen.duty = 0.9f;
      frozen.dir = 1;
      bool contacted = false;
      for (int k = 0; k < 100; k++) {
        d.step(frozen, 0.02, true);
        if (d.h >= d.h_mech_max - 0.01) contacted = true;
      }
      CHECK(!contacted && d.h < d.h_mech_max, "%.0f V: no contact after watchdog window, h=%.2f", volts, d.h);
    }
  }
  {
    printf("T9 swapped encoder -> direction mismatch FAULT\n");
    Sim s;
    s.d.invert_encoder = true;
    s.run(0.1);
    s.c.jog(-1);
    s.settle();
    CHECK(s.c.state() == FAULT && std::strstr(s.c.reason(), "direction"), "FAULT (%s) after %.2f cm", s.c.reason(),
          90 - s.d.h);
  }
  {
    printf("T10 unhomed bottom wire break stays available for upward recovery\n");
    Sim s;
    s.run(0.1);
    s.d.bot_wire_broken = true;
    s.run(0.1);
    CHECK(s.c.state() == NOT_HOMED, "no idle FAULT while position is unknown (%s)", s.c.reason());
  }
  {
    printf("T11 restore after reboot\n");
    Sim s;
    s.d.h = 85;
    s.run(0.1);
    s.c.restore_position((int32_t) ((85 - 66.0) * 20400));
    CHECK(std::fabs(s.c.height_cm() - 85) < 0.01, "restored height %.2f", s.c.height_cm());
    s.c.goto_cm(100, false, true);
    s.settle();
    CHECK(std::fabs(s.d.h - 100) < 0.25, "move after restore h=%.2f", s.d.h);
  }
  {
    printf("T12 arrow held after stopping a move does not jog or home\n");
    Panel p;
    p.homed_at(90.0);
    p.s.persisted_valid = 1;
    p.s.c.goto_cm(100, false, true);
    p.run(0.3);
    p.press(-1);                          // stops the move (Rev C.1: no STOP button)
    p.run(3.0);                           // button is still held
    CHECK(p.stops == 1 && p.s.c.state() == IDLE, "held arrow stayed IDLE (%s)", p.s.c.reason());
    p.release(-1);
    CHECK(!p.a.suppressed(), "suppression clears on release");
  }
  {
    printf("T13 STOPPING timeout faults without reversing\n");
    Sim s;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.persisted_valid = 1;
    s.c.cfg.i_limit_down = 0.5f;
    s.c.cfg.i_abs_max = 100;
    s.c.cfg.i_supply_max = 100;
    s.c.cfg.stall_grace_ms = 5000;
    s.d.current_down = 1.25;
    s.d.brake_failed = true;
    s.c.goto_cm(70, false, true);
    s.run(1.0, [&] { return s.c.state() == STOPPING; });
    CHECK(s.c.state() == STOPPING, "collision queued a stop before timeout");
    s.saw_backoff = false;
    s.run(2.0, [&] { return s.c.state() == FAULT; });
    CHECK(s.c.state() == FAULT && std::strstr(s.c.reason(), "Did not stop"), "timeout -> FAULT (%s)", s.c.reason());
    CHECK(!s.saw_backoff && s.c.dir() < 0, "no direction reversal after failed stop");
  }
  {
    printf("T14 STOP during STOPPING cancels queued backoff\n");
    Sim s;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.persisted_valid = 1;
    s.c.cfg.i_limit_down = 0.5f;
    s.c.cfg.i_abs_max = 100;
    s.c.cfg.i_supply_max = 100;
    s.c.cfg.stall_grace_ms = 5000;
    s.d.current_down = 1.25;
    s.c.goto_cm(70, false, true);
    s.run(1.0, [&] { return s.c.state() == STOPPING; });
    s.saw_backoff = false;
    s.c.stop("Stopped during settling");
    s.settle();
    CHECK(s.c.state() == IDLE && !s.saw_backoff, "queued backoff cancelled (%s)", s.c.reason());
  }
  {
    printf("T15 homing clearance starts at switch release; STOP cancels homing reversal\n");
    Sim s;
    s.d.h = 65.6;
    s.run(0.1);
    s.c.home();
    s.run(10.0, [&] { return s.c.state() == STOPPING; });
    CHECK(s.c.state() == STOPPING && s.d.h - s.d.h_bottom_sw >= 0.95,
          "clearance %.2f cm measured after release", s.d.h - s.d.h_bottom_sw);
    s.saw_homing_down = false;
    s.c.stop("Stopped during homing settle");
    s.settle();
    CHECK(s.c.state() == NOT_HOMED && !s.saw_homing_down, "queued homing descent cancelled (%s)", s.c.reason());
  }
  {
    printf("T16 invalidate during move stops and remains NOT_HOMED\n");
    Sim s;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.persisted_valid = 1;
    s.c.goto_cm(110, false, true);
    s.run(0.4);
    double h_at_invalidate = s.d.h;
    s.c.invalidate_position("Position invalidated while moving");
    CHECK(s.c.state() == STOPPING && !s.c.homed(), "invalidate immediately enters STOPPING");
    s.settle();
    CHECK(s.c.state() == NOT_HOMED && !s.persisted_valid, "settled NOT_HOMED with invalid record");
    CHECK(s.d.h - h_at_invalidate < 0.2, "did not continue toward target (coast %.2f cm)", s.d.h - h_at_invalidate);
  }
  {
    printf("T17 stale INA226 current faults an active move\n");
    Sim s;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.persisted_valid = 1;
    s.c.goto_cm(110, false, true);
    s.run(0.2);
    uint32_t t0 = s.t;
    s.current_available = false;
    s.run(0.5, [&] { return s.c.state() == FAULT; });
    CHECK(s.c.state() == FAULT && std::strstr(s.c.reason(), "Current sensor unavailable"), "stale current -> FAULT (%s)", s.c.reason());
    CHECK(s.t - t0 <= s.c.cfg.sensor_fresh_ms + 20, "freshness fault in %u ms", s.t - t0);
  }
  {
    printf("T18 low-duty jam uses estimated motor current\n");
    Sim s;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.persisted_valid = 1;
    s.c.cfg.duty_start = 0.35f;
    s.c.cfg.duty_min = 0.35f;
    s.c.cfg.duty_max = 0.35f;
    s.c.cfg.i_limit_up = 3.0f;
    s.c.cfg.i_abs_max = 20.0f;
    s.c.cfg.i_supply_max = 3.0f;  // Lenovo profile
    s.c.cfg.stall_grace_ms = 5000;
    s.d.jam_up = s.d.h;
    uint32_t t0 = s.t;
    s.c.goto_cm(100, false, true);
    s.run(1.0, [&] { return s.c.state() == STOPPING; });
    uint32_t after_grace = s.t - t0 - s.c.cfg.current_inrush_grace_ms;
    CHECK(s.c.state() == STOPPING && std::strcmp(s.c.reason(), "Overcurrent") == 0, "estimated-current trip starts backoff (%s)", s.c.reason());
    CHECK(0.35 * 8.5 < s.c.cfg.i_supply_max, "raw jam current %.2f A remains below supply limit", 0.35 * 8.5);
    CHECK(after_grace <= 150, "overcurrent trip %u ms after inrush grace", after_grace);
  }
  {
    // 2026-12-07 on the desk: an arrow press arrived right after a ~0.1 s loop stall, start_()
    // used the stale now_ and the 120 ms inrush grace was gone on the first step -> a loaded
    // start up tripped "Overcurrent (abs)" at once. The grace must count from the first step.
    printf("T18b start after a loop stall keeps the full inrush grace\n");
    Sim s;
    s.run(0.1);
    s.t += 200;                      // loop stall: no step for 200 ms, then the arrow handler runs
    s.d.jam_up = s.d.h;              // motor stalled at start (breakaway), 8.5 A motor current
    s.c.jog(+1);
    uint32_t t0 = s.t;
    s.run(0.1, [&] { return s.c.state() != MOVING_UP; });
    CHECK(s.c.state() == MOVING_UP, "no trip inside the grace after a stale start (%s, %u ms)", s.c.reason(), s.t - t0);
    s.d.jam_up = -1;                 // breakaway: motor turns
    s.run(1.0, [&] { return s.c.state() != MOVING_UP; });
    CHECK(s.c.state() == MOVING_UP, "loaded start continues after breakaway (%s)", s.c.reason());
    s.c.jog_release();
    s.settle();

    printf("T18c persistent jam after a stale start still trips within SR-4\n");
    Sim j;
    j.run(0.1);
    j.t += 200;
    j.d.jam_up = j.d.h;
    j.c.jog(+1);
    uint32_t j0 = j.t;
    j.run(1.0, [&] { return j.c.state() == STOPPING || j.c.state() == FAULT; });
    uint32_t after = j.t - j0 - j.c.cfg.current_inrush_grace_ms;
    CHECK(j.c.state() == STOPPING && std::strstr(j.c.reason(), "Overcurrent"), "jam trips (%s)", j.c.reason());
    CHECK(after <= 150, "trip %u ms after the grace (SR-4 <= 150 ms)", after);
  }
  {
    // 2026-12-07 on the desk: h_max 115, a false down collision right at the top backed off
    // up 1.5 cm past h_max (116.3 cm, the IKEA stop is 116.5). The upward escape must stop at h_max.
    printf("T18d down-collision escape never goes above h_max\n");
    Sim s;
    s.c.cfg.h_max = 115.0f;
    s.d.h = 115.0;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.persisted_valid = 1;
    s.d.obstacle = s.d.h;            // blocked going down right away -> collision -> escape up
    s.c.jog(-1);
    s.run(3.0, [&] { return !s.c.busy() && s.c.state() != STOPPING; });
    s.c.jog_release();
    s.settle();
    CHECK(s.d.h <= 115.0 + 0.1, "escape stayed at/below h_max: true h=%.2f (%s)", s.d.h, s.c.reason());
    CHECK(s.c.height_cm() <= 115.0f + 0.1f, "reported h=%.2f", s.c.height_cm());

    printf("T18e down-collision escape lower down still backs off the full 1.5 cm\n");
    Sim m;
    m.c.cfg.h_max = 115.0f;
    m.d.h = 100.0;
    m.run(0.1);
    m.c.restore_position((int32_t) ((m.d.h - 66.0) * m.d.cpc));
    m.persisted_valid = 1;
    double h0 = m.d.h;
    m.d.obstacle = m.d.h;
    m.c.jog(-1);
    m.run(4.0, [&] { return m.saw_backoff && !m.c.busy() && m.c.state() != STOPPING; });
    m.c.jog_release();
    m.settle();
    CHECK(m.saw_backoff && m.d.h > h0 + 1.0, "backed off up: %.2f -> %.2f (%s)", h0, m.d.h, m.c.reason());
  }
  {
    printf("T19 moving fault persists invalid until standstill\n");
    Sim s;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.persisted_valid = 1;
    s.c.goto_cm(110, false, true);
    s.run(0.4);
    s.c.fault("Injected moving fault");
    s.tick();
    CHECK(s.c.state() == FAULT && !s.persisted_valid, "fault writes invalid record before braking settles");
    s.run(1.0);
    // +-2 counts: 1 count is now 0.00005 cm and the first-order coast never reaches exactly 0
    CHECK(s.persisted_valid && std::abs(s.persisted_pos - s.c.pos_counts()) <= 2, "final count saved after standstill in FAULT");
  }
  {
    printf("T20 clear_fault while coasting is refused until standstill\n");
    Sim s;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.persisted_valid = 1;
    s.c.goto_cm(110, false, true);
    s.run(3.0);
    s.c.fault("Injected moving fault");
    s.tick();
    s.c.clear_fault();
    CHECK(s.c.state() == FAULT, "clear refused while desk still coasting");
    s.run(1.0);
    CHECK(s.persisted_valid, "final count saved after standstill");
    s.c.clear_fault();
    CHECK(s.c.state() == IDLE, "clear accepted after standstill");
  }
  {
    printf("T21 arrows: single arrow jogs only after 150 ms, release stops\n");
    Panel p;
    p.homed_at(90.0);
    p.press(+1);
    p.run(0.10);
    CHECK(!p.s.c.busy(), "no motion 100 ms after press");
    p.run(0.10);
    CHECK(p.s.c.state() == MOVING_UP, "jogging up after 150 ms (%s)", state_name(p.s.c.state()));
    p.run(0.5);
    p.release(+1);
    p.run(1.0);
    CHECK(p.s.c.state() == IDLE, "stopped after release (%s)", state_name(p.s.c.state()));
    p.press(-1);
    p.run(0.08);
    p.release(-1);
    p.run(0.5);
    CHECK(p.s.c.state() == IDLE && p.stops == 0, "tap shorter than 150 ms does nothing");
  }
  {
    printf("T22 arrows: second arrow within 150 ms -> no jog; 3 s -> homing\n");
    Panel p;
    p.homed_at(90.0);
    double h0 = p.s.d.h;
    p.press(+1);
    p.run(0.06);
    p.press(-1);
    p.run(2.8);
    CHECK(!p.s.c.busy() && std::fabs(p.s.d.h - h0) < 0.01, "no motion while chord held (h=%.2f)", p.s.d.h);
    p.run(0.3);
    CHECK(p.s.c.state() == HOMING && p.chords == 1, "chord 3 s -> homing (%s)", state_name(p.s.c.state()));
    p.run(1.0);
    p.release(+1);
    p.release(-1);
    CHECK(p.s.c.state() == HOMING, "releasing after chord does not stop homing");
    p.run(1.0);
    p.press(-1);
    CHECK(p.s.c.state() == STOPPING, "any arrow stops homing");
  }
  {
    printf("T23 arrows: chord in FAULT clears the fault (no homing)\n");
    Panel p;
    p.homed_at(90.0);
    p.s.c.fault("Injected fault");
    p.run(0.5);
    p.press(-1);
    p.run(0.3);   // late second arrow: jog was attempted and refused in FAULT
    p.press(+1);
    p.run(3.1);
    CHECK(p.s.c.state() == IDLE && p.chords == 1, "fault cleared, IDLE (%s)", state_name(p.s.c.state()));
    p.run(1.0);
    CHECK(p.s.c.state() == IDLE, "no homing started after clear");
    p.release(+1);
    p.run(0.5);
    CHECK(p.s.c.state() == IDLE, "remaining arrow does not jog until both released");
    p.release(-1);
  }
  {
    printf("T24 arrows: chord while moving -> only STOP, never homing\n");
    Panel p;
    p.homed_at(80.0);
    p.s.c.goto_cm(110, false, true);
    p.run(0.5);
    p.press(+1);
    CHECK(p.stops == 1, "first arrow stops the move");
    p.run(0.05);
    p.press(-1);
    p.run(4.0);
    CHECK(p.chords == 0 && p.s.c.state() == IDLE, "no chord action after 4 s (%s)", state_name(p.s.c.state()));
    p.release(-1);
    p.run(0.5);
    CHECK(p.s.c.state() == IDLE, "remaining arrow held: no jog");
    p.release(+1);
    p.press(+1);
    p.run(0.3);
    CHECK(p.s.c.state() == MOVING_UP, "after both released a new press jogs again");
    p.release(+1);
    p.run(1.0);
  }
  {
    printf("T25 arrows: jogging + other arrow -> STOP, no homing\n");
    Panel p;
    p.homed_at(90.0);
    p.press(+1);
    p.run(0.5);
    p.press(-1);
    CHECK(p.s.c.state() == STOPPING, "second arrow during jog = STOP");
    p.run(4.0);
    CHECK(p.chords == 0 && p.s.c.state() == IDLE, "no homing after 4 s");
    p.release(+1);
    p.release(-1);
  }
  {
    printf("T26 arrows: releasing one arrow early (<3 s) -> nothing\n");
    Panel p;
    p.homed_at(90.0);
    p.press(+1);
    p.press(-1);
    p.run(2.0);
    p.release(-1);
    p.run(2.0);
    CHECK(p.chords == 0 && p.s.c.state() == IDLE, "no chord, no jog (%s)", state_name(p.s.c.state()));
    p.release(+1);
    p.run(0.5);
    CHECK(p.s.c.state() == IDLE, "still idle after both released");
  }
  {
    printf("T27 backlight: pattern per mode (backlight_logic.h)\n");
    using namespace skarsta_bl;
    CHECK(level(NORMAL, 0.6f, 0) == 0.6f && level(NORMAL, 0.6f, 12345) == 0.6f, "IDLE = user brightness 60 %%");
    CHECK(level(MOVING, 0.6f, 777) == 1.0f, "moving = 100 %%");
    CHECK(level(FAULTED, 0.6f, 100) == 1.0f && level(FAULTED, 0.6f, 600) == 0.0f &&
          level(FAULTED, 0.6f, 1100) == 1.0f, "FAULT blinks 1 Hz (on 0-499 ms, off 500-999 ms)");
    float a = level(UNHOMED, 0.6f, 0), b = level(UNHOMED, 0.6f, 1500), c2 = level(UNHOMED, 0.6f, 750);
    CHECK(std::fabs(a - 0.10f) < 1e-4 && std::fabs(b - 0.6f) < 1e-4 && c2 > a && c2 < b,
          "NOT_HOMED breathes 10 %% -> user -> 10 %% over 3 s (%.2f %.2f %.2f)", a, c2, b);
    CHECK(std::fabs(level(UNHOMED, 0.6f, 3000) - 0.10f) < 1e-4, "breathing period 3 s");
    CHECK(level(UNHOMED, 0.05f, 1500) >= 0.10f - 1e-4, "breathing still visible at very low user level");
    bool dark = true;
    for (int m = 0; m < 4; m++) {
      if ((Mode) m == FAULTED) continue;
      for (uint32_t t = 0; t < 4000; t += 50) dark = dark && level((Mode) m, 0.0f, t) == 0.0f;
    }
    CHECK(dark, "light off in HA -> dark outside FAULT");
    bool in_range = true;
    for (int m = 0; m < 4; m++)
      for (uint32_t t = 0; t < 4000; t += 7) {
        float v = level((Mode) m, 1.7f, t);
        in_range = in_range && v >= 0.0f && v <= 1.0f;
      }
    CHECK(in_range, "output always 0..1 (input clamped)");
    CHECK(mode_of(true, true, true) == FAULTED && mode_of(false, true, false) == MOVING &&
          mode_of(false, false, false) == UNHOMED && mode_of(false, false, true) == NORMAL,
          "mode priority FAULT > moving > NOT_HOMED > normal");
  }
  {
    printf("T28 backlight: follows the controller through homing and a fault\n");
    Sim s;
    s.run(0.1);
    auto md = [&]() { return skarsta_bl::mode_of(s.c.state() == FAULT, s.c.busy(), s.c.homed()); };
    CHECK(md() == skarsta_bl::UNHOMED, "boot: NOT_HOMED -> breathing");
    s.c.home();
    s.run(0.5);
    CHECK(md() == skarsta_bl::MOVING, "homing -> 100 %%");
    s.settle();
    CHECK(s.c.state() == IDLE && md() == skarsta_bl::NORMAL, "after homing -> user brightness (%s)", state_name(s.c.state()));
    s.c.goto_cm(100, false, true);
    s.run(0.5);
    CHECK(md() == skarsta_bl::MOVING, "goto -> 100 %%");
    s.run(60.0, [&] { return s.d.h >= 80.0; });
    s.d.bot_wire_broken = true;
    s.run(0.1);
    CHECK(s.c.state() == FAULT && md() == skarsta_bl::FAULTED,
          "broken bottom wire at wrong height -> FAULT -> blink (%s)", state_name(s.c.state()));
  }

  {
    printf("T29 PSU profiles (Rev D: Lenovo 20 V primary, Mean Well 24 V backup)\n");
    Config k;
    CHECK(k.v_bus_min == 16.0f && k.i_supply_max == 3.0f, "defaults = Lenovo (16 V, 3.0 A)");
    apply_psu_profile(k, PSU_MEANWELL24);
    CHECK(k.v_bus_min == 20.0f && k.i_supply_max == 4.0f, "Mean Well: 20 V, 4.0 A");
    apply_psu_profile(k, PSU_LENOVO20);
    CHECK(k.v_bus_min == 16.0f && k.i_supply_max == 3.0f, "Lenovo: 16 V, 3.0 A");
    CHECK(k.i_supply_max < 3.25f, "supply limit below the 3.25 A adapter rating");
  }
  {
    printf("T30 Lenovo 20 V: full stroke and homing fit the run-time watchdogs\n");
    double tl[2];
    for (int heavy = 0; heavy < 2; heavy++) {
      Sim s;
      s.d.load_up = heavy ? 0.18 : 0.10;  // heavy (50 kg) = ~2.2 A, must pass with the deployed i_limit_up 2.4
      s.d.h = 67.0;
      s.run(0.1);
      s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
      uint32_t t0 = s.t;
      s.c.goto_cm(118, false, true);
      s.settle();
      tl[heavy] = (s.t - t0) / 1000.0;
      CHECK(std::fabs(s.d.h - 118) < 0.3 && s.c.state() == IDLE, "67 -> 118 cm (load %.2f) in %.0f s (%s)",
            s.d.load_up, tl[heavy], s.c.reason());
      CHECK(tl[heavy] * 1000 < 0.85 * s.c.cfg.max_run_ms, "stroke uses < 85 %% of max_run_ms %u s",
            s.c.cfg.max_run_ms / 1000);
      if (heavy)
        CHECK(s.max_motor_current >= 2.0f && s.max_motor_current <= 2.4f,
              "50 kg heavy load %.2f A does not false-trip at the deployed 2.4 A", s.max_motor_current);
      if (!heavy) {
        s.c.invalidate_position("test");
        s.settle();
        t0 = s.t;
        s.c.home();
        s.settle();
        double th = (s.t - t0) / 1000.0;
        CHECK(s.c.homed() && th * 1000 < 0.85 * s.c.cfg.homing_max_run_ms, "homing from the top in %.0f s", th);
      }
    }
    Sim m;
    m.d.volts = 24.0;
    m.d.psu_limit_a = 5.0;
    apply_psu_profile(m.c.cfg, PSU_MEANWELL24);
    m.d.h = 67.0;
    m.run(0.1);
    m.c.restore_position((int32_t) ((m.d.h - 66.0) * m.d.cpc));
    uint32_t t0 = m.t;
    m.c.goto_cm(118, false, true);
    m.settle();
    double tm = (m.t - t0) / 1000.0;
    CHECK(std::fabs(m.d.h - 118) < 0.3, "Mean Well 24 V: same stroke in %.0f s", tm);
    CHECK(tl[0] > tm * 1.12 && tl[0] < tm * 1.30, "Lenovo is ~17 %% slower in speed (+%.0f %% time)", (tl[0] / tm - 1) * 100);
    Sim sag;
    sag.run(0.1);
    sag.c.restore_position((int32_t) ((sag.d.h - 66.0) * sag.d.cpc));
    sag.c.goto_cm(110, false, true);
    sag.run(1.0);
    sag.d.volts = 15.0;  // adapter overloaded / OCP
    sag.run(0.5, [&] { return sag.c.state() == FAULT; });
    CHECK(sag.c.state() == FAULT && std::strstr(sag.c.reason(), "sag"), "Lenovo output < 16 V -> FAULT (%s)", sag.c.reason());
  }
  {
    printf("T31 stage 1: hold-to-run only, no targets/homing/HA, INA226 optional\n");
    Panel p;
    apply_build_stage(p.s.c.cfg, 1);
    p.s.current_available = false;  // INA226 not wired yet
    p.s.bus_available = false;
    p.s.d.h = 80;
    p.s.run(0.1);
    CHECK(p.s.c.cfg.duty_max <= 0.5f && p.s.c.cfg.jog_max_ms == 15000, "duty cap %.2f, per-press cap %u ms",
          p.s.c.cfg.duty_max, p.s.c.cfg.jog_max_ms);
    CHECK(!p.s.c.goto_cm(100, false, true), "local target rejected (%s)", p.s.c.reason());
    CHECK(!p.s.c.goto_cm(100, true, true), "HA target rejected");
    CHECK(!p.s.c.home(), "homing rejected (%s)", p.s.c.reason());
    CHECK(!p.s.c.restore_position(1000) && !p.s.c.homed(), "no position restore from flash");
    p.s.c.announce_stage();
    CHECK(std::strstr(p.s.c.reason(), "STAGE 1"), "status text: %s", p.s.c.reason());
    p.press(+1);
    p.run(1.0);
    CHECK(p.s.c.state() == MOVING_UP && p.s.c.duty() <= 0.5f + 1e-6, "jog up without INA226, duty %.2f", p.s.c.duty());
    p.release(+1);
    p.run(1.0);
    CHECK(p.s.c.state() == NOT_HOMED, "release = stop (%s)", state_name(p.s.c.state()));
    double h0 = p.s.d.h;
    p.press(+1);
    p.run(17.0);
    CHECK(!p.s.c.busy() && p.s.c.state() != FAULT && std::strstr(p.s.c.reason(), "15 s"),
          "button held 17 s -> stops after 15 s, no FAULT (%s), moved %.1f cm", p.s.c.reason(), p.s.d.h - h0);
    p.release(+1);
    p.run(0.5);
    p.press(-1);
    p.run(0.5);
    CHECK(p.s.c.state() == MOVING_DOWN, "new press moves again");
    p.release(-1);
    p.run(1.0);
    // Open bottom wire: the board blocks down only; stage 1 keeps upward recovery available.
    p.s.d.bot_wire_broken = true;
    p.s.run(0.1);
    double h_broken = p.s.d.h;
    CHECK(p.s.c.jog(-1), "down jog accepted with open bottom wire");
    p.s.run(0.5);
    CHECK(std::fabs(p.s.d.h - h_broken) < 0.01 && p.s.c.state() != FAULT,
          "HW interlock blocks down without a FAULT, h=%.2f", p.s.d.h);
    p.s.c.jog_release();
    p.s.run(0.5);
    CHECK(p.s.c.jog(+1), "up jog accepted with open bottom wire");
    p.s.run(0.5);
    CHECK(p.s.d.h > h_broken + 0.05 && p.s.c.state() != FAULT,
          "up jog moves %.2f cm without a FAULT", p.s.d.h - h_broken);
    p.s.c.jog_release();
    p.s.run(0.5);
    p.s.d.bot_wire_broken = false;
    p.s.run(0.1);
    // stall detection still active
    p.s.d.jam_up = p.s.d.h;
    p.s.c.jog(+1);
    p.s.run(12.0, [&] { return p.s.c.state() == FAULT; });
    CHECK(p.s.c.state() == FAULT && p.s.saw_backoff, "up stall -> backoff + FAULT (%s)", p.s.c.reason());
    p.s.d.jam_up = -1;
  }
  {
    printf("T32 stage 1: a connected bottom switch still stops; a present INA226 is enforced\n");
    Sim s;
    apply_build_stage(s.c.cfg, 1);
    s.d.h = 67.5;
    s.run(0.1);
    s.c.jog(-1);
    s.run(15, [&] { return !s.c.busy(); });
    CHECK(!s.d.bot_ok() && s.d.h > s.d.h_mech_min, "stopped by bottom switch h=%.2f (%s)", s.d.h, s.c.reason());
    s.c.jog(+1);
    s.run(0.5);
    s.current_available = false;  // INA226 was working, now lost
    s.run(0.5, [&] { return s.c.state() == FAULT; });
    CHECK(s.c.state() == FAULT && std::strstr(s.c.reason(), "Current sensor"), "stale INA226 -> FAULT (%s)", s.c.reason());
  }
  {
    printf("T33 stage 2: bottom plausibility required, homing allowed, targets still off\n");
    Sim s;
    apply_build_stage(s.c.cfg, 2);
    s.current_available = false;
    s.bus_available = false;
    s.run(0.1);
    CHECK(s.c.home(), "homing allowed");
    s.settle();
    CHECK(s.c.homed() && s.c.state() == IDLE, "homed without INA226 (%s)", s.c.reason());
    CHECK(!s.c.goto_cm(100, false, true), "target rejected (%s)", s.c.reason());
    CHECK(s.c.cfg.duty_max <= 0.7f, "duty cap %.2f", s.c.cfg.duty_max);

    Sim idle;
    idle.d.h = 90.0;
    idle.current_available = false;
    idle.bus_available = false;
    idle.run(0.1);
    idle.c.restore_position((int32_t) ((idle.d.h - 66.0) * idle.d.cpc));
    apply_build_stage(idle.c.cfg, 2);
    idle.d.bot_wire_broken = true;
    idle.run(0.1);
    CHECK(idle.c.state() == FAULT &&
          std::strcmp(idle.c.reason(), "Bottom limit at wrong height - check wiring") == 0,
          "R1 idle wire break -> exact FAULT (%s)", idle.c.reason());

    Sim moving;
    moving.d.h = 90.0;
    moving.current_available = false;
    moving.bus_available = false;
    moving.run(0.1);
    moving.c.restore_position((int32_t) ((moving.d.h - 66.0) * moving.d.cpc));
    apply_build_stage(moving.c.cfg, 2);
    moving.c.jog(-1);
    moving.run(0.2);
    moving.d.bot_wire_broken = true;
    moving.run(0.1);
    CHECK(moving.c.state() == FAULT &&
          std::strcmp(moving.c.reason(), "Bottom limit at wrong height - check wiring") == 0,
          "R1 moving-down wire break -> exact FAULT (%s)", moving.c.reason());
    CHECK(moving.c.height_cm() > moving.c.cfg.h_home + 20.0f && moving.c.pos_counts() != 0,
          "wire break did not reset the homed position (height %.2f, pos %d)",
          moving.c.height_cm(), moving.c.pos_counts());
  }
  {
    printf("T34 stage 3: INA226 required, presets/targets on, HA moves off\n");
    Sim s;
    apply_build_stage(s.c.cfg, 3);
    s.run(0.1);
    CHECK(s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc)), "position restore allowed");
    CHECK(!s.c.goto_cm(100, true, true), "HA target rejected even with Remote on (%s)", s.c.reason());
    CHECK(s.c.goto_cm(100, false, true), "local preset/target accepted");
    s.settle();
    CHECK(std::fabs(s.d.h - 100) < 0.25, "at 100 cm h=%.2f", s.d.h);
    s.current_available = false;
    s.bus_available = false;
    s.run(0.5);
    s.c.goto_cm(80, false, true);
    s.run(0.5, [&] { return s.c.state() == FAULT; });
    CHECK(s.c.state() == FAULT && std::strstr(s.c.reason(), "sensor unavailable"), "no INA226 -> FAULT (%s)", s.c.reason());
    Sim j;
    apply_build_stage(j.c.cfg, 3);
    j.run(0.1);
    j.c.restore_position((int32_t) ((j.d.h - 66.0) * j.d.cpc));
    j.c.cfg.stall_grace_ms = 5000;
    j.d.jam_up = j.d.h;
    j.c.goto_cm(100, false, true);
    j.run(12.0, [&] { return j.c.state() == FAULT; });
    CHECK(j.c.state() == FAULT && j.saw_backoff, "jam -> current backoff + FAULT (%s)", j.c.reason());
  }
  {
    printf("T35 stage 4/5: HA moves allowed (per Remote switch)\n");
    for (int st = 4; st <= 5; st++) {
      Sim s;
      apply_build_stage(s.c.cfg, st);
      s.run(0.1);
      s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
      CHECK(!s.c.goto_cm(100, true, false), "stage %d: HA move rejected with Remote off", st);
      CHECK(s.c.goto_cm(100, true, true), "stage %d: HA move accepted with Remote on", st);
      s.c.announce_stage();
      CHECK(s.c.cfg.duty_max == 0.9f && s.c.cfg.jog_max_ms == 0, "stage %d: full speed, no per-press cap", st);
    }
  }
  {
    printf("T36 upward overcurrent: back off down, then latch FAULT\n");
    Sim s;
    s.d.h = 90.0;
    s.d.free_cps = 30000;  // downward escape completes before the 3 s safety cap
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.c.cfg.i_limit_up = 3.0f;
    s.c.cfg.i_abs_max = 100.0f;
    s.c.cfg.i_supply_max = 100.0f;
    s.c.cfg.stall_grace_ms = 5000;
    s.d.jam_up = 90.3;
    s.c.goto_cm(110, false, true);
    bool tripped = false, drove_up_after_trip = false;
    double trip_h = s.d.h;
    uint32_t end = s.t + 8000;
    while (s.t < end && s.c.state() != FAULT) {
      s.tick();
      if (!tripped && s.c.state() == STOPPING && std::strstr(s.c.reason(), "Overcurrent")) {
        tripped = true;
        trip_h = s.d.h;
      }
      if (tripped && s.c.duty() > 0.0f && s.c.dir() > 0) drove_up_after_trip = true;
    }
    double backed_off = trip_h - s.d.h;
    CHECK(tripped && s.saw_down_backoff, "upward overload entered downward BACKOFF");
    CHECK(s.c.state() == FAULT && std::strcmp(s.c.reason(), "Collision going up - backed off") == 0,
          "backoff ends in the required latched FAULT (%s)", s.c.reason());
    CHECK(std::fabs(backed_off - s.c.cfg.backoff_up_cm) < 0.35,
          "backed off %.2f cm (configured %.2f cm)", backed_off, s.c.cfg.backoff_up_cm);
    CHECK(!drove_up_after_trip, "motor was never driven upward after the trip");
  }
  {
    printf("T37 upward stall: backoff + FAULT; dead encoder faults during backoff\n");
    Sim s;
    s.d.h = 90.0;
    s.d.free_cps = 30000;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.c.cfg.i_limit_up = 100.0f;
    s.c.cfg.i_abs_max = 100.0f;
    s.c.cfg.i_supply_max = 100.0f;
    s.d.jam_up = s.d.h;
    s.c.goto_cm(110, false, true);
    s.run(8.0, [&] { return s.c.state() == FAULT; });
    CHECK(s.saw_down_backoff && s.c.state() == FAULT &&
          std::strcmp(s.c.reason(), "Collision going up - backed off") == 0,
          "upward encoder stall backed off then faulted (%s)", s.c.reason());

    Sim dead;
    dead.d.h = 90.0;
    dead.d.free_cps = 30000;
    dead.run(0.1);
    dead.c.restore_position((int32_t) ((dead.d.h - 66.0) * dead.d.cpc));
    dead.c.cfg.i_limit_up = 100.0f;
    dead.c.cfg.i_abs_max = 100.0f;
    dead.c.cfg.i_supply_max = 100.0f;
    dead.d.jam_up = dead.d.h;
    dead.c.goto_cm(110, false, true);
    bool killed = false;
    uint32_t backoff_at = 0;
    uint32_t end = dead.t + 8000;
    while (dead.t < end && dead.c.state() != FAULT) {
      dead.tick();
      if (!killed && dead.c.state() == BACKOFF) {
        killed = true;
        backoff_at = dead.t;
        dead.d.kill_encoder();
      }
    }
    CHECK(killed && dead.c.state() == FAULT && std::strstr(dead.c.reason(), "Stall during backoff"),
          "dead encoder during backoff -> FAULT (%s)", dead.c.reason());
    CHECK(dead.t - backoff_at <= dead.c.cfg.backoff_max_ms + 20,
          "backoff failure stopped within cap: %u ms", dead.t - backoff_at);
  }
  {
    printf("T38 loop stall: stale-sensor grace, but normal sensor loss still faults\n");
    Sim s;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.c.goto_cm(110, false, true);
    s.tick();
    s.current_available = false;
    s.t += 300;
    s.c.step(s.in());
    CHECK(s.c.state() != FAULT && s.c.take_loop_stall() && s.c.loop_stall_count() == 1,
          "300 ms loop stall warns and does not latch a stale-sensor fault");
    s.current_available = true;
    s.t += 20;
    s.c.step(s.in());
    s.run(0.3);
    CHECK(s.c.state() == MOVING_UP, "motion continues after a fresh sample arrives (%s)", state_name(s.c.state()));

    Sim lost;
    lost.run(0.1);
    lost.c.restore_position((int32_t) ((lost.d.h - 66.0) * lost.d.cpc));
    lost.c.goto_cm(110, false, true);
    lost.run(0.2);
    uint32_t lost_at = lost.t;
    lost.current_available = false;
    lost.run(0.5, [&] { return lost.c.state() == FAULT; });
    CHECK(lost.c.state() == FAULT && std::strstr(lost.c.reason(), "Current sensor unavailable"),
          "normal-loop sensor loss still latches FAULT (%s)", lost.c.reason());
    CHECK(lost.t - lost_at <= lost.c.cfg.sensor_fresh_ms + 20,
          "normal-loop freshness timing unchanged: %u ms", lost.t - lost_at);

    Sim idle;
    idle.run(0.1);
    idle.t += 300;  // OLED-like blocking redraw while standing still
    idle.c.step(idle.in());
    CHECK(!idle.c.take_loop_stall() && idle.c.loop_stall_count() == 0,
          "idle redraw is not counted as a control-loop stall");
  }
  {
    printf("T39 stuck arrow: stale UP is ignored and DOWN jogs normally\n");
    using namespace skarsta_btn;
    Arrows a;
    CHECK(a.press(+1, 0, false) == NONE && a.tick(200, false) == JOG_UP, "UP begins as a normal jog");
    CHECK(a.tick(70000, false) == JOG_RELEASE && a.up_stuck(), "UP held 70 s is released logically and flagged stuck");
    CHECK(a.press(-1, 70020, false) == NONE && a.tick(70200, false) == JOG_DOWN && !a.chord_active(),
          "DOWN alone jogs without forming a chord");
    a.release(-1, 70300);
    a.release(+1, 70320);
    CHECK(!a.up_stuck(), "physical UP release clears its stuck flag");
    Arrows b;  // a full-stroke jog held ~100 s while the desk moves is not "stuck"
    CHECK(b.press(+1, 0, false) == NONE && b.tick(200, false) == JOG_UP, "long jog starts");
    bool flagged = false;
    for (uint32_t t = 220; t <= 100000; t += 20) { if (b.tick(t, true) != NONE || b.up_stuck()) flagged = true; }
    CHECK(!flagged, "UP held 100 s while busy jogging is not flagged stuck");
    CHECK(b.tick(100020 + 60001, false) == JOG_RELEASE && b.up_stuck(),
          "after the desk stops (soft limit) a further 60 s hold is flagged stuck");
  }
  {
    printf("T40 preset buttons: 300 ms minimum, 400 ms cancellable pre-start\n");
    using namespace skarsta_btn;
    Presets p;
    p.press(1, 0);
    CHECK(p.release(1, 200, false).action == PRESET_NONE && p.tick(1000).action == PRESET_NONE,
          "0.2 s press does nothing");
    p.press(2, 1100);
    PresetEvent armed = p.release(2, 1600, false);
    CHECK(armed.action == PRESET_PRESTART && armed.preset == 2 && p.active(), "0.5 s press opens pre-start window");
    CHECK(p.flash_on(1610) && !p.flash_on(1700) && p.flash_on(1780), "pre-start emits a quick double flash");
    CHECK(p.tick(1999).action == PRESET_NONE && p.tick(2000).action == PRESET_START,
          "preset starts only after 400 ms");
    p.press(3, 3000);
    p.release(3, 3500, false);
    PresetEvent cancelled = p.press(0, 3700);
    CHECK(cancelled.action == PRESET_CANCEL && cancelled.preset == 3 && !p.active(),
          "any button press inside the window cancels it");
    CHECK(p.tick(4500).action == PRESET_NONE, "cancelled preset never starts later");
  }
  {
    printf("T41 backlight: HA-off FAULT still blinks; HA-off IDLE stays dark\n");
    using namespace skarsta_bl;
    CHECK(std::fabs(level(FAULTED, 0.0f, 100) - 0.60f) < 1e-4 && level(FAULTED, 0.0f, 600) == 0.0f,
          "HA-off FAULT blinks at the default 60 %% level");
    CHECK(std::fabs(attention_on_level(0.0f) - kFaultOffLevel) < 1e-4,
          "HA-off preset warning uses the same safety fallback level");
    CHECK(level(NORMAL, 0.0f, 100) == 0.0f, "HA-off IDLE output is zero");
  }
  {
    printf("T43 zero-current plausibility faults only after sustained drive\n");
    Sim s;
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - 66.0) * s.d.cpc));
    s.current_reads_zero = true;
    s.c.goto_cm(110, false, true);
    s.run(0.35);
    CHECK(s.c.state() != FAULT, "normal start/inrush does not false-trip before 300 ms at duty >= 0.3");
    s.run(1.0, [&] { return s.c.state() == FAULT; });
    CHECK(s.c.state() == FAULT && std::strcmp(s.c.reason(), "Current sensor reads zero") == 0,
          "sustained zero reading -> exact FAULT (%s)", s.c.reason());
  }
  {
    printf("T44 preset cancel by arrow suppresses both arrows until release\n");
    using namespace skarsta_btn;
    Presets p;
    Arrows a;
    p.press(1, 0);
    CHECK(p.release(1, 400, false).action == PRESET_PRESTART, "P1 opens pre-start");
    PresetEvent cancelled = p.press(0, 500);
    Action discarded = a.press(+1, 500, true);  // YAML feeds busy=true and discards STOP
    CHECK(cancelled.action == PRESET_CANCEL && discarded == STOP && a.suppressed(),
          "cancelling UP is consumed and arrow suppression is armed");
    CHECK(a.press(-1, 520, false) == NONE && a.tick(4000, false) == NONE && !a.chord_active(),
          "holding UP+DOWN after cancel cannot become a chord or DOWN jog");
    a.release(-1, 4020);
    a.release(+1, 4040);
    CHECK(!a.suppressed(), "suppression clears only after both arrows are released");
  }
  {
    printf("T45 preset release while busy cannot arm pre-start\n");
    using namespace skarsta_btn;
    Presets p;
    p.press(2, 0);
    CHECK(p.release(2, 500, true).action == PRESET_NONE && !p.active() &&
          p.tick(1000).action == PRESET_NONE,
          "release after a moving-desk STOP is ignored permanently");
  }
  {
    printf("T46 latched fault reason survives restart and clear requests one write\n");
    Sim first;
    first.run(0.1);
    first.c.fault("Current sensor reads zero");
    first.tick();
    CHECK(first.persisted_fault == 1 && first.persisted_fault_reason == FAULT_REASON_CURRENT_ZERO,
          "FAULT transition stores flag and short reason code");
    Controller rebooted;
    Inputs in;
    in.now_ms = 20;
    in.count = 1234;
    rebooted.step(in);
    rebooted.restore_fault(first.persisted_fault_reason);
    CHECK(rebooted.state() == FAULT &&
          std::strcmp(rebooted.reason(), "Fault before restart: Current sensor reads zero") == 0,
          "boot restores exact prefixed FAULT reason (%s)", rebooted.reason());
    CHECK(!rebooted.take_fault_persist_request(), "restore itself does not rewrite flash");
    rebooted.clear_fault();
    CHECK(rebooted.state() == NOT_HOMED && rebooted.take_fault_persist_request() &&
          rebooted.persisted_fault_reason() == FAULT_REASON_NONE,
          "clear requests one persisted flag clear");
    CHECK(!rebooted.take_fault_persist_request(), "clear persistence request is one-shot");
    CHECK(FAULT_REASON_BOTTOM_WRONG_HEIGHT == 23 && FAULT_REASON_BOTTOM_DOES_NOT_RELEASE == 24,
          "new fault codes are appended as 23/24");
    CHECK(fault_reason_code(fault_reason_text(FAULT_REASON_BOTTOM_WRONG_HEIGHT)) ==
              FAULT_REASON_BOTTOM_WRONG_HEIGHT &&
          fault_reason_code(fault_reason_text(FAULT_REASON_BOTTOM_DOES_NOT_RELEASE)) ==
              FAULT_REASON_BOTTOM_DOES_NOT_RELEASE,
          "new fault reason text/code mappings round-trip");
  }
  {
    printf("T47 R2: broken bottom wire faults an upward move after 5 cm\n");
    Sim s;
    apply_build_stage(s.c.cfg, 2);
    s.current_available = false;
    s.bus_available = false;
    s.d.h = s.d.h_bottom_sw;
    s.d.bot_wire_broken = true;
    s.run(0.1);
    double h0 = s.d.h;
    CHECK(s.c.jog(+1), "up jog starts with the bottom wire open");
    s.run(25.0, [&] { return s.c.state() == FAULT; });
    double travel = s.d.h - h0;
    CHECK(s.c.state() == FAULT &&
          std::strcmp(s.c.reason(), "Bottom switch does not release - check wiring") == 0,
          "R2 -> exact FAULT (%s)", s.c.reason());
    CHECK(travel >= 4.8 && travel <= 5.2, "R2 trips after %.2f cm of upward travel", travel);
  }
  {
    printf("T48 bottom trip with real drift below 3 cm still re-homes\n");
    Sim s;
    s.d.h = 70.0;
    s.d.h_bottom_sw = 68.0;  // physical trip moved 2 cm upward since the previous home
    s.run(0.1);
    s.c.restore_position((int32_t) ((s.d.h - s.c.cfg.h_home) * s.d.cpc));
    s.c.jog(-1);
    s.settle();
    CHECK(s.c.state() == IDLE && s.c.homed(), "normal drift re-home completes (%s)", s.c.reason());
    CHECK(s.c.last_drift_cm() > 1.8f && s.c.last_drift_cm() < 2.2f,
          "recorded drift %.2f cm stays below R1 threshold", s.c.last_drift_cm());
    CHECK(std::fabs(s.c.height_cm() - s.c.cfg.h_home) < 0.05f,
          "new home is recorded at %.2f cm", s.c.height_cm());
  }
  printf(fails ? "\n%d FAILURES (48 tests)\n" : "\nALL 48 TESTS PASS\n", fails);
  return fails ? 1 : 0;
}
