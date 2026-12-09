#include "quad_encoder.h"
#include "esphome/core/log.h"

#include <climits>
#include <driver/gpio.h>
#include <esp_attr.h>
#include <esp_private/periph_ctrl.h>
#include <esp_rom_gpio.h>
#include <esp_task_wdt.h>
#include <soc/gpio_sig_map.h>
#include <soc/gpio_struct.h>

namespace {

constexpr gpio_num_t MOTOR_PWM_PIN = GPIO_NUM_25;
constexpr gpio_num_t MOTOR_DIR_PIN = GPIO_NUM_26;
constexpr uint32_t MOTOR_PIN_MASK = (1UL << 25) | (1UL << 26);

esp_err_t configure_skarsta_task_wdt() {
  esp_task_wdt_config_t config{};
  config.timeout_ms = 2000;
  config.idle_core_mask = 0;  // ESPHome watches only its loop task
  config.trigger_panic = true;
  return esp_task_wdt_reconfigure(&config);
}

// Runs before ESPHome setup and therefore before its safe-mode early return.
// A second LEDC reset in LEDCOutput::setup() is harmless and normal setup can
// configure the peripheral/matrix from scratch afterwards.
__attribute__((constructor(101))) void skarsta_early_motor_off() {
  periph_module_reset(PERIPH_LEDC_MODULE);
  gpio_reset_pin(MOTOR_PWM_PIN);
  gpio_reset_pin(MOTOR_DIR_PIN);
  gpio_set_level(MOTOR_PWM_PIN, 0);
  gpio_set_level(MOTOR_DIR_PIN, 0);
  gpio_set_direction(MOTOR_PWM_PIN, GPIO_MODE_OUTPUT);
  gpio_set_direction(MOTOR_DIR_PIN, GPIO_MODE_OUTPUT);
  // IDF normally initializes TWDT before app_main; if this is still too early,
  // QuadEncoder::setup() retries after ESPHome's arch_init() subscribed the task.
  (void) configure_skarsta_task_wdt();
}

}  // namespace

// IDF calls this strong user hook from the task-WDT ISR immediately before its
// panic. Only ROM calls and direct MMIO are used: disconnect LEDC from GPIO25,
// select the GPIO output latch, and force both motor control pins low.
extern "C" void IRAM_ATTR esp_task_wdt_isr_user_handler(void) {
  GPIO.out_w1tc = MOTOR_PIN_MASK;   // ESP32 classic: plain uint32_t registers
  GPIO.enable_w1ts = MOTOR_PIN_MASK;
  esp_rom_gpio_connect_out_signal(MOTOR_PWM_PIN, SIG_GPIO_OUT_IDX, false, false);
  esp_rom_gpio_connect_out_signal(MOTOR_DIR_PIN, SIG_GPIO_OUT_IDX, false, false);
}

