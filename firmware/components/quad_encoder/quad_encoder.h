#pragma once

#include "esphome/core/component.h"
#include "esphome/core/hal.h"

#include <driver/pulse_cnt.h>

namespace esphome {
namespace quad_encoder {

// 4x quadrature decoder on one ESP32 PCNT unit (2 channels).
// Count is extended to 32 bit by the IDF driver (accum_count + watch points
// at the 16-bit limits). raw_() filters the IDF pending-watch-point read race.
class QuadEncoder : public Component {
 public:
  void set_pin_a(InternalGPIOPin *p) { this->pin_a_ = p; }
  void set_pin_b(InternalGPIOPin *p) { this->pin_b_ = p; }
  void set_glitch_ns(uint32_t ns) { this->glitch_ns_ = ns; }
  void set_invert(bool inv) { this->invert_ = inv; }

  void setup() override;
  void dump_config() override;
  float get_setup_priority() const override { return setup_priority::HARDWARE; }

  // Signed position in quadrature counts (x4). Positive = "up" after
  // invert_direction is set correctly during commissioning.
  int32_t get_count();
  // Re-reference the position (homing / restore after boot).
  void set_count(int32_t value);
  bool is_ok() const { return this->ok_; }

 protected:
  int32_t raw_();

  InternalGPIOPin *pin_a_{nullptr};
  InternalGPIOPin *pin_b_{nullptr};
  uint32_t glitch_ns_{1000};
  bool invert_{false};
  bool ok_{false};
  int32_t offset_{0};
  int32_t last_driver_count_{0};
  bool have_driver_count_{false};
  pcnt_unit_handle_t unit_{nullptr};
  pcnt_channel_handle_t chan_a_{nullptr};
  pcnt_channel_handle_t chan_b_{nullptr};
};

}  // namespace quad_encoder
}  // namespace esphome
