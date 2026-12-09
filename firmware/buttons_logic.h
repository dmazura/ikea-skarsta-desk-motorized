// Arrow-button logic for the front panel (Rev C.1: no STOP button).
// Pure C++ (no ESPHome deps) so it can be tested on the host (firmware/test/sim_test.cpp).
//
//   - any arrow pressed while the desk moves  -> STOP, then ignore arrows until both released
//   - one arrow held (not moving)             -> jog, but only after jog_delay_ms (150 ms);
//                                                release -> JOG_RELEASE
//   - second arrow within the delay window    -> no jog; both held chord_ms (3 s) -> CHORD
//                                                (YAML: FAULT ? clear_fault() : home())
//   - after STOP or CHORD (or an interrupted chord) nothing more happens until both
//     arrows are released
//   - an arrow held implausibly long is ignored until its physical release
#pragma once
#include <cstdint>

namespace skarsta_btn {

enum Action : int { NONE = 0, STOP, JOG_UP, JOG_DOWN, JOG_RELEASE, CHORD };

class Arrows {
 public:
  uint32_t jog_delay_ms = 150;
  uint32_t chord_ms = 3000;
  uint32_t stuck_ms = 60000;

  // dir: +1 = UP arrow, -1 = DOWN arrow. busy = controller moving/stopping.
  Action press(int dir, uint32_t now, bool busy) {
    set_down_(dir, true, now);
    if (busy) {
      pending_ = 0;
      jogging_ = 0;
      chord_ = false;
      suppress_ = true;
      return STOP;
    }
    if (suppress_) return NONE;
    if (other_down_(dir)) {
      // both arrows held while standing still -> chord (cancels a pending jog)
      pending_ = 0;
      jogging_ = 0;
      chord_ = true;
      chord_since_ = now;
      suppress_ = true;  // no jog/other action until both released
      return NONE;
    }
    pending_ = dir;
    pending_since_ = now;
    return NONE;
  }

  Action release(int dir, uint32_t now) {
    (void) now;
    bool was_stuck = stuck_(dir);
    set_down_(dir, false, now);
    if (was_stuck) {
      stuck_(dir) = false;
      stuck_changed_ = true;
      if (!effective_down_(+1) && !effective_down_(-1)) suppress_ = false;
      return NONE;
    }
    Action a = NONE;
    if (pending_ == dir) pending_ = 0;       // tap shorter than the delay: nothing
    if (jogging_ == dir) { jogging_ = 0; a = JOG_RELEASE; }
    chord_ = false;                          // released early -> no chord action
    if (!effective_down_(+1) && !effective_down_(-1)) suppress_ = false;
    return a;
  }

  // call periodically (e.g. every 20 ms)
  Action tick(uint32_t now, bool busy) {
    Action stuck_action = update_stuck_(+1, now, busy);
    Action down_action = update_stuck_(-1, now, busy);
    if (stuck_action != NONE) return stuck_action;
    if (down_action != NONE) return down_action;
    if (pending_ != 0 && now - pending_since_ >= jog_delay_ms) {
      int d = pending_;
      pending_ = 0;
      if (busy) { suppress_ = true; return NONE; }  // something else started a move
      jogging_ = d;
      return d > 0 ? JOG_UP : JOG_DOWN;
    }
    if (chord_) {
      if (busy) { chord_ = false; return NONE; }     // e.g. HA started a move
      if (now - chord_since_ >= chord_ms) {
        chord_ = false;                               // fires once
        return CHORD;
      }
    }
    return NONE;
  }

  bool suppressed() const { return suppress_; }
  bool chord_active() const { return chord_; }
  bool up_stuck() const { return up_stuck_; }
  bool down_stuck() const { return down_stuck_; }
  bool take_stuck_changed() { bool r = stuck_changed_; stuck_changed_ = false; return r; }