namespace esphome {
namespace quad_encoder {

static const char *const TAG = "quad_encoder";

#define QE_CHECK(x, what) \
  do { \
    esp_err_t _e = (x); \
    if (_e != ESP_OK) { \
      ESP_LOGE(TAG, "%s failed: %s", what, esp_err_to_name(_e)); \
      this->mark_failed(); \
      return; \
    } \
  } while (0)

void QuadEncoder::setup() {
  esp_err_t wdt_result = configure_skarsta_task_wdt();
  if (wdt_result != ESP_OK)
    ESP_LOGE(TAG, "Failed to set 2 s task watchdog: %s", esp_err_to_name(wdt_result));

  // Pin setup applies the configured pull-ups/pull-downs (GPIO34-39 have none:
  // external 4k7 pull-ups to 3V3 are mandatory there).
  this->pin_a_->setup();
  this->pin_b_->setup();

  pcnt_unit_config_t unit_cfg = {};
  unit_cfg.low_limit = SHRT_MIN;
  unit_cfg.high_limit = SHRT_MAX;
  unit_cfg.flags.accum_count = true;
  QE_CHECK(pcnt_new_unit(&unit_cfg, &this->unit_), "pcnt_new_unit");

  if (this->glitch_ns_ > 0) {
    pcnt_glitch_filter_config_t f = {};
    f.max_glitch_ns = this->glitch_ns_;
    QE_CHECK(pcnt_unit_set_glitch_filter(this->unit_, &f), "glitch filter");
  }

  const int a = this->pin_a_->get_pin();
  const int b = this->pin_b_->get_pin();

  pcnt_chan_config_t ca = {};
  ca.edge_gpio_num = a;
  ca.level_gpio_num = b;

  pcnt_chan_config_t cb = {};
  cb.edge_gpio_num = b;
  cb.level_gpio_num = a;

  // Known, harmless boot message: ESP-IDF 5.5 pcnt_new_channel() always calls
  // gpio_pullup_en() on both pins (no flag to skip it). GPIO34/35 are input-only
  // without internal pull-ups, so that call fails and IDF logs
  // "gpio_pullup_en(85): GPIO number error (input-only pad has no internal PU)"
  // 4x on every boot. The board has external 4k7 pull-ups to 3V3, counting works.
  // esp_log_level_set() cannot mute it: ESPHome builds IDF without
  // CONFIG_LOG_DYNAMIC_LEVEL_CONTROL (checked 2026-11-16).
  QE_CHECK(pcnt_new_channel(this->unit_, &ca, &this->chan_a_), "channel A");
  QE_CHECK(pcnt_new_channel(this->unit_, &cb, &this->chan_b_), "channel B");

  // Standard IDF x4 quadrature decoding (see IDF example "rotary_encoder").
  QE_CHECK(pcnt_channel_set_edge_action(this->chan_a_, PCNT_CHANNEL_EDGE_ACTION_DECREASE,
                                        PCNT_CHANNEL_EDGE_ACTION_INCREASE),
           "edge A");
  QE_CHECK(pcnt_channel_set_level_action(this->chan_a_, PCNT_CHANNEL_LEVEL_ACTION_KEEP,
                                         PCNT_CHANNEL_LEVEL_ACTION_INVERSE),
           "level A");
  QE_CHECK(pcnt_channel_set_edge_action(this->chan_b_, PCNT_CHANNEL_EDGE_ACTION_INCREASE,
                                        PCNT_CHANNEL_EDGE_ACTION_DECREASE),
           "edge B");
  QE_CHECK(pcnt_channel_set_level_action(this->chan_b_, PCNT_CHANNEL_LEVEL_ACTION_KEEP,
                                         PCNT_CHANNEL_LEVEL_ACTION_INVERSE),
           "level B");

  // Watch points on the limits are required for accum_count to extend the count.
  QE_CHECK(pcnt_unit_add_watch_point(this->unit_, SHRT_MIN), "watch low");
  QE_CHECK(pcnt_unit_add_watch_point(this->unit_, SHRT_MAX), "watch high");

  QE_CHECK(pcnt_unit_enable(this->unit_), "enable");
  QE_CHECK(pcnt_unit_clear_count(this->unit_), "clear");
  QE_CHECK(pcnt_unit_start(this->unit_), "start");
  this->ok_ = true;
}

int32_t QuadEncoder::raw_() {
  if (!this->ok_)
    return 0;
  int v = 0;
  if (pcnt_unit_get_count(this->unit_, &v) != ESP_OK)
    return this->invert_ ? -this->last_driver_count_ : this->last_driver_count_;
  if (this->have_driver_count_) {
    // IDF 5.5 forms this value as hw_count + accum_value without excluding a
    // pending limit watch-point ISR. One read can therefore jump by ~32767.
    // At the desk's speed a real 20 ms delta is far below 16384, so re-read a
    // suspicious sample and retain the last good value if the ISR is still pending.
    for (int retry = 0; retry < 3; retry++) {
      int64_t delta = (int64_t) v - this->last_driver_count_;
      if (delta >= -16384 && delta <= 16384) break;
      int reread = 0;
      if (pcnt_unit_get_count(this->unit_, &reread) != ESP_OK) break;
      v = reread;
    }
    int64_t delta = (int64_t) v - this->last_driver_count_;
    if (delta < -16384 || delta > 16384)
      v = this->last_driver_count_;
  }
  this->last_driver_count_ = v;
  this->have_driver_count_ = true;
  return this->invert_ ? -v : v;
}

int32_t QuadEncoder::get_count() { return this->raw_() + this->offset_; }

void QuadEncoder::set_count(int32_t value) { this->offset_ = value - this->raw_(); }

void QuadEncoder::dump_config() {
  ESP_LOGCONFIG(TAG, "Quadrature encoder (HW PCNT, x4)");
  LOG_PIN("  Pin A: ", this->pin_a_);
  LOG_PIN("  Pin B: ", this->pin_b_);
  ESP_LOGCONFIG(TAG, "  Glitch filter: %u ns, invert: %s, ok: %s", (unsigned) this->glitch_ns_,
                YESNO(this->invert_), YESNO(this->ok_));
}

}  // namespace quad_encoder
}  // namespace esphome
