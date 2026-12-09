# Printed parts

All parts are generated from one parametric OpenSCAD model, [`source/skarsta_mount.scad`](source/skarsta_mount.scad). The STL files in [`stl/`](stl/) are ready to slice.

Printed on a Prusa MINI+ (180 × 180 mm bed) with a 0.4 mm nozzle, 0.2 mm layers, PLA, no supports unless noted. Profiles are in [`slicer-profiles/`](slicer-profiles/).

## Drive

| File | Part | Notes |
|---|---|---|
| `bracket-fit-template.stl` | Fit template | Print this first. A 1 mm strip that slips over the two rear M8 bolt heads and shows whether the bracket will line up with the hex socket. About 14 min, 4 g. |
| `motor-bracket.stl` | Motor bracket | Holds the gearmotor behind the right leg on the two M8 bolts of the rear rail. Print it with the motor face on the bed, rotated 45°, so the motor torque runs along the layers. About 6 h 15 min, 108 g. Takes two M3 heat-set inserts. |
| `coupling-guard.stl` | Coupling guard | Covers the spinning coupling from below. The desktop covers it from above. Fit it before the first run on the desk. |
| `front-cap.stl` | Front cap | Plugs the front crank hole. Held by a cable tie. Remove it to use the hand crank. |

## Limit switch

| File | Part | Notes |
|---|---|---|
| `limit-switch-clip.stl` | Switch clip | Clamps onto the leg and holds the microswitch. Nothing is drilled. |
| `tube-collar-left.stl`, `tube-collar-right.stl` | Tube collar | Two halves that clamp around the foot of the inner leg tube. The left half carries the post that presses the switch. |

## Electronics box

| File | Part | Notes |
|---|---|---|
| `electronics-plate-a.stl`, `electronics-plate-b.stl` | Mounting plate | Sits on the floor of an off-the-shelf enclosure and carries the main board, motor driver, buck converter, current sensor and shunt. Split in two because the full plate (189 × 111 mm) does not fit the MINI bed. About 5 h and 86 g in total. |

## Controller

| File | Part | Notes |
|---|---|---|
| `controller-case.stl` | Case | Holds five 16 mm buttons, the OLED and the main switch. Mounts under the front edge of the desktop. Needs painted supports under the display window and the switch cutout. |
| `controller-lid.stl` | Lid | Closes the case from below and carries the connector board. |
| `display-holder.stl` | Display holder | Holds the OLED module behind its window. |

## Before you print

The model is fitted to one desk and to the exact parts used in this build. Measure your own desk, your switch, your enclosure and your buttons before printing. The variables at the top of the OpenSCAD file control every dimension.
