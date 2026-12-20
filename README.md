# IKEA SKARSTA desk, motorized

A hand-crank IKEA SKARSTA sit/stand desk (article 202.887.36) converted to a motor drive. One geared motor turns the original crank mechanism. An ESP32 running ESPHome handles the buttons, height presets, safety checks and Home Assistant.

Nothing on the desk frame is drilled or cut, and the hand crank still works as a backup.

The build told as a short illustrated story: **[deskalator.dominikmazura.cz](https://deskalator.dominikmazura.cz)**

[![DESKALATOR: a standing desk on graph paper, with the word DESK standing under it and a ruler reading its height](docs/images/deskalator-web.jpg)](https://deskalator.dominikmazura.cz)

![Under the desktop: controller at the front edge, electronics box at the back, motor behind the right leg](docs/images/desk-underside.png)

> This repo documents one finished build. Treat it as inspiration, not as a kit.

## In pictures

<table>
<tr>
<td width="33%" valign="top"><img src="docs/images/drawing-drive.jpg" alt="Drawing: the motor, a coupling and a hex pin lined up in front of the printed bracket on the desk leg"><br><sub>The drive: motor, coupling, hex pin, printed bracket</sub></td>
<td width="33%" valign="top"><img src="docs/images/drawing-box.jpg" alt="Drawing: the control box with its lid off"><br><sub>The control box, lid off</sub></td>
<td width="33%" valign="top"><img src="docs/images/drawing-board.jpg" alt="Drawing: the DESKALATOR circuit board with an ESP32 module"><br><sub>The DESKALATOR board</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><img src="docs/images/build-1-crank.jpg" alt="Photo: the hand crank under the desktop, next to the right leg"><br><sub>Before: IKEA's hand crank</sub></td>
<td width="33%" valign="top"><img src="docs/images/build-2-breadboard.jpg" alt="Photo: an Arduino, a breadboard and a multimeter on a cutting mat"><br><sub>First test on a breadboard</sub></td>
<td width="33%" valign="top"><img src="docs/images/build-3-motor-bench.jpg" alt="Photo: the gearmotor wired to the motor driver, a multimeter beside them"><br><sub>Motor and driver on the bench</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><img src="docs/images/build-4-paper-test.jpg" alt="Photo: an ESP32 module lying on a 1:1 paper print of the board"><br><sub>Paper test of the board at 1:1</sub></td>
<td width="33%" valign="top"><img src="docs/images/build-5-board.jpg" alt="Photo: the bare green circuit board, solder side up"><br><sub>The board as it arrived</sub></td>
<td width="33%" valign="top"><img src="docs/images/build-6-soldering.jpg" alt="Photo: a hand holding the board with the first resistors soldered in"><br><sub>Soldering</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><img src="docs/images/build-7-bracket-template.jpg" alt="Photo: a thin blue printed template held against the bolts under the desktop"><br><sub>Printed template for the bracket's bolt pattern</sub></td>
<td width="33%" valign="top"><img src="docs/images/build-8-box.jpg" alt="Photo: the motor driver and the current sensor on the mounting plate inside the box"><br><sub>Driver and current sensor going into the box</sub></td>
<td width="33%" valign="top"><img src="docs/images/build-9-box-wired.jpg" alt="Photo: the finished control box with the lid off, full of wires"><br><sub>The finished box, lid off</sub></td>
</tr>
</table>

The drawings come from the [illustrated build story](https://deskalator.dominikmazura.cz).

## How it works

The SKARSTA has a 6 mm hex socket in the right leg. The crank goes in from the front. The socket runs through the whole leg head, so the motor drives it from the back.

```
motor (37 mm gearmotor, offset shaft)
  └─ jaw coupling
       └─ 6 mm hex pin, 49 mm long
            └─ IKEA gearbox in the right leg
                 └─ original cross shaft
                      └─ left leg
```

- **The motor hangs behind the right leg.** The hex socket sits only 15 mm under the desktop, so a motor with a centred shaft does not fit. A gearmotor with an offset shaft does: the shaft lines up with the socket and the body hangs below it.
- **The bracket uses two bolts that are already there.** The two M8 bolts of the rear rail are swapped for longer ones. A stack of steel washers carries the bolt preload, so the printed part is not squeezed.
- **The crank stays usable.** The hex pin only takes the rear part of the socket. Pull the front cap, push the crank in from the front and turn.
- **One limit switch at the bottom.** A clip on the leg holds a microswitch that clicks 3 cm above the IKEA end stop. The firmware homes against it. The top limit is software only.

## What is in the box

| Part | What it does |
|---|---|
| Chihai CHR-GM37-550ABHL, 24 V, 1:150, Hall encoder | drives the crank mechanism and reports position |
| ESP32 DevKitC | runs the firmware |
| Cytron MD13S | motor driver |
| INA226 with an external 0.01 Ω shunt | measures supply current for collision and overload detection |
| 74HCT153 and 74HCT14 | hardware interlock: the bottom limit switch blocks downward drive even if the firmware hangs |
| LM2596 buck converter | 5 V for the logic |
| 20 V 65 W laptop power supply | powers everything |
| Fuse and a two-pole main switch | the switch on the controller is also the emergency stop |
| SSD1306 OLED and five backlit 16 mm buttons | the controller under the front edge: up, down, three presets |
| Two custom PCBs | main board in the rear box, connector board in the controller |

## Features

- Height in centimetres, readable on the display and in Home Assistant
- Hold up or down to move, tap a preset to go there, hold a preset for 2 seconds to save it
- Any button stops a running move
- Works without Wi-Fi and without Home Assistant
- Remembers its position after a power cut at rest
- Home Assistant: height, target, cover entity, presets, state, fault, current and voltage

## Safety

A desk that moves on its own can hurt someone. These are the measures designed into this build. The times are design targets.

- The bottom limit switch cuts downward drive in hardware, with no firmware involved
- A broken limit switch cable reads as "at the limit"
- The motor stays off during boot, reset and firmware updates
- Overcurrent stops the move within 150 ms, a stall within 1 second
- A collision stops the move, backs off 1.5 cm and raises a fault
- Faults never clear themselves and survive a restart
- Moves from Home Assistant are switched off after every start and must be enabled by hand
- A printed guard covers the spinning coupling

**One honest limit:** the leg screw is self-locking, so going down the motor current barely changes until an obstacle carries the full weight of the desk. Collision detection on the way down protects the desk, not a knee or a hand. Only move the desk when you can see under it.

## Repository layout

| Folder | Contents |
|---|---|
| [`printed-parts/`](printed-parts/) | STL files, the OpenSCAD source and PrusaSlicer profiles |
| [`firmware/`](firmware/) | ESPHome config, the control logic in plain C++ and its PC simulation tests |
| [`electronics/`](electronics/) | block diagram, design choices, KiCad boards and gerbers |
| [`docs/design-notes.md`](docs/design-notes.md) | why it is built this way, and the prior art behind it |

## Firmware

The motion logic lives in `firmware/skarsta_logic.h` as plain C++ with no ESPHome dependency. `firmware/test/sim_test.cpp` runs it against a simulated desk on a PC. The YAML file only reads inputs, calls the controller every 20 ms and writes PWM and direction.

```
cp firmware/secrets.example.yaml firmware/secrets.yaml   # fill in your values
esphome compile firmware/skarsta.yaml
```

The calibration values in `skarsta.yaml` (`counts_per_cm`, `h_home`, `h_min`, `h_max`, `invert_encoder`, current limits) are placeholders. Every desk needs its own. Measure them before the first real move.

## If you build your own

- **Measure the socket height first.** 15 mm under the desktop decides the whole drive layout.
- **Print the fit template before the bracket.** It takes 14 minutes and shows whether the bolt positions match.
- **Calibrate travel with a tape measure.** The real gear ratio differs from the nominal one by several percent.
- **Set current limits from real runs.** Limits that are too tight read normal moves as collisions.

## Disclaimer

This is a personal project. It is not affiliated with or endorsed by IKEA. SKARSTA is a product name of Inter IKEA Systems B.V. Modifying your desk is at your own risk and voids any warranty.

## License

[MIT](LICENSE)
