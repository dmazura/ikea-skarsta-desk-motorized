# Design notes

Why the conversion is built the way it is.

## The desk

The SKARSTA is a crank desk. The crank turns a 6 mm hex in a gearbox in the right leg. A cross shaft under the desktop carries the motion to the left leg, so both legs are synchronized mechanically.

## Prior art

Plenty of people have motorized this desk. These builds shaped this one:

| Project | Taken from it | Done differently here |
|---|---|---|
| [Romain Pellerin](https://romainpellerin.eu/motorizing-an-ikea-skarsta-standing-desk.html) | 37 mm gearmotor on the hex, 6 to 7 mm coupling | 24 V motor, encoder for height, a limit switch |
| [aenniw/skarsta](https://github.com/aenniw/ARDUINO/tree/master/skarsta) | encoder, three presets, a display | encoder inside the motor, homing against a switch and not against the mechanical stop |
| [DerRheingold](https://github.com/DerRheingold/motorized-IKEA-Skarsta) | 24 V | one motor |
| [flosommerfeld](https://github.com/flosommerfeld/ESP8266-IKEA-Skarsta-Trotten-Web-Dashboard) | ESP with a web interface | ESPHome with local logic that works without a server |
| [flurl/motor_trotten](https://github.com/flurl/motor_trotten) | limit switches, ESP32 | the bottom switch also works in hardware, plus current protection |

## Mechanics

**One motor, original mechanics.** The cross shaft keeps the legs level, so one motor on the hex is enough and no tilt control is needed.

**The motor sits behind the right leg.** The hex socket is only 15 mm under the desktop, which rules out a motor with a centred shaft. A gearmotor with an offset shaft lines up with the socket while its body hangs below. Behind the leg nobody sees it and no knee hits it. The socket runs through the whole leg head, so the back works as well as the front.

**The crank stays usable.** The hex pin from the back takes only part of the socket. The crank goes in from the front, and the motor turns backwards through its gearbox while you crank.

**The bracket does not carry bolt preload.** It mounts on the two M8 bolts of the rear rail. Stacks of steel washers inside the bracket carry the preload. The plastic only locates the motor and takes the reaction torque, so it does not creep.

**Nothing is drilled.** The bracket uses existing bolts. The limit switch sits in a clip on the leg, and a two-piece collar around the foot of the inner tube carries the post that presses it.

## Sensing and safety

**Height from the motor encoder.** It comes with the motor and resolves far below a millimetre. Ultrasonic and laser distance sensors pick up legs, carpets and dust.

**Homing against a switch.** Running into the IKEA end stop to find zero wears the gearbox. The switch trips 3 cm above the stop.

**One limit switch, at the bottom.** It is wired into a hardware interlock that works without the firmware. The top is guarded by a software limit, current sensing, stall detection and a watchdog.

**Remote moves off by default.** Nobody can see under the desk from a phone.

## Firmware

**Logic in plain C++ with a simulator.** The state machine has no dependency on ESPHome, so it runs against a simulated desk on a PC. Logic bugs show up there before the motor ever turns.

**Staged bring-up.** The firmware has a `build_stage` setting. Stage 1 only allows hold-to-move at reduced power. Each stage adds one thing: the limit switch and homing, then current sensing and presets, then remote control.

**The encoder checks the motor.** If the encoder disagrees with the commanded direction, the firmware faults. An invert setting handles a motor wired the other way round.
