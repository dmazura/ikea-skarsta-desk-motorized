"""quad_encoder - 4x quadrature encoder on the ESP32 hardware PCNT peripheral.

Why not the stock components:
  * pulse_counter  - HW PCNT, but single channel (no direction).
  * rotary_encoder - quadrature, but GPIO-interrupt based; at ~13.6 k edges/s
                     (12 000 rpm motor shaft x 17 PPR x 4) that is a lot of ISR
                     load next to Wi-Fi and it can lose counts.
This component counts in hardware (zero CPU per edge), with direction, and
extends the 16-bit counter to 32 bit in the driver (accum_count).

Usage from lambdas:  id(enc).get_count(), id(enc).set_count(0)
"""

import esphome.codegen as cg
import esphome.config_validation as cv
from esphome import pins
from esphome.components.esp32 import include_builtin_idf_component
from esphome.const import CONF_ID

DEPENDENCIES = ["esp32"]
CODEOWNERS = []

CONF_PIN_A = "pin_a"
CONF_PIN_B = "pin_b"
CONF_GLITCH_FILTER = "glitch_filter"
CONF_INVERT = "invert_direction"

quad_encoder_ns = cg.esphome_ns.namespace("quad_encoder")
QuadEncoder = quad_encoder_ns.class_("QuadEncoder", cg.Component)

CONFIG_SCHEMA = cv.Schema(
    {
        cv.GenerateID(): cv.declare_id(QuadEncoder),
        cv.Required(CONF_PIN_A): pins.internal_gpio_input_pin_schema,
        cv.Required(CONF_PIN_B): pins.internal_gpio_input_pin_schema,
        # PCNT glitch filter max is 1023 APB ticks = ~12.7 us @ 80 MHz
        cv.Optional(CONF_GLITCH_FILTER, default="1us"): cv.All(
            cv.positive_time_period_nanoseconds,
            cv.Range(max=cv.TimePeriod(nanoseconds=12000)),
        ),
        cv.Optional(CONF_INVERT, default=False): cv.boolean,
    }
).extend(cv.COMPONENT_SCHEMA)


async def to_code(config):
    include_builtin_idf_component("esp_driver_pcnt")
    var = cg.new_Pvariable(config[CONF_ID])
    await cg.register_component(var, config)
    pin_a = await cg.gpio_pin_expression(config[CONF_PIN_A])
    cg.add(var.set_pin_a(pin_a))
    pin_b = await cg.gpio_pin_expression(config[CONF_PIN_B])
    cg.add(var.set_pin_b(pin_b))
    cg.add(var.set_glitch_ns(config[CONF_GLITCH_FILTER].total_nanoseconds))
    cg.add(var.set_invert(config[CONF_INVERT]))
