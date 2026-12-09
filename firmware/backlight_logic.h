// Button backlight pattern (Rev C.2): 5 LEDs of the 16 mm buttons, one PWM channel (GPIO4).
// Pure C++ (no ESPHome deps) so it can be tested on the host (firmware/test/sim_test.cpp).
//
//   user off (HA light off)          -> 0 except the safety FAULT blink
//   IDLE                             -> user brightness (HA light, default 60 %)
//   moving / homing / backoff / stop -> 100 %
//   FAULT                            -> blink 1 Hz (HA off uses default 60 %)
//   NOT_HOMED                        -> slow "breathing": triangle 3 s between 10 % and user level
//
// `user` is the value the ESPHome light writes into its (template) output, i.e. already
// gamma corrected, 0..1. Output is the PWM duty 0..1 for the LEDC channel.
#pragma once
#include <cstdint>

namespace skarsta_bl {

enum Mode : int { NORMAL = 0, MOVING, FAULTED, UNHOMED };

constexpr uint32_t kBlinkPeriodMs = 1000;    // FAULT: 1 Hz
constexpr uint32_t kBreathPeriodMs = 3000;   // NOT_HOMED: 3 s up + down
constexpr float kBreathMin = 0.10f;
constexpr float kFaultOffLevel = 0.60f;

inline float clamp01(float x) { return x < 0.0f ? 0.0f : (x > 1.0f ? 1.0f : x); }
inline float attention_on_level(float user) { return user > 0.0f ? 1.0f : kFaultOffLevel; }

inline float level(Mode m, float user, uint32_t now_ms) {
  user = clamp01(user);
  if (m == FAULTED) {
    float on = attention_on_level(user);
    return (now_ms % kBlinkPeriodMs) < kBlinkPeriodMs / 2 ? on : 0.0f;
  }
  if (user <= 0.0f) return 0.0f;             // HA off remains dark outside FAULT
  switch (m) {
    case MOVING:
      return 1.0f;
    case FAULTED:
      return 0.0f;  // handled above so HA-off can use the safety fallback level
    case UNHOMED: {
      float hi = user < kBreathMin ? kBreathMin : user;
      float ph = (float) (now_ms % kBreathPeriodMs) / (float) kBreathPeriodMs;  // 0..1
      float tri = ph < 0.5f ? ph * 2.0f : (1.0f - ph) * 2.0f;                   // 0..1..0
      return kBreathMin + (hi - kBreathMin) * tri;
    }
    case NORMAL:
    default:
      return user;
  }
}

// Map controller state flags to a mode (kept here so the mapping is tested too).
inline Mode mode_of(bool fault, bool busy, bool homed) {
  if (fault) return FAULTED;
  if (busy) return MOVING;
  if (!homed) return UNHOMED;
  return NORMAL;
}

}  // namespace skarsta_bl