 private:
  void set_down_(int dir, bool v, uint32_t now) {
    bool &down = dir > 0 ? up_ : down_;
    if (v && !down) (dir > 0 ? up_since_ : down_since_) = now;
    down = v;
  }
  bool effective_down_(int dir) const {
    return dir > 0 ? (up_ && !up_stuck_) : (down_ && !down_stuck_);
  }
  bool other_down_(int dir) const { return effective_down_(-dir); }
  bool &stuck_(int dir) { return dir > 0 ? up_stuck_ : down_stuck_; }
  uint32_t held_since_(int dir) const { return dir > 0 ? up_since_ : down_since_; }

  Action update_stuck_(int dir, uint32_t now, bool busy) {
    // A long hold that is actually driving the desk (full stroke ~1 min) is not "stuck":
    // the timer only runs while the arrow is held and the desk stands still.
    if (jogging_ == dir && busy) { (dir > 0 ? up_since_ : down_since_) = now; return NONE; }
    if (!effective_down_(dir) || now - held_since_(dir) <= stuck_ms) return NONE;
    stuck_(dir) = true;
    stuck_changed_ = true;
    if (pending_ == dir) pending_ = 0;
    bool release_jog = jogging_ == dir;
    if (release_jog) jogging_ = 0;
    chord_ = false;
    suppress_ = false;
    int other = effective_down_(-dir) ? -dir : 0;
    if (other != 0 && !release_jog) {
      pending_ = other;
      pending_since_ = now;
    }
    return release_jog ? JOG_RELEASE : NONE;
  }

  bool up_ = false, down_ = false;
  bool up_stuck_ = false, down_stuck_ = false;
  bool stuck_changed_ = false;
  uint32_t up_since_ = 0, down_since_ = 0;
  int pending_ = 0;        // arrow waiting for jog_delay_ms
  uint32_t pending_since_ = 0;
  int jogging_ = 0;        // arrow whose jog was issued
  bool chord_ = false;
  uint32_t chord_since_ = 0;
  bool suppress_ = false;  // ignore arrows until both released
};

inline Arrows &arrows() {
  static Arrows a;
  return a;
}

// Local preset buttons: a valid short press arms a cancellable pre-start
// window. Any physical button press during that window returns CANCEL and is
// consumed; the caller treats it as STOP instead of starting another action.
enum PresetAction : int { PRESET_NONE = 0, PRESET_PRESTART, PRESET_START, PRESET_CANCEL };

struct PresetEvent {
  PresetAction action = PRESET_NONE;
  int preset = 0;
};

class Presets {
 public:
  uint32_t min_press_ms = 300;
  uint32_t max_press_ms = 1000;
  uint32_t prestart_ms = 400;

  // preset 1..3 starts measuring a preset press; 0 is an arrow/other button.
  PresetEvent press(int preset, uint32_t now) {
    if (active_) {
      int cancelled = preset_;
      active_ = false;
      held_ = 0;
      return {PRESET_CANCEL, cancelled};
    }
    if (preset > 0) {
      held_ = preset;
      held_since_ = now;
    }
    return {};
  }

  PresetEvent release(int preset, uint32_t now, bool busy) {
    if (held_ != preset) return {};
    held_ = 0;
    if (busy) return {};  // the press was a STOP; never arm a move from its release
    uint32_t held_ms = now - held_since_;
    if (held_ms < min_press_ms || held_ms > max_press_ms) return {};
    preset_ = preset;
    active_ = true;
    prestart_since_ = now;
    return {PRESET_PRESTART, preset_};
  }

  PresetEvent tick(uint32_t now) {
    if (!active_ || now - prestart_since_ < prestart_ms) return {};
    active_ = false;
    return {PRESET_START, preset_};
  }

  void cancel_hold() { held_ = 0; }
  bool active() const { return active_; }
  int preview_preset() const { return active_ ? preset_ : 0; }
  bool flash_on(uint32_t now) const {
    if (!active_) return false;
    uint32_t t = now - prestart_since_;
    return t < 80 || (t >= 160 && t < 240);
  }

 private:
  bool active_ = false;
  int held_ = 0;
  int preset_ = 0;
  uint32_t held_since_ = 0;
  uint32_t prestart_since_ = 0;
};

inline Presets &presets() {
  static Presets p;
  return p;
}

}  // namespace skarsta_btn
