# Electronics

Everything except the controller sits in one box under the rear edge of the desktop. The controller under the front edge only holds the buttons, the display and the main switch.

![Main board render](images/main-board.png)

## Block diagram

```mermaid
flowchart LR
  PSU["Laptop power supply<br/>20 V, 65 W"] --> FUSE["Fuse T5A"]
  subgraph REAR["Rear box"]
    FUSE -.-> CROW["Schottky diode<br/>reverse polarity crowbar"]
    BUS["+VIN / GND"]
    BUS --> SHUNT["Shunt 0.01 Ω"] --> MD["Cytron MD13S<br/>motor driver"]
    SHUNT -. "Kelvin sense" .-> INA["INA226"]
    BUS --> BUCK["LM2596<br/>5 V"] --> ESP["ESP32 DevKitC"]
    BUCK --> MUX["74HCT153<br/>hardware interlock"]
    BUCK --> SCH["74HCT14<br/>Schmitt trigger"]
    ESP -- "PWM, DIR at 3.3 V" --> MUX -- "PWM, DIR at 5 V" --> MD
    SCH -- "bottom switch OK" --> MUX
    INA -- "I2C bus 1" --> ESP
    ESP -- "PWM 1 kHz" --> BL["Transistor<br/>button backlight"]
  end
  subgraph FRONT["Controller"]
    SW["Main switch<br/>two poles in series"]
    OLED["SSD1306 OLED"]
    BTN["5 buttons with LEDs<br/>up, down, 1, 2, 3"]
  end
  FUSE == "+VIN out" ==> SW == "+VIN back" ==> BUS
  BTN -- "one wire per button" --> ESP
  BL --> BTN
  OLED -- "I2C bus 2" --> ESP
  MD --> MOT["Gearmotor 24 V 1:150<br/>Hall encoder A/B"]
  MOT -- "A/B, shielded cable" --> ESP
  LIM["Bottom limit switch<br/>normally closed"] --> SCH
  LIM --> ESP
  ESP <-- "Wi-Fi" --> HA["Home Assistant"]
```

## Wiring diagram

Every net has a label. The same label means the same wire.

![Wiring diagram](wiring.svg)

## Design choices

- **Hardware interlock.** One 74HCT153 multiplexer sits between the ESP32 and the motor driver. Its address inputs are the PWM and direction signals. Going down, PWM only passes while the bottom limit switch reads OK. Going up, PWM always passes and the firmware guards the top with a software limit, current sensing and a watchdog. The same chip shifts the 3.3 V signals to 5 V for the driver.
- **Fail-safe limit switch.** The switch is normally closed. A cut cable looks the same as "at the limit".
- **Motor off by default.** Pull-down resistors hold PWM and direction low during boot, reset and flashing.
- **High-side current sensing.** The INA226 measures the driver supply through an external shunt, so it also sees the supply voltage. The sensor module stays unmodified.
- **Two I2C buses.** The display has its own bus. A damaged controller cable cannot take down the bus that current protection depends on.
- **One wire per button.** No port expander and no resistor ladder, so fewer ways to fail.
- **The main switch only breaks +VIN.** Both poles are in series. A pulled cable means power off.
- **Position from the motor encoder.** Quadrature is decoded by the ESP32 pulse counter hardware, about 14,000 edges per second at full speed. The bottom limit switch is the reference.

## Boards

| Board | Size | Files |
|---|---|---|
| Main board | 70 × 100 mm | [`pcb/main/`](pcb/main/), [`gerbers/main-board-70x100.zip`](gerbers/main-board-70x100.zip) |
| Controller board | 62 × 26 mm | [`pcb/controller/`](pcb/controller/), [`gerbers/controller-board-62x26.zip`](gerbers/controller-board-62x26.zip) |

Both are two-layer, through-hole only and easy to hand solder. The main board carries the ESP32 in sockets, both logic chips, the input filters and the connectors. The controller board is only a connector breakout for the buttons, their LEDs and the display.

![Controller board render](images/controller-board.png)

The boards were laid out by a script from a netlist, so there is no KiCad schematic. The [wiring diagram](wiring.svg) above is the reference. Open the `.kicad_pcb` files in KiCad 10 to inspect nets and footprints. The custom footprints are in [`pcb/lib/`](pcb/lib/).

Board v1.0 was manufactured and works in this build.
