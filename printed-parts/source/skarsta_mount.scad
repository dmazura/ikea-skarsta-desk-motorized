// =============================================================================
// IKEA SKARSTA - right leg motorization (parametric model)
// Rev J (2026-10-14): bottom limit switch only, the top position is guarded by the software limit h_max.
// Rev I (2026-10-14): Chihai CHR-GM37-550ABHL 1:150 drive coaxial behind the REAR face of the leg, 6 mm hex pin from the back, coupling D25×L30 6×7,
//   printed motor bracket on 2 M8 bolts of the rear rail (M8 washer posts) + coupling guard + bracket_template fit template. See block "DRIVE Rev I".
//
//   PART = "assembly"   -> Rev I: leg head, rails, bolts, hex pin, coupling, motor, bracket, guard, front cap
//   PART = "exploded"   -> Rev I: exploded drive assembly
//   PART = "drive_side" -> Rev I: side section through the socket axis with gap dimensions under the desktop (dv_detail = true: top detail only)
//   PART = "motor_bracket" -> Rev I: printable motor bracket (PETG, rear face on the bed) (-> motor_bracket.stl)
//   PART = "bracket_template" -> Rev I: 3 mm fit template over the rear M8 heads, hole for a 6 mm hex key on the socket axis (-> bracket_template.stl)
//   PART = "template_view" -> Rev I: fit template slid onto the rear rail + hex key in the socket (bolt position check)
//   PART = "print"      -> OBSOLETE: frozen old 36GP adapter (skarsta_mount.stl is no longer generated, the file stays as an archive)
//   PART = "base"       -> OBSOLETE: old adapter in mounting position
//   PART = "full"       -> full build: desk, RIGHT leg, drive, bottom limit switch, at the BACK the box
//                          (transparent lid) + PSU + socket, at the FRONT only the controller, cables
//   PART = "box"        -> box only, without lid (interior + row of cable glands in the right wall)
//   PART = "leg"        -> leg with bottom limit switch and cam (ramp + dwell), cable
//   PART = "leg_explain"-> explanatory image: leg 2× side by side (h_min / h_max), colors
//                          moving / fixed, cable clips, labels with arrows
//   PART = "panel_print"-> printable CONTROLLER (PETG) in print orientation, pp_part selects the part:
//                          "front" case (-> front_panel.stl), "back" rear lid
//                          (-> front_panel_back.stl), "inlay" white labels for AMS
//                          (-> front_panel_inlay.stl), "all" = everything side by side (render)
//   PART = "panel_inside"-> controller without lid, rear view: SKARSTA-PANEL connector board + envelopes (collision check)
//   PART = "panel_view" -> controller mounted under the front edge of the desktop (beauty shot)
//   PART = "under_layout"-> bottom view of the whole desktop underside with labels (what is at the back / front)
//   Rev E - more printable parts (each in print orientation, both halves side by side):
//   PART = "rocker_coupon" -> test coupon: MIRS-201-4 switch cutout (Rev J, previously Bulgin) + 16 mm button hole (-> rocker_coupon.stl)
//   PART = "clip_bottom"-> bottom clip: 2 halves, D2F side plate behind the rear tube wall with ±2 mm slots (-> clip_bottom.stl)
//   PART = "foot_post"  -> REMOVED 2026-11-28: clamp with post on the foot (v5), it shifted after being kicked -> replaced by tube_collar
//   PART = "tube_collar"-> collar with post at the foot end of the narrower tube (2026-11-28, replaces foot_post): 2 parts on their side (-> tube_collar.stl)
//   PART = "tube_collar_view" -> exploded view of the collar (piece of the foot and narrower tube, both parts, screws and nuts)
//   Rev G - more printable parts:
//   PART = "box_plate"  -> mounting plate in the box (2026-11-13: 192 × 113.6 × 6.5 on the floor, pockets for 16 floor posts, 8 screws M3 × 8, M3 posts Ø8.5,
//                          LM2596 upright on its edge along Y, 13FR010E shunt seats, WAGO pockets with latch hooks) (-> box_plate.stl)
//   PART = "box_plate_a" / "box_plate_b" -> the same split for Prusa MINI (X up to / from bp_split_x)
//   PART = "box_template" -> 2D paper template of the mounting plate 1:1 (export SVG -> PDF A4, print at 100 %)
//   PART = "box_hanger" -> REMOVED 2026-11-13 (the box has no ears, it is screwed lid down with its floor against the desk)
//   PART = "coupling_guard" -> Rev I: guard for the D25×L30 coupling + hex pin = U-shell open towards the desktop, 2× M3 from below into the bracket
//                          (-> coupling_guard.stl) - MANDATORY before the first run on the desk
//   PART = "front_cap"  -> front cap for the FRONT crank opening (Rev I: plug into the bushing, 2 lugs for a 2.5 mm cable tie) (-> front_cap.stl)
//   PART = "box_hung"   -> box screwed lid down under the desktop (check)
//   PART = "guard_view" -> Rev I: drive with transparent guard (top), emergency crank from the front with hex pin in the leg (bottom)
//
//   PRINTABLE PARTS (STL): motor_bracket, coupling_guard, front_cap, front_panel, front_panel_back, front_panel_inlay,
//   rocker_coupon, clip_bottom, tube_collar, box_plate (box_plate_a + box_plate_b for MINI)
//   (Rev E: PSU cradle removed, ENGAGED switch removed. Rev I: skarsta_mount.stl = OBSOLETE archive of the old adapter)
//
//   openscad -D 'PART="motor_bracket"' -o motor_bracket.stl skarsta_mount.scad
//   openscad -D 'PART="panel_print"' -o front_panel.stl skarsta_mount.scad
//
// Coordinates: X = desk width, +X = to the RIGHT as seen by the seated user.
//              The crank (and so the motor) is on the RIGHT leg -> the desktop continues towards −X.
//              Y = depth (crank axis, −Y = front edge at the user, +Y towards the leg),
//              Z = up, Z = 0 is the underside of the desktop.
//              The hex socket axis lies at X = 0, Z = -sock_z.
//              The front face of the leg head (crank entry) is in plane Y = 0, the rear face in plane Y = gb_d (Rev I: the motor sits there).
//
// All values marked  // PLACEHOLDER  are an ESTIMATE -> MEASURE them on the desk / part
//
// =============================================================================

PART = "assembly"; // "assembly" | "exploded" | "drive_side" | "motor_bracket" | "full" | "box" | "leg" | "leg_explain"
test_layers_h = 0.4;   // PART motor_bracket_layers: height of the test print (2 layers of 0.2)
brk_rot       = 0;     // PART motor_bracket: rotation on the bed, printed at 45° (2026-10-28, printed straight the front edge peeled off)
test_rot      = 0;     // PART motor_bracket_layers: rotation on the bed (45 = test whether only the front edge peels off)
                   // | "panel_print" | "panel_view" | "panel_inside" | "under_layout"
                   // | "rocker_coupon" | "clip_bottom" | "foot_post"
                   // | "box_plate" | "box_plate_a" | "box_plate_b" | "box_template" | "coupling_guard" | "front_cap" | "guard_view"
                   // | "print" | "base" (OBSOLETE old adapter)
pp_part = "front"; // PART panel_print: "front" | "back" | "inlay" | "all"
night = false;       // PART panel_view: night render (dark desktop, glowing button symbols)
show_floor = true;   // floor under the leg (the bottom-view render turns it off)
explode = (PART == "exploded") ? 1 : 0;
$fn = 48;

// ---------------------------------------------------------------- DESK (IKEA)
sock_z        = 15;    // MEASURED 2026-10-14: socket axis 15 mm below the desktop (crank rod Ø10: top edge 10, bottom 20) - previously PLACEHOLDER 48
sock_depth    = 16;    // OBSOLETE (Rev I): old assumption of the hex 16 mm from the face - only for the frozen adapter, hexz below applies
sock_hex      = 6.0;   // IKEA crank = 6 mm hex [V]
gb_w          = 52;    // PLACEHOLDER leg head - width X (from photo IMG_3043 ~52 mm, socket axis roughly centered, previously 70) - measure
gb_d          = 70;    // MEASURED 2026-10-14: socket tunnel through the leg head front to back 70 mm = depth Y (previously PLACEHOLDER 60)
gb_h          = 62;    // PLACEHOLDER height below the desktop
leg_w         = 50;    // MEASURED 2026-11-16 (M-11): outer leg tube 70 × 50, shorter side sideways (X), previously estimate 60
leg_d         = 70;    // MEASURED 2026-11-16 (M-11): longer side front to back (Y), as deep as the leg head, previously estimate 50
                       //   corners of both tubes R 2 (MEASURED 2026-11-16), in the lowest position the outer tube goes all the way down to the foot
                       //   -> a collar HIGHER up on the inner tube is NOT possible. Since 2026-11-28 a low collar right at the foot (tube_collar),
                       //   on which the wide tube comes to rest (new bottom end stop col_h above the foot)
tube_r        = 2;     // MEASURED 2026-11-16: corners of both tubes R 2 (the clip has the same radius inside)
rear_y        = gb_d;  // rear face of the leg (Rev I: the motor sits there)
rail_in       = 2;     // MEASURED 2026-10-27: leg 70, rail 66 -> the leg face protrudes 2 mm past the rail wall (front and back)
rail_ry       = rear_y - rail_in;   // rear wall of the rail = bracket seating face (68), the M8 bolts and the M8 test are measured from it
hexz          = [20, 50];  // MEASURED 2026-10-14: the 6 mm hex engages only 20–50 mm from either face (symmetric, pinion in the middle)
hexz_af       = sock_hex + 0.2;   // pinion hex (visualization)
tun_d         = 10.5;  // PLACEHOLDER tunnel / black bushing in the face (the grooved Ø10 crank rod passes through, from photo IMG_3043 ~Ø10.5) - measure
bush_d        = 14;    // PLACEHOLDER outer Ø of the black bushing in the face (from photo, assumed the same at the back)
// Rev I: front and rear frame rails along X (towards the left leg, -X), the rail wall lies roughly in the plane of the leg face.
// 2026-10-27: the rear rail is actually a CLOSED profile (box section, shaft inside), flat rear wall. The model still draws it
// as a C-profile with inward flanges: for the bracket it is the same (nothing points back at the bracket), the asserts for outward flanges are just margin.
// (The earlier estimate "longitudinal frame rail" along Y on the +X side - rail_w / rail_x - is dropped.)
rail_h        = 48;    // MEASURED 2026-10-14: rail height from the desktop underside
rail_t        = 2;     // PLACEHOLDER rail wall ~2 mm
rail_fl       = 15;    // model only: the real rail is closed (2026-10-27), the value is used for the worst-case check
rail_r        = 1.5;   // PLACEHOLDER inner bend radius of the flanges
rail_fl_dir   = -1;    // flange direction: -1 = into the frame (matches the closed profile, verified 2026-10-27), +1 = out towards the bolt heads,
                       //   the motor bracket is checked for BOTH variants (asserts in the DRIVE Rev I block)
rail_x1       = -23;   // PLACEHOLDER rail end at the leg including the bead (from photo)
rail_bead     = [-28, -23, 3];   // PLACEHOLDER vertical bead at the rail end (from photo): X from, X to, protrudes up to 3 mm past the wall face
// Each rail has its own 2 M8 DIN 912 bolts (6 mm hex key), axes parallel to the socket, screwed BLIND into the leg head (they do not pass through the leg).
// The socket is NOT symmetric between the front and rear pair. The motor bracket uses only the 2 REAR bolts.
rail_scr_x0   = 40.9;  // MEASURED 2026-10-14 with calipers (rod Ø10 ↔ head Ø12.7: inner 29.78, outer 52.68 -> centers 41.2 diagonally, 40.9 horizontally at a height difference of 5.1), previously estimate 46.5
rail_scr_pitch = 70;   // MEASURED 2026-10-14 across the heads with the template: outer 82.67 / inner 57.23 -> pitch 69.95 ≈ 70 (previously estimate 68) -> rear bolts -46.5 / -116.5
rail_scr_x0_f = 38;    // MEASURED 2026-10-14: FRONT rail, nearer bolt 38 mm from the socket axis
rail_scr_pitch_f = 70; // front rail symmetric with the rear one (stated by the owner): 70
rs_x          = [-rail_scr_x0, -(rail_scr_x0 + rail_scr_pitch)];        // rear bolts (motor bracket): -46.5 / -116.5
rsf_x         = [-rail_scr_x0_f, -(rail_scr_x0_f + rail_scr_pitch_f)];  // front bolts: -38 / -108
rs_z          = -20.1;           // MEASURED 2026-10-14: bottom edge of the head ~26.5 mm below the desktop (rough) -> center of the Ø12.7 head ~20.1 (previously estimate from photo 18.5)
m8_hd         = 13;    // MEASURED 2026-10-14: original M8 DIN 912, cylindrical head ~Ø13 × 8.5, 6 mm hex key
m8_hh         = 8.5;
m8_L0         = 20;    // MEASURED 2026-10-14: original bolt M8 × 20 (under head 19.5, total 28, ~5 mm smooth unthreaded tip at the end)
// Note (MEASURED 2026-10-14): the drive shaft sits inside the leg just above the socket - it is fully inside and does not affect the outside parts (not modeled).
xshaft_z      = 30;    // PLACEHOLDER cross shaft (axis depth below the desktop)
top_t         = 22.5;  // SKARSTA desktop (particleboard), MEASURED 2026-10-13 (previously assumed 25)

// -------------------------------------------------------- OBSOLETE (Rev I 2026-10-14): MOTOR Chihai 36GP-555 + L-BRACKET + COUPLING D19 + ADAPTER
// This whole concept (motor on the FRONT socket, sliding adapter under the desktop) is obsolete: the socket axis is only 15 mm below the desktop.
// The values stay only for the frozen archive skarsta_mount.stl (PART "print" / "base"), the scenes do not use them.
// New drive: block "DRIVE Rev I" (gm_*, cpl_*, brk_*, gu_*).
m_d           = 36;    // diameter [V]
gb36_l        = 42.5;  // gearbox length i100 (NFP 36GP 51..139:1) [V, similar part]
can_l         = 57;    // PLACEHOLDER motor body 555
enc_l         = 14;    // PLACEHOLDER encoder cap
boss_d        = 12;    // PLACEHOLDER boss on the face
boss_l        = 4;     // PLACEHOLDER
shaft_d       = 8;     // shaft 8 mm, D [V]
shaft_l       = 20;    // [V]
shaft_flat    = 0.5;   // D-flat depth
face_pcd      = 28;    // PLACEHOLDER pitch circle of the face holes
face_holes    = 4;     // PLACEHOLDER number of M3 holes in the face

// ------------------------------------------------------ L-BRACKET Chihai 36GP
br_t          = 2.5;   // PLACEHOLDER sheet thickness
br_w          = 46;    // PLACEHOLDER width (X) of the face and foot
br_face_h     = 44;    // PLACEHOLDER face height from the foot seating surface
br_foot_l     = 32;    // PLACEHOLDER foot length (Y) including the face thickness
br_axis_h     = 24;    // PLACEHOLDER motor axis from the foot seating surface
br_hole_pitch = 30;    // PLACEHOLDER pitch of the 2 holes in the foot (in X)
br_hole_y     = 18;    // PLACEHOLDER distance of the foot holes from the face (Y)
br_hole_d     = 4.5;   // PLACEHOLDER (M4)

// ------------------------------------------------------ COUPLING + HEX
cp_d          = 19;    // D19L25 (first pick), D25L30 recommended
cp_l          = 25;
shaft_in_cp   = 11;    // motor shaft insertion into the coupling
hex_in_cp     = 11;    // hex insertion into the coupling
gap_socket    = 3;     // clearance coupling <-> IKEA gearbox face (axial float)

// ------------------------------------------------------ PRINTED ADAPTER
slide         = 45;    // rearward slide (> sock_depth + gap + margin)
wall          = 5;     // min. material
lip_h         = 6;     // side lips against foot rotation (reaction torque)
lip_w         = 6;
lip_clear     = 0.4;   // foot clearance between the lips
stop_t        = 6;     // end stop in working position
nut_af        = 7.0;   // M4 nut (width across flats)
nut_h         = 3.2;
nut_clear     = 0.3;
slot_w        = 4.5;   // slot for M4 screw
wood_d        = 4.5;   // holes for 4 mm wood screws into the desktop
wood_head_d   = 8.5;
wing_w        = 22;    // wings for wood screws
wood_slot     = 6;     // +-3 mm adjustment in X (slot)
ins_m3_d      = 4.0;   // Rev J: hole for M3 × 5.7 heat-set insert, outer Ø 4.6
ins_m3_l      = 5.7;   // insert length, the hole is ins_m3_xtra deeper for the displaced plastic
ins_m3_xtra   = 0.5;
ins_m2_d      = 3.2;   // PLACEHOLDER M2 insert ("motor engaged" switch - Rev E: REMOVED, the holes in the adapter remain
                       //   unused, the adapter geometry is frozen until the motor position is re-measured)
d2f_pitch     = 6.5;   // Omron D2F hole pitch [V]

// ============================================================ FULL BUILD (PART full / box / leg)
// Visualization only - none of this is printed from this file.
// ------------------------------------------------------ DESK + LEG
desk_h        = 750;   // height of the desktop top surface above the floor (parameter, moves the floor)
h_min         = 710;   // MEASURED 2026-11-16 (M-10): lowest desktop position = IKEA bottom mech. end stop 71.0 cm
h_max         = 1140;  // MEASURED 2026-11-16 (M-10): IKEA top end stop 116.5 cm − 2.5 cm = h_max in the firmware
desk_front_y  = -325;  // PLACEHOLDER front edge of the desktop (from the gearbox face)
desk_back_y   = 375;   // PLACEHOLDER rear edge (SKARSTA depth 70 cm)
desk_x0       = -760;  // only a section of the desktop to the left (the whole one is 120 cm, the rest is not drawn)
desk_x1       = 110;   // PLACEHOLDER right overhang of the desktop past the (right) leg axis
tube_t       = 2;     // PLACEHOLDER tube wall thickness
in_w          = 40;    // MEASURED 2026-11-16 (M-11): inner (fixed) tube 60 × 40, X (previously estimate 50)
in_d          = 60;    // MEASURED 2026-11-16 (M-11): inner tube Y (previously estimate 40)
in_l          = 580;   // PLACEHOLDER inner tube length above the foot
foot_w        = 75.3;  // MEASURED 2026-11-16: right leg foot width X (sideways), previously estimate 60
foot_l        = 650;   // PLACEHOLDER length Y
foot_h        = 27.5;  // MEASURED 2026-11-17: top surface of the foot above the floor (previously PLACEHOLDER 30)
foot_plate_t  = 4.3;   // MEASURED 2026-11-16: the top plate of the foot is 4.3 mm thick (white, rounded corners, narrower hollow tube below it)
foot_ovh      = 7.32;  // MEASURED 2026-11-16: the plate overhangs the narrower lower part by 7.32 mm on each side
tube_foot_gap = 0;     // MEASURED 2026-11-16: in the lowest position (h_min) the outer tube goes all the way down to the foot
outer_l       = h_min - top_t - foot_h - tube_foot_gap - gb_h;   // outer (moving) tube below the gearbox, derived
                       //   from h_min and tube_foot_gap (previously PLACEHOLDER 560: the tube end would be 3.5 cm above the foot)

// ------------------------------------------------------ BOTTOM LIMIT SWITCH Omron D2F-L
sw_l          = 12.8;  // D2F body length [V] (Omron D2F datasheet)
sw_h          = 6.5;   // height (lever direction) [V]
sw_t          = 5.8;   // thickness [V]
lev_t         = 0.5;   // PLACEHOLDER lever (sheet metal)
roll_d        = 4.8;   // PLACEHOLDER lever roller
roll_w        = 3;     // PLACEHOLDER
clip_h        = 22;    // PLACEHOLDER printed clip on the outer tube (band height)
clip_t        = 3;     // PLACEHOLDER clip thickness
sw_bot_x      = -10;   // bottom limit switch: body center in X on the REAR wall of the outer tube (2026-11-16, previously -15 on the front)
// 2026-11-16 POST ON THE FOOT: at h_min the outer tube reaches the foot and the inner tube is then hidden -> a cam collar
// on the inner tube is not possible. The limit switch sits on a clip at the bottom end of the outer tube at the BACK, the roller points back (+Y) at the post
// of a printed clamp that sits on the top plate of the foot behind the leg (hidden at the back). The limit switch must not hang below
// the tube end (it would hit the foot), the roller is sw_roll_up ABOVE the tube end.
sw_roll_up    = 6;     // position of the D2F BODY on the clip (holes in the side plate): the roller axis would be here if the lever pivot were at the top
// 2026-12-05 MEASURED on the desk: the D2F is flipped on the side plate, lever pivot at the bottom and roller at the TOP, the lever sticks out at an angle.
// Body and holes match the model, only the roller changes. The collar post is computed from these measurements, not from the lever model.
roll_top       = true;  // roller at the top (d2f() drawing only)
sw_roll_z      = 16;    // MEASURED: roller axis above the bottom end of the outer tube (clip flush with the tube end)
roll_free_face = 10;    // MEASURED: D2F body actuating face -> outer edge of the free roller (the lever model gave 5.8)
roll_free_band = 21;    // MEASURED: rear face of the clip band -> outer edge of the free roller (the D2F sits about +2 mm towards the
                        //   post in the slots, model 19), the D2F will not be moved again -> the post follows this number
sw_margin     = 30;    // the switch trips 3 cm above the IKEA mech. end stop when the clip is flush with the tube end (target 3–5 cm),
                       //   2026-12-05 previously 40: the roller is 10 mm higher, a taller post is not wanted (top ~57 instead of 67)
                       //   Not 5 cm: after cranking down to the end stop, the switch must release on the way up within bot_release_max_cm
                       //   (firmware, R2, 5 cm), otherwise FAULT "Bottom switch does not release". See the assert below.
clip_up_max   = 5;     // adjustment: clip moved up the tube by Δ -> the switch trips Δ lower (0–5 mm -> 3 to 2.5 cm above the end stop,
                       //   2026-12-05 previously 10, no more is possible: after overrun the motor must stop above the collar ring)
fw_bot_release_mm = 50;   // firmware/skarsta.yaml bot_release_max_cm 5.0 (R2)
roll_gap      = 1.5;   // clearance roller <-> top edge of the post lead-in ramp (roller free)
// Post = lead-in ramp (cam_ang) at the top + straight dwell down to the foot: the roller deflects gradually
// and then rides along the dwell, the D2F body never bottoms out (small lever overtravel), not even at the IKEA end stop.
cam_ang       = 15;    // ramp angle relative to the travel direction [°], 2026-12-05: longer sloped edge (previously 20, before that 30)
                       //   instead of 4.9, the trip height is more sensitive to sideways tube play: 0.1 mm -> 0.27 mm (previously 0.17)
sw_pt         = 1.5;   // MEASURED 2026-12-05 on the roller: free at 10 mm from the body, clicks at 8.5 mm (previously PLACEHOLDER 1.0)
sw_ot         = 0.55;  // Omron D2F-01L2 datasheet: min. overtravel 0.55 mm [V]
sw_press      = 0.25;  // Rev E: the cam presses the lever sw_press PAST the trip point (target 0.2–0.3 mm), 2026-12-05
                       //   0.25 (middle): the D2F is no longer moved, fine-tune only with tape on the dwell (too little) or sandpaper (too much)
overrun_mm    = 11;    // worst-case desk overrun after tripping: 0.7 cm/s × 1.5 s = 10.5 mm (to be verified by M-12), previously 8
bot_cam_t     = roll_gap + sw_pt + sw_press;   // 3.25: projection of the post lead-in ramp against the free roller (2026-12-05, previously 2.8)
// Rev E: bottom limit switch adjustment (D2F trip point spread ±2 mm): 2 M2 screws in SLOTS
// of the printed side plate in the lever direction, M2 nuts in a recessed channel (they cannot turn). Adjust for
// a dwell of 0.2–0.3 mm past the click on the real part.
sw_adj        = 2;     // ± adjustment in the lever direction [mm]
sw_hole_d     = 2.4;   // PLACEHOLDER slot for M2 screw (D2F mounting holes - verify the diameter on the part)
sw_hole_v     = sw_h / 2;  // PLACEHOLDER axis of the D2F mounting holes from the body actuating face (verify on the part)
sw_term_l     = 3.5;   // PLACEHOLDER D2F terminals behind the body (as in the d2f() model)
ch_t          = 4;     // limit switch side plate thickness (slots + nut channel)
m2_nut_af     = 4.0;   // M2 nut ISO 4032 (s × m)
m2_nut_h      = 1.6;
m3_d          = 3.4;   // M3 clearance hole
m3_nut_af     = 5.5;   // M3 nut ISO 4032 (s × m)
m3_nut_h      = 2.4;
m4_d          = 4.5;   // M4 clearance hole (M4 nut = nut_af × nut_h above)
// Rev E: split clip on the outer tube (a closed band cannot be fitted without disassembling the leg):
// 2 halves, ears with M3 + nut at the front and back, clamping gap clip_gap
clip_gap      = 1;     // clamping gap between the halves (the screws pull the band in X to the measured tube width)
tube_fit      = 0.4;   // 2026-11-16: clearance of the clip band and cam collar in Y (front to back), the screws do not clamp there and the tube
                       //   70 / 60 mm must slide in even with print and paint tolerance, a ±0.2 mm shift is taken up by the D2F ±2 mm slots
clip_ear_l    = 8;     // the ear extends past the band in ±Y
clip_ear_t    = 5;     // ear thickness (in X)
clip_nut_skin = 0.6;   // 2026-11-17: wall between the nut slot of the rear ear and its outer face (−X)
// 2026-11-16: clamp with post on the top plate of the foot (foot_post): on top of the plate behind the leg, hooks from the side under the overhanging
// plate edges, 2× M3×8 with nuts from below in the base press on the plate -> the hooks brace from below. No drilling (NFR-3).
// The clamp slides along the foot (Y) = lever press adjustment, the clip along the tube (Z) = trip height.
// 2026-11-17 v5 = v3 made compact (screws kept as they were, just less room around them): the UPPER part lies
// on the foot plate, carries the post and has narrow posts going down beside the plate at the sides. The LOWER part is a FLAT bar, slid in
// from the side under the foot into the gap above the floor. 2× M3×20 from above (head recessed in the post) into M3 nuts in pockets on the UNDERSIDE of the bar
// (the bar slides along the floor, the nuts do not fall out). Tightening pulls the upper part onto the plate and the bar onto the tube from below.
// Nothing goes under the plate overhang (welds). No drilling (NFR-3). Before: v1 hooks slid along the foot, v2 lower "U",
// v3 the same as v5 but 30 mm long with 10 mm posts, v4 narrow "C" with 1 screw (rejected).
fp_l          = 16;    // clamp length along the foot (Y): post 10 + margin, the screw posts run the full length (printed lying flat)
fp_base_t     = 5;     // thickness of the upper part above the plate
foot_tot_h    = 19.5;  // MEASURED 2026-11-17: foot from the top of the plate to the bottom of the tube (27.5 from the floor − gap 8)
foot_gap      = 8;     // MEASURED 2026-11-17: gap under the foot tube to the floor (pads only at the ends)
fp_bar_t      = 6;     // flat lower bar (8 is borderline, 6 is enough) -> 2 mm to the floor
fp_clr        = 0.5;   // clearance of the upper part posts to the plate edge (each side)
fp_tw         = 8;     // width of the screw posts (X), previously 10
fp_tw_gap     = 1.5;   // gap between the bottom of the post and the bar (margin for the foot height, the screws pull it closed)
fp_scr_l      = 20;    // M3×20 DIN 912 screw, head recessed in the post
fp_cb_d       = 6.0;   // counterbore for the M3 head (Ø 5.5), previously 6.5
post_w        = 14;    // post width in X (around sw_bot_x)
post_d        = 10;    // post depth in Y
// 2026-11-28 COLLAR AT THE FOOT OF THE NARROWER TUBE (tube_collar), replaces the foot_post v5 clamp: the clamp held on the foot by friction only and
// shifted after being kicked. A low ring wraps the base of the narrower (fixed) tube and rests on the foot: around a square tube it
// cannot turn, cannot slide down and cannot slip back. At the back a block with the post (lead-in ramp + dwell) runs from the left part to the same place
// as before (dwell face y_dwell). The wide tube comes to rest on the ring -> new bottom end stop col_h above the foot. The motor never
// gets there (trips 4 cm above the foot, overrun 1.1 cm), only the crank does: desk at the bottom about 72.2 instead of 71 cm (accepted).
// Two parts split by the plane col_sx (perpendicular to X), clamped by 2× M3×20 (left over from the v5 clamp) from the right (+X), heads recessed,
// nuts in pockets of the left part, open from the top. Everything outside the wide tube footprint is low (col_base_h), so the clip
// and the D2F do not land on anything at the new end stop. Lever press adjustment only with the D2F slots (±sw_adj), the clamp no longer slides.
col_h       = 12;    // ring height above the foot = new bottom end stop for the end of the wide tube
col_base_h  = 8;     // flanges, ears and block (outside the wide tube footprint), col_h − col_base_h remains under the clip and D2F at the end stop
col_inset   = 0.5;   // ring outer face this much inside the wide tube footprint (the clip band does not land on the ring)
                    //   MEASURED 2026-11-28: at the bottom end of the wide tube there is only a plastic sleeve (guide between the tubes),
                    //   nothing sticks out -> the tubes are coaxial (the 5 mm offset of the rear walls holds) and both the sleeve
                    //   and the steel land on the ring regardless of wall thickness. The narrower tube is exactly centered in the wide one (2026-11-28).
col_fit_y   = 0.4;   // clearance around the narrower tube in Y (the screws clamp in X)
col_gap     = 1;     // clamping gap between the parts (plane col_sx)
col_sx      = 14;    // split plane: the left part carries the block with the post, the right one is a small "C"
col_fl      = 8;     // flange in front of and behind the ring (Y), holds the screws
col_weld    = 3;     // 45° chamfer on the inner bottom edge of the ring: there is a light weld at the base of the narrower tube (2026-11-28,
                    //   size not measured, 3 mm covers a typical fillet weld, the ring still rests on the foot with its outer edge and flanges)
col_scr_l   = 20;    // M3×20 DIN 912 (2 pcs from the dropped v5 clamp)
col_cb_d    = 6.0;   // M3 head counterbore (Ø 5.5)
col_lh      = 0.28;  // layer height of the collar print and first layer: the ceilings of the nut pockets and head counterbores lie on layer
col_l1      = 0.2;   //   boundaries, with 2 sacrificial bridges above them (2026-11-29, bridging trick)
col_cb_h    = col_l1 + ceil((3.1 - col_l1) / col_lh) * col_lh;   // counterbore depth 3.28 (the 3 mm head disappears) = layer boundary
col_arm_x1  = 0;     // block behind the ring under the D2F up to the post: X from the left face to col_arm_x1
col_post_x1 = sw_bot_x + roll_w / 2 + 2;   // post from the left face of the part (printed on its side = layers along the post) to −6.5
                     //   (2026-12-05: narrower, previously to −3, the left face must stay on the bed)
col_gus     = 8;     // gusset behind the post: only at the base of the post, col_gus back along the block (2026-11-29: previously 20 over
col_gus_h   = 26;    //   the full height, needlessly large) and up the back of the post to col_gus_h above the foot

// ------------------------------------------------------ BOX 199×120×57 IP67 (MEASURED 2026-11-13)
// Local box coordinates (box standing lid UP): X 0..box_w left to right looking at wall P (marked P with a
// marker, the left wall L), Y 0 = outer face of wall P, Z 0 = outer floor.
// 2026-11-13: the box has no ears. It is screwed under the desk LID DOWN (floor against the desktop, 4 wood screws through the corner holes, since 2026-11-23
//   3.5 × 16 with the head at the bottom of a Ø 9 recess 38 deep, previously 3.5 × 55 through the whole post),
//   see box_pt() and place_box(): rotation by 180° around the desk X axis -> the right wall (cable glands to the motor) stays on the right, wall P faces
//   the REAR edge of the desk, the back wall of the box faces the user. The printed hangers (box_hanger) are dropped.
box_w         = 199;   // X MEASURED
box_d         = 120;   // Y MEASURED
box_h         = 57;    // Z with the lid screwed on MEASURED
box_lid_h     = 15;    // lid outside (57 − 42) MEASURED
bw_x          = 3.0;   // left and right wall (shorter sides) MEASURED at the rim
bw_y          = 2.7;   // wall P and back wall (longer sides) MEASURED at the rim
box_floor     = 3.65;  // floor: the inner depth of 40 gives 2.0 to 3.65 (unclear what it was measured from) -> the worse case is used
box_lid_top   = 3;     // lid ceiling (lid 15 outside, 12 inside)
box_tongue    = 1.65;  // guide tongue on the rim of the base, slides into the lid MEASURED
box_r         = 4;     // PLACEHOLDER outer corner radius
box_lip_band  = 5;     // band along the walls where the lid skirt can reach into the base: nothing there higher than the base rim − 2
col_x         = 9.5;   // full-height corner posts (lid thread + mounting hole): from the side wall MEASURED (193 − 174) / 2
col_y         = 18.8;  //   from wall P / back wall MEASURED (114.6 − 77) / 2 (the posts are rounded, the CAD draws them square)
// 16 low posts on the floor MEASURED: height 5.7, Ø 7.2, hole Ø 2.4 5.7 deep (down to the floor), centers 12 mm from wall P / back, 9 mm from L / right
bs_d          = 7.2;
bs_h          = 5.7;
bs_hole       = 2.4;
bs_row_x      = [19.8, 42.0, 99.5, 157.0, 179.2];   // row along wall P and along the back wall (from the center 57.5 and 22.2 MEASURED)
bs_col_y      = [39.8, 60.0, 80.2];                 // row along the left and right wall: pitch re-measured 2026-11-13 with a ruler 20 (across the edges 14 / 27), in CAD 20.2
bs_side_in    = 9;     // 2026-11-13 with a test frame: the row along the left (and right) wall has centers only 9 mm from the inner wall (rows along P and back 12)
bs_xy         = concat([for (x = bs_row_x, y = [bw_y + 12, box_d - bw_y - 12]) [x, y]],
                       [for (x = [bw_x + bs_side_in, box_w - bw_x - bs_side_in], y = bs_col_y) [x, y]]);
// The plate is screwed with M3 × 8 DIN 912 (the machine screw cuts its own thread in the Ø 2.4 hole) into 8 posts, the others only support it.
// The middle posts on the left and right are under the WAGO and the MD13S posts, hence different ones. 4 screws are under the main board or MD13S:
// the empty plate goes into the box first, the modules are screwed on afterwards.
bs_scr        = [[19.8, 14.7], [99.5, 14.7], [19.8, 105.3], [42.0, 105.3], [99.5, 105.3], [187.0, 39.8], [157.0, 105.3], [187.0, 60.0]];   // 2026-11-14: (179.2, 105.3) -> (187, 60), the shunt is at the back now
mh_d          = 4;     // 4 mounting holes in the corners (next to the lid threads): Ø 4 only through the floor below the recess
mh_pocket_d   = 9;     // MEASURED 2026-11-23: Ø 9 recess from the base rim, flat bottom
mh_pocket_h   = 38;    // MEASURED 2026-11-23: recess depth from the rim, about 42 − 38 = 4 mm of plastic remains below it
mh_in         = 6;     // PLACEHOLDER hole center from the outer edges (not measured, image only, printed without them)
mh_scr_l      = 16;    // 2026-11-23: 3.5 × 16 countersunk Torx wood screw, head at the bottom of the recess, about 12 mm into the desktop (previously 3.5 × 55 through the whole post)
box_x0        = -380;  // PLACEHOLDER left wall of the box (right wall X = -181, 18 cm left of the leg axis)
box_y0        = 200;   // PLACEHOLDER box face towards the user (back wall of the box, box Y 200..320, behind it 55 mm to the rear desktop edge for J8,
                       //   2026-11-13: 180 -> 200 so the bottom limit switch cable runs 22 mm behind the end of the motor)
so_h          = 5;     // PLACEHOLDER M3 standoffs
pcb_t         = 1.6;
btn_d         = 12;    // buttons 12 mm [V]
// Cable glands: lock nuts MEASURED 2026-11-13 across corners (PG7 19.3, MGS-12 19.0, PG-11 26.5). Nut envelope = circumscribed circle.
pg7_af        = 19.3 * cos(30);   // MEASURED across corners 19.3 (across flats 16.7)
pg9_af        = 20;    // PG9 is not used
pg7_h         = pg7_af / cos(30) / 2;   // 9.65
pg9_h         = pg9_af / cos(30) / 2;
// 2026-11-13: PG-11 (across corners 26.5) does not fit above the mounting plate below the base rim -> J8A and J8B each get their own cable gland
//   (spare PG7 + spare MGS-12, nothing to buy). PG-11 stays in the model only as a module.
pg11_af       = 26.5 * cos(30);   // MEASURED across corners 26.5 (not used)
pg11_h        = pg11_af / cos(30) / 2;
// MGS-12 / AG-12 (M12 × 1.25, cable 3–6.5 mm): motor, J9, PSU DC cable, J8A
m12_af        = 19.0 * cos(30);   // MEASURED across corners 19.0
m12_h         = m12_af / cos(30) / 2;   // 9.5
m12_hole      = 12.5;  // wall hole (KSS catalog 12 +0.2, drilled like PG7)
m12_body_af   = 15;    // PLACEHOLDER AG-12 body hex
// right wall (towards the motor): encoder PG7, motor M12, bottom limit switch PG7. There is only 77 mm between the corner posts (Y 21.5..98.5).
// Order in local Y as before (encoder at J2, motor at the MD13S terminals). Under the desk (lid down) the front-to-back order is reversed.
gl_type       = ["PG7", "M12", "PG7"];
function gl_r(i) = gl_type[i] == "PG11" ? pg11_h : gl_type[i] == "PG9" ? pg9_h : gl_type[i] == "M12" ? m12_h : pg7_h;   // envelope radius of the inner nut
gl_y          = [36, 84, 60];   // 2026-11-14: [encoder, motor, bottom limit switch], the motor is at the rear end of the MD13S (terminals MA / MB), order from wall P: encoder, limit switch, motor: nut gaps 4.85 mm, to the corner posts 4.9 mm
gl_d          = [12.5, m12_hole, 12.5];
gl_zl         = 30;    // 2026-11-14: 26 -> 30 (the limit switch cable pointed into the MD13S capacitor, top 30.25), nut 20.35..39.65. Before: cable gland axis from the outer floor: nut 16.35..35.65 (above the plate ≥ 1.5, below the rim 42 − 2)
// wall P (faces the rear edge under the desk): J8B (Ø 4.8 cable) in PG7 and J8A (Ø 4 cable) in MGS-12, right in front of the main board J8 connectors
g8_type       = ["PG7", "M12"];
g8_x          = [88, 109];   // J8B 2.6 mm from the main board post, nuts 1.85 mm apart
g8_d          = [12.5, m12_hole];
g8_z          = 30;    // 2026-11-14: 26 -> 30 (the J8 cable glands do not point straight at the J8 plugs, plug top 31.25)
function g8_r(i) = g8_type[i] == "M12" ? m12_h : pg7_h;
// left wall: MGS-12 for the cut PSU DC cable, fuse holder, MGS-12 for J9 (cable to the switch in the controller)
jack_y        = 36;
jack_z        = 26;
panel_z       = jack_z;   // backward compatibility
// Rev J: fuse holder (5 × 20, no seal, the box is no longer waterproof). MEASURED 2026-11-13: thread Ø 11.5 round (no flat),
//   nut across corners 16.2 (wrench 14), from the nut to the end of the solder tabs 22 mm.
fuse_y        = 62;
fuse_z        = 30.5;  // above the GND WAGO (pocket hook up to 19.85, + 2 mm, + body envelope 8), nut up to 38.6 < 40
fu_hole_d     = 12;    // wall hole (thread 11.5 + 0.5), round
fu_thread_d   = 11.5;
fu_nut_af     = 14;
fu_nut_t      = 3;     // PLACEHOLDER
fu_flange_d   = 15;    // PLACEHOLDER flange outside
fu_flange_t   = 3;     // PLACEHOLDER
fu_in         = 22;    // MEASURED: from the nut (inner wall face) to the end of the tabs
fu_env_r      = 8;     // PLACEHOLDER envelope of the body and tabs (body about Ø 11)
fu_cap_out    = 15;    // PLACEHOLDER the screw cap protrudes past the flange
gl9_y         = 84;    // J9: at the back wall of the box = closer to the user under the desk (the cable goes forward to the controller)
gl9_z         = 26;
// WAGO 221-415 (datasheet 2024-05-08): 30 × 18.8 × 8.4 mm. 5 inputs on one long side.
wg_l          = 30;
wg_d          = 18.8;
wg_h          = 8.4;
wg_x0         = 10;    // (2026-11-14: moving to 8 is not possible, cable gland nuts in the left wall) the wires from the channel run OVER the end wall of the +VIN WAGO. 2026-11-13: X 10..40 (previously 20..50), the LM2596 stands to their right (components from X 44)
wg_y          = [28, 59];   // 2026-11-14 channel 12.2 mm (11 mm of stripped wire goes straight into the WAGO), it cannot move further back (tool access to the lower rear LM2596 screw)   // 2026-11-14: FRONT WAGO (Y 28..46.8) = GND, inputs facing OUT towards wall P. REAR (Y 55..73.8) = +VIN, inputs into the channel (8.2 mm). Before: +VIN (inputs towards +Y, into the channel) and GND (inputs towards -Y, into the channel): channel Y 44.8..55 = 10.2 mm for wires
// Mounting plate (2026-11-13): lies on the FLOOR of the box, is 6.5 mm thick and has 16 pockets underneath for the floor posts (Ø 8.2 × 6.0, ceiling 0.5 mm),
//   so the top surface is continuous. 8 screws M3 × 8 through rings Ø 10 × 1.75 mm (screw tip 0.25 mm above the bottom of the post hole).
bp_t          = 6.5;
bp_m          = 2.0;   // clearance to the walls: 2026-11-13 the test frame with 0.5 was too wide (the walls probably taper towards the floor) -> 2.0
bp_top        = box_floor + bp_t;   // top surface of the plate (Z in the box) = 10.15
bp_so         = 7.5;   // main board posts: insert hole 7.0 fully in the post, 2.75 mm remain above the heads of the 2 plate screws under the main board
                       //   (trim the soldered leads under the main board short, insulating tape on the screw heads)
md_so         = 8;     // MD13S posts: the insert hole (7.0) ends 1 mm above the plate, the front 2 posts stand above the floor post pockets (ceiling 0.5),
                       //   so the hot insert does not touch the pocket ceiling
ina_so        = 6.5;   // INA226 posts (2026-11-14 from 4.5: a plate screw is under the INA226, head 15.15 < INA bottom 16.65)
bp_pk_d       = bs_d + 1.0;   // pocket for a floor post
bp_pk_h       = bs_h + 0.3;   // 6.0 = layer boundary at 0.2 (sacrificial bridges over the pockets with a screw), ceiling 0.5
bp_ring_d     = 10;
bp_ring_z     = box_floor + 8.5;    // top surface of the ring = under the screw head (M3 × 8 ends 0.5 mm above the bottom of the post hole, 2026-11-13 from 0.25, the hole depth is measured only with calipers)
bp_chamf      = 0.5;   // chamfer on the bottom edge of the plate, 2026-11-13 from 1.5: at the pockets next to the corner cutouts only a 0.2 mm wall was left in the 1st layer (the frame without chamfer fit into the box)
bp_split_x    = 143.4; // 2026-11-14: 112 -> 143.4: all 4 main board posts are on part A (no aligning the halves across the main board), part A 138.4 mm. Before: on the MINI (180 × 180) the plate is printed in 2 parts: X 3.5..112 and 112..195.5
// Rev F: SKARSTA-MAIN main board 70 × 100 mm (M3 3.5 mm from the corners) on posts of the mounting plate. Coordinates in the box: X left to right,
// Y 0 = wall P, Z 0 = floor. On the board (top = back wall of the box in KiCad coordinates): left J11 + ESP32 USB, right the connectors
// to MD13S / INA226 / limit switches / encoder + ESP32 antenna, bottom (= wall P) J8. Component positions follow the PCB layout.
mp_x0         = 68;    // 2026-11-13: 72 -> 68 (more room between the antenna and MD13S)
mp_y0         = 14;    // 2026-11-14: 8 -> 14: the J8 cables have 11 mm instead of 5 from the connector to the cable gland in wall P (less sharp bend), 3.3 mm remain at the back
mp_w          = 70;
mp_d          = 100;
mp_hole_in    = 3.5;
mp_so         = bp_t + bp_so;   // board underside above the floor = mounting plate + posts on it
esp_len       = 54.4;  // ESP32-DevKitC V4: board 54.4 × 27.94 (pins 1 and 19 1.29 mm from the edge) - the antenna overhangs the board by 6.1 mm
esp_wid       = 27.94;
esp_sock_h    = 8.5;   // 1×19 female header
// MD13S module, INA226, LM2596, shunt
md_x0         = 149.5; // 2026-11-13: X 149.5..183 (the right front corner post starts at X 186.5, 2.0 mm to the MD13S post), Y 7.8..68.6
md_y0         = 12.7;  // 2026-11-14: 7.8 -> 12.7: 10 mm in front of the white connector (PWM / DIR) (MEASURED: plug + wire bend = 7 mm). Before: 2026-11-13: 0.2 towards wall P so the rear MD13S post had 2 mm to the shunt leads
md_jst_x      = [15.5, 27];   // MD13S white connector: X from the left edge (terminals to the back, from photo 2026-11-14, VERIFY)
md_w          = 33.5;  // MD13S 2026-11-13 measured 33.5 × 60.8 (the Cytron manual states 33.02 × 60.96)
md_l          = 60.8;
md_hole_d     = 3.0;   // 2026-11-13 measured: holes Ø 3.0
md_hole_px    = 1.1 * 25.4;   // 2026-11-13: pitch 1.1 × 2.2" (holes 0.1" from the edges of the 1.3 × 2.4" board). Measured: short 30.8 − 3.0 = 27.8 (fits the pegs),
md_hole_py    = 2.2 * 25.4;   //   long (58.5 outer + 53.1 inner edges) / 2 = 55.8, 58.5 − 3.0 = 55.5 did not fit the pegs (0.2 to 0.4 too short)
md_hole_ix    = (md_w - md_hole_px) / 2;   // holes symmetric from the edges of the measured board: 2.78 and 2.46
md_hole_iy    = (md_l - md_hole_py) / 2;
ina_x0        = 151;   // 2026-11-14: INA226 rotated by 180° (IN+ / IN− holes on the right towards the shunt, pin header on the left at strip P), X 151..170. Before: INA226 MEASURED 21 × 19: long edge with IN+/IN− holes (Ø 3) on the left towards the shunt, 8-pin header on the right
ina_y0        = 90;    // Y 90..111: in front of it a 13.5 mm wire zone for the MD13S terminal block, behind it a 6.3 mm channel for W1
ina_w         = 19;    // X
ina_l         = 21;    // Y
ina_holes     = [[ina_w - 2.9, 3.0], [ina_w - 2.9, 18.0]];   // MEASURED: outer holes IN+ and IN− (pitch 15), M2 × 10 screws into the posts
shu_x         = md_x0 + 27;   // 2026-11-14: 2.5 mm right of the MD13S "+" terminal axis (X +24.5, the shunt lead is bent over 17 mm of length, the INA226 on the left needs 2 mm from the seats). Previously 155: shunt: axis in X (between the antenna and INA226, ≤ 5 cm from the INA226)
shu_y0        = 91;    // 2026-11-14 body Y 91..105.5, previously 77.5: body Y 77.5..92 (axis along Y), leads 5 mm on both sides
shu_l         = 14.5;  // Ohmite 13FR010E (0.01 Ω 3 W axial): body Ø5.2 × 14.5 mm (manufacturer data)
shu_d         = 5.2;
shu_z         = bp_top + 5.5;   // axis above the floor (lies in 2 seats on the mounting plate)
shu_lead      = 5;
// LM2596 with voltmeter MEASURED 2026-11-13: 66 × 35.6, tallest part 14 mm from the board underside, holes 60.0 × 29.3 (3.0 from the shorter edges,
//   3.15 from the longer ones), M3 fits through. Stands on its edge ALONG Y left of the main board, components towards the WAGO (−X), stand on the +X side.
//   The top 44.25 is above the base rim (42), but 5.3 mm from wall P, so outside the lid skirt (box_lip_band).
lm_y0         = 17.5;  // 2026-11-14: 11.5 -> 17.5 (with the main board): 14.8 mm instead of 8.8 in front of the IN terminals. Before: Y 11.5..77.5: 8.8 mm at wall P for the wires into the IN terminal (ferrule + bend), free at the back for the USB plug from Y 78.5
lm_l          = 66;
lm_wd         = 35.6;
lm_sx1        = 65;    // +X face of the stand (2.25 mm from the main board post)
lm_ris_t      = 4;     // stand
lm_post_l     = 3;     // posts between the stand and the module board (soldered leads)
lm_pcb_x1     = lm_sx1 - lm_ris_t - lm_post_l;   // rear face of the LM2596 board (58)
lm_pcb_x0     = lm_pcb_x1 - pcb_t;               // front face with components (56.4)
lm_comp       = 12.4;  // components in front of the board (14 − 1.6)
lm_z0         = bp_top + 2.5;   // 2026-11-14: the bottom edge of the LM2596 is 2.5 mm ABOVE the plate (groove dropped: the trimmer and terminals at the edge rested on the plate)
lm_hole_y     = 3.0;
lm_hole_z     = 3.15;
// keep-out volumes (nothing may be there except the ESP32 itself): USB plug + cable (relative to the main board), for the antenna see the checks
ko_usb        = [mp_x0 - 22, mp_y0 + 70.5, 0, mp_x0 + 21, mp_y0 + 86, 99];   // DevKit USB Y 81.6..90 (center 85.8), plug ± 7.5
box_min_gap   = 2;     // required gap between modules / plate / cable glands

// ------------------------------------------------------ POWER STRIP + PSU under the desktop (moves with the desk)
ps_l          = 300;   // PLACEHOLDER 5× power strip 300 × 50 × 40
ps_w          = 50;
ps_h          = 40;
ps_x0         = -690;  // PLACEHOLDER position on the desktop underside (at the rear edge, behind the PSU and box)
ps_y0         = desk_back_y - 10 - ps_w;   // PLACEHOLDER 1 cm from the rear edge
ps_sock_x     = [60, 110, 160, 210, 260];  // PLACEHOLDER socket centers (from the cord end)
// Rev E: main PSU = 20 V laptop adapter (20 V / 3.25 A) - plug directly on the body, plugged STRAIGHT into the power strip
// under the desktop and secured with a hook-and-loop strap, DC cable cut off, runs through M12 (AG-12) into the box.
// Printed cradle (Rev D) dropped.
psu_l         = 105;   // PLACEHOLDER body size ~105 × 46 × 30 (visualization only, measure)
psu_w         = 46;    // PLACEHOLDER
psu_h         = 30;    // PLACEHOLDER
plug_sock     = 3;     // PLACEHOLDER power strip socket with the PSU (closest to the box, DC cable goes to the right)
psu_plug_u    = psu_l / 2;   // PLACEHOLDER plug position on the body (from the DC cable end) - not verified
strap_w       = 20;    // PLACEHOLDER hook-and-loop strap around the PSU (2 adhesive loops on the desktop)

// ------------------------------------------------------ CABLES
d_mot         = 3.0;   // 0.75 mm² SiF, one conductor (twisted pair)
d_enc         = 5.0;   // encoder: shielded Ø 4 cable (model 5.0 = margin, previously LiYCY 4×0.25)
d_sw          = 4.0;   // bottom limit switch: shielded Ø 4 cable (previously LiYCY 2×0.25)
d_dc          = 4.5;   // PLACEHOLDER PSU cable
z_run         = -8;    // axis of the cables routed along the desktop underside (in clips)
cable_fn      = 10;    // cable coarseness (fast render)
d_link        = 7.0;   // signal cable box -> controller, 2026-10-15: 2 cables side by side Ø4.8 + Ø4 (8.8 × 4.8), envelope Ø7 for routing and collisions (the 4.8 height is smaller)
d_pwr1        = 2.6;   // (unused since Rev G, previously one 0.75 mm² conductor, twisted pair)
d_pwr         = 6.6;   // controller power cable (J9) H05VV-F 2×0.75 Ø 5.8, white (model 6.6 = margin, black in the render, previously H03VV-F)
// parallel runs along the desktop underside (X axis), left to right, gap encoder <-> motor >= 20 mm
ln_sig        = -126;  // controller: J8 signal (2 cables Ø4.8 + Ø4) - from PG11 in the right wall
ln_pwr        = -141;  // (2026-10-14: -138 -> -141, the M8 pitch of 70 widened the bracket) controller: power 2×0.75 (through the 2-pole switch, J9) - Rev F: from the cable gland (Rev H: M12) in the LEFT wall of the box,
                       //   hence the leftmost run (the cable goes around the front wall of the box from the left and does not cross the signal)
ln_enc        = -108;  // encoder (shielded)
ln_mot        = -84;   // motor M+/M− (twisted pair) - separate from the signals
ln_bot        = -60;   // bottom limit switch

// ------------------------------------------------------ CONTROLLER (printed, PETG) under the front edge
// Locally: X 0..pn_w left to right, top surface Z = 0 (desktop underside), top edge of the face Y = 0,
// face tilted by pn_tilt (the bottom edge sticks out forward, -Y), back wall Y = pn_d.
// Rev K (2026-11-18): case with the LID AT THE BOTTOM (top plate + face + sides + back in one piece, open bottom), lid
//   with a guide lip on 4 small screws, switch on the LEFT side, display in a printed display holder slid into grooves from below. No ears
//   and no flange: 3 wood screws from inside through the top plate into the desk. Width 189 -> 169 (the 20 mm on the left was only for the switch in the bottom
//   face). The case prints top plate down on the bed, rotated by 45° (MINI), the lid and display holder print flat.
// 2026-11-18: thin walls sized to a whole number of lines, so PrusaSlicer (Arachne) does not insert overly fat middle lines or
// strips of infill. MINI 0.4 profile: line 0.45 mm, layer 0.2 -> line spacing 0.45 - 0.2 * (1 - π/4) = 0.407.
// Verified by slicing calibration walls 1.2–3.4 mm: n lines = 0.45 + (n - 1) * 0.407 (4 = 1.67, 5 = 2.08, 6 = 2.49, 7 = 2.89, 8 = 3.30).
// 7 or more lines only with perimeters >= 4 (Arachne gives at most 2 × perimeters lines, the rest is filled with infill).
ex_w  = 0.45;
ex_lh = 0.2;
ex_sp = ex_w - ex_lh * (1 - PI / 4);
function ex_n(n) = ex_w + (n - 1) * ex_sp;      // wall thickness from n lines
pn_w          = 169;   // width (up to Rev J 189: + 20 mm on the left for the switch in the bottom face, Rev K switch on the side)
pn_h          = 44;    // height below the desktop (Rev C.2: +6 -> the button body 40 mm behind the face drops with the 15° axis and must clear the bottom)
pn_d          = 66;    // depth at the top (face -> back), Rev C.2: +8 -> buttons 40 mm + wire bend from the faston tabs,
                        //   Rev F: 56 -> 66 (+10) for the SKARSTA-PANEL connector board on the inside of the lid
pn_tilt       = 15;    // face tilt towards the user [°]
pn_r          = 3.5;   // radius on all edges (except the top one at the desktop)
// 5-line wall: the sides and back are vertical when printing (thickness = pn_wall), the face is tilted by 15°, in a horizontal section
// it is pn_wall / cos 15°. The value is split between them: sides 2.04 and face 2.11 against the ideal 2.08 (until 2026-11-18 2.2 =
// 5 lines with a 0.57 mm middle one and the face 2.28 on the edge of 5/6 lines)
pn_wall       = 2 * ex_n(5) / (1 + 1 / cos(pn_tilt));
pn_top_t      = 3;     // top plate = flange
pn_lid_t      = 2.6;   // Rev K: bottom lid = bottom slice of the outline (the rounded edges stay on the lid), 2026-11-18: 2.5 -> 2.6 (13 layers)
pn_lip_h      = 4;     // Rev K: guide lip of the lid, fits inside the case and centers the lid
pn_lip_t      = ex_n(4);   // lip thickness (4 lines, 1.67, previously 1.6)
pn_lip_clr    = 0.3;   // lip clearance to the case walls
pn_lip_ch     = 0.6;   // 2026-11-18: chamfer on the top outer edge of the lip (lead-in when closing, the display holder support stays at the bottom of the lip)
pn_pil_d      = ins_m3_d + 2 * ex_n(5);   // Rev K: corner posts for the M3 × 8 countersunk ISO 10642 lid screws, 2026-11-18: 6.5 -> 8 for the M3 × 5.7 heat-set insert (2 mm wall) -> 8.16 (5-line wall around the insert)
// 2026-11-18: the right front one 0.6 mm closer to the wall (otherwise Ø 8 reaches into the body envelope of button 3)
pn_pil_xy     = [[pn_wall + 2.9, 18], [pn_w - pn_wall - 2.3, 18],
                 [pn_wall + 2.9, pn_d - pn_wall - 2.9], [pn_w - pn_wall - 2.9, pn_d - pn_wall - 2.9]];
pn_mnt_xy     = [[89.5, 12], [14, 58], [pn_w - 14, 58]];   // Rev K: 3 countersunk wood screws 3.5 × 16 from INSIDE through the top plate into the desk
                                                         //   (at the front between the button groups, at the back near the corners, hex key from below)
bed_xy        = 220;   // Prusa MINI+ has 180 × 180 × 180: parts over 180 are printed diagonally (pp_rot = 45)
pp_rot        = 0;     // rotation of the controller parts in PART "panel_print" on the bed [°] (45 for MINI)
pn_screw_d    = 3.8;   // PLACEHOLDER wood screw 3.5 × 12-16 mm (SKARSTA desktop 22.5 mm, measured 2026-10-13: max 17.5 mm in the wood)
pn_csk_d      = 7.6;   // wood screw head 90°
pn_clr        = 0.2;   // clearance (display holder grooves)
pn_x0         = -81 - pn_w;  // PLACEHOLDER left end of the controller (right end -81 as in Rev C, right of center, within reach from the chair)
pn_y0         = desk_front_y + 1;  // top edge of the face 1 mm behind the front edge of the desktop
// face (u = from the left end, v = from the top edge down along the sloped face)
pn_L          = pn_h / cos(pn_tilt);          // length of the sloped face (45.6)
pn_v          = 19.8;  // axis of the buttons and display: margin above the bezel = margin below the hint (10.5 mm)
pn_lab_d      = 0.6;   // engraving depth (inlay)
pn_font       = "Helvetica:style=Bold";   // "Liberation Sans:style=Bold" is not available on this Mac
// face content centered: margin of the OLED window chamfer on the left = margin of the button 3 bezel on the right (~9.75 mm)
pn_oled_u     = 21.25; // OLED center (Rev K: 42.25 − 21, 1 mm further left so the display holder groove fits next to the ▲ nut)
pn_btn_u      = [52, 75, 104, 127, 150];   // Rev K: −20 (previously 72, 95, 124, 147, 170)       // UP, DOWN | P1 P2 P3 (pitch 23: nut pockets across flats 21.8 -> 1.2 mm wall between them)
pn_div_u      = [89.5];   // Rev K: −20                       // engraved divider line between the groups
pn_hint_v     = 33.25; // axis of the hint "▲+▼ 3 s = reset" below the arrows
pn_hint_s     = 3.5;   // hint text height
// Rev C.2 - metal "anti-vandal" 16 mm button with a laser-etched symbol and LED ring
bt_hole       = 16.4;  // mounting hole (M16×1 thread). The 16.2 test coupon printed flat fits. 2026-11-18: in the controller the hole prints
                       // horizontally (the ceiling sags), hence 16.4, the 19 nut and the button bezel both cover it
bt_bezel_d    = 18;    // bezel diameter on the face (vendor drawing)
bt_bezel_h    = 1.5;   // the bezel protrudes from the face (vendor drawing)
bt_body       = 25;    // body behind the panel without faston tabs, from the inner wall face: total length 35 from the face to the tips
                       //   of the tabs - 7 tabs - 3 wall (bt_wall) = 25 (vendor drawing)
bt_tab        = 7;     // faston tabs (7 mm length from the drawing), NC / NO / C in a row at 4.5 mm, lamp contacts left and right
bt_plug_l     = 9;     // PLACEHOLDER plug-in connector (blue, 150 mm wires) extends 9 mm past the tab tips - verify on the real part
bt_plug_d     = 19;    // PLACEHOLDER round connector housing Ø ~19 - verify on the real part
bt_nut_af     = 19.0;  // MEASURED 2026-11-17: button nut across flats 18.85 (about 19), the vendor drawing claimed 21.5
bt_nut_ac     = bt_nut_af / cos(30);   // across corners = 24.83 (derived)
bt_nut_h      = 2.66;  // MEASURED 2026-11-17: button nut thickness
bt_env_d      = 20;    // envelope of the body + connectors for the collision check (cylinder diameter on the button axis, housing Ø ~19 + 1)
bt_depth_max  = 42;    // behind the inner wall face: MEASURED 2026-11-17 from the nut to the tabs 28 mm + nut ~3 + bent soldered wires ~10
                       //   + 9 connector = 41 + wire bend -> 42 (the model draws bt_body + bt_tab = 32, plus the connector)
// nut pocket on the inside of the face: hexagon across flats bt_nut_af + clearance, the flats face the horizontal
// neighbors (vertices in the v direction), the nut goes in from inside, the button is screwed in from the front by hand (no wrench)
bt_pocket     = false; // 2026-11-17: hex nut pockets turned OFF. They were there for the 21.5 nut (across corners 24.8 > pitch 23),
                       //   the real 19 nut is 21.9 across corners < 23 -> neighboring nuts turn freely, a flat surface is enough
bt_pk_clr     = 0.3;   // pocket clearance around the nut (across flats)
bt_pk_af      = bt_nut_af + bt_pk_clr;          // pocket across flats (19.3)
bt_pk_depth   = bt_nut_h + 0.2;                 // PLACEHOLDER pocket depth = nut thickness + 0.2
bt_pk_wall    = 1.2;   // minimum wall of the collar around the pocket
bt_pk_out_af  = bt_pk_af + 2 * bt_pk_wall;      // collar across flats (21.7)
bt_pk_out_ac  = bt_pk_out_af / cos(30);         // collar across corners (27.94)
// local wall thickening behind the buttons (the thread takes up to 10 mm). 2026-11-18: the face behind the buttons has 7 lines in a horizontal section
// (2.89 -> 2.80 perpendicular, previously 3.0 = 6 lines + a strip of infill in the middle), so the case prints with perimeters = 4
bt_pad        = ex_n(7) * cos(pn_tilt) - pn_wall;
bt_wall       = pn_wall + bt_pad;
// OLED SSD1306 0.96" (27×27 module): window for the visible area, 4 spacers + pegs into the module holes
oled_pcb      = 28;    // MEASURED 2026-11-17: module board 27.8 × 28 (the larger one is used)
oled_win      = [23, 12];     // PLACEHOLDER window (visible area ~22 × 11)
oled_win_dv   = -2.25; // MEASURED 2026-11-17: glass 15 mm tall across the full width, 4.25 from the edge ON THE PIN SIDE -> center 2.25 above the center
                       //   of the module. The module mounts PINS UP (SSD1306 without rotation in the firmware = image upright), window 23 × 12 centered on the glass
oled_hole_p   = [23.5, 23.5]; // MEASURED 2026-11-17: M2 hole pitch 23.5 (other direction assumed the same)
oled_peg_d    = 1.9;   // peg into the Ø2 hole (melt over with a soldering iron)
oled_glass_t  = 2;     // MEASURED 2026-11-17: display glass thickness = spacer height
oled_pmma     = false; // Rev G: optional 1 mm pocket for a PMMA cover window in front of the OLED (glue with double-sided tape), false = face unchanged
oled_pmma_t   = 1.0;   // PMMA thickness
oled_pmma_win = [27, 16];   // PLACEHOLDER plate size (window 23 × 12 + 2 mm border, pocket +0.2)
// 2-pole rocker switch (DPST) in the BOTTOM face on the left - hidden, within fingertip reach
// Rev F: Bulgin H8650VB (replaces TE 1571102-2 37 × 21 mm). Rev H: the Bulgin catalog for a 2–3 mm panel (wall pn_wall 2.2) gives
//   a 21.9 × 19.7/19.8 mm cutout, + FDM allowance (the hole shrinks) -> rk_cut = 22.1 × 19.9. Position rk_x / rk_y stays.
//   The switch tabs are 4.8 mm (code H): there is ~17 mm above them in the case (see echo "Rev H switch") -> 4.8 mm ANGLED receptacles (flag type).
//   Before printing the whole case, print PART="rocker_coupon" (rocker_coupon.stl) and test the snap-in.
// Rev J (2026-10-14): instead of the Bulgin a cheap 2-pole MIRS-201-4 (OFF-ON 2-pole 250 V / 6 A).
//   The spec gives a 19.5 × 22 mm cutout, plus a 0.2 mm FDM allowance. The wires are SOLDERED to the tabs (the 4.8 mm receptacles are gone).
//   The body and tabs behind the panel are not verified, so print rocker_coupon first and try snapping the switch into it.
rk_cut        = [22.2, 19.7]; // MIRS-201-4 - panel cutout (X × Y): spec 22 × 19.5 + FDM allowance
// Rev K (2026-11-18): the switch is on the LEFT SIDE of the case (cutout rk_cut: [Y, Z]), the body sticks inward along X (rk_body[2]).
rk_sy         = 42;    // cutout center in Y (behind the display, in front of the connector board)
rk_sz         = -22;   // cutout center in Z (at half height)
rk_body       = [21, 18.5, 35];  // height MEASURED 2026-11-17: with soldered wires about 35 mm from the outer face (previously estimate 24), X and Y PLACEHOLDER body behind the panel (Rev J: MIRS-201-4, size NOT VERIFIED, previously Bulgin) (X, Y, height up from the outer face
                                 //   incl. 4.8 mm faston tabs) - verify against the part / drawing
// rear lid: cable entries (U-notches at the top edge, axis = z_run -> the cable runs straight), JST, clips
pn_ent_u      = [ln_sig - pn_x0, ln_pwr - pn_x0];   // 144 (J8 signal), 132 (J9 power)
// Rev F: SKARSTA-PANEL connector board (62 × 26 mm, 1.6 mm) on the INSIDE of the rear lid (Rev K: of the case BACK WALL), the component side
//   faces forward (towards the face), the edge with J8B (8P) + J8A (4P) at the top (towards the desktop). 4× M3 3.5 mm from the corners (pitch 55 × 19), on
//   4 mm standoff posts (Rev H: 3 -> 4) Ø8.5 with M3 × 4 heat-set inserts. M3 × 6 screw from this side. The J8 cable plugs straight into the board.
cp_w          = 62;    // SKARSTA-PANEL board X (u) × Y (down)
cp_h          = 26;
cp_t          = 1.6;
cp_hole_in    = 3.5;   // M3 holes from the corners
cp_u0         = 40;    // left edge of the board from the left end of the controller (Rev K: 40, between the switch body on the left side and the cable entries)
cp_zt         = -6;    // top edge of the board (z, down from the desktop)
cp_so         = 6;     // standoff posts (height from the inner face of the lid), Rev H: 3 -> 4, 2026-10-16: 4 -> 6 for the M3 × 5.7 heat-set inserts (instead of M3 × 4) and M3 × 8 screws
cp_boss_d     = 8.5;   // post diameter (Rev H: 7 -> 8.5: wall around the insert (8.5 − 4.2) / 2 = 2.15 ≥ 2 mm)
cp_ins_l      = ins_m3_l;   // 2026-10-16: M3 × 5.7 heat-set insert (the same as in the box mounting plate), previously M3 × 4
cp_scr_l      = 8;     // 2026-10-16: M3 × 8 screw (button head): board 1.6 + 6.4 mm into the 5.7 insert
cp_scr_hole   = cp_scr_l - cp_t + 0.4;   // hole below the top face of the post: screw tip + 0.4 (4.8)
cp_hdr_h      = 7;     // JST-XH vertical: height above the board
cp_plug_h     = 12;    // inserted housing + wire bend in front of the board (collision envelope)
cp_xh_w       = 5.75;  // JST-XH housing: depth (perpendicular to the pin row)
// 2026-10-16: J8 split by cable, the pair is centered and > 2 mm remains between the housings.
cp_j8b_x      = 15.05; // J8B 8P: pin 1 on the left
cp_j8a_x      = 39.45; // J8A 4P: pin 1 on the left
cp_j8_y       = 3.6;   // J8A/J8B pin row from the top edge of the board
cp_row_y      = 12.4;  // pin 1 of the bottom row (pins vertical)
// [name, pin count, pin 1 x, pin 1 y, row direction (0 = along X, 1 = along Y downward)]
cp_conn       = concat([["J8B", 8, cp_j8b_x, cp_j8_y, 0], ["J8A", 4, cp_j8a_x, cp_j8_y, 0], ["J5", 4, 12.5, cp_row_y, 1]],
                       [for (k = [0 : 4]) [str("J6", chr(97 + k)), 2, [19.9, 27.3, 34.7, 42.1, 49.5][k], cp_row_y, 1]],
                       [["J10", 2, 57.1, cp_row_y, 1]]);
cp_min_gap    = 2;     // required gap of the board envelope from the button bodies / OLED / switch
cp_show_env   = true;  // show the envelope of the inserted housings transparently in the render (cp_plug_h)
cp_holes_uz   = [for (x = [cp_hole_in, cp_w - cp_hole_in], y = [cp_hole_in, cp_h - cp_hole_in]) [cp_u0 + x, cp_zt - y]];   // [u, z] of the M3 holes

// ============================================================ DERIVED VALUES
axis_z        = -sock_z;
// ---- OBSOLETE (Rev I 2026-10-14): the old adapter chain (36GP on the FRONT socket). It is frozen at the original assumption of an axis 48 mm
//      below the desktop (o_axis_z) so that PART "print" still produces exactly the archived skarsta_mount.stl. None of this is drawn in the scenes.
o_sock_z      = 48;                        // OBSOLETE: old axis depth PLACEHOLDER (actual 15, MEASURED 2026-10-14)
o_axis_z      = -o_sock_z;
cp_y1         = -gap_socket;               // coupling face at the socket
cp_y0         = cp_y1 - cp_l;
shaft_tip_y   = cp_y0 + shaft_in_cp;
boss_y1       = shaft_tip_y - shaft_l;     // boss face
gb_face_y     = boss_y1 - boss_l;          // motor gearbox face
plate_y1      = gb_face_y + br_t;          // front side of the bracket face
foot_z        = o_axis_z + br_axis_h;      // foot seating surface (top side) - OBSOLETE, frozen
base_t        = -foot_z;                   // adapter thickness at the foot
foot_y1       = plate_y1;                  // foot: Y from foot_y0 to foot_y1
foot_y0       = plate_y1 - br_foot_l;
hex_len       = hex_in_cp + gap_socket + sock_depth - 1;  // 1 mm clearance at the bottom

base_y1       = foot_y1 + stop_t;          // front edge of the adapter (end stop)
base_y0       = foot_y0 - slide;           // rear edge (open slots)
base_len      = base_y1 - base_y0;
lip_in        = br_w/2 + lip_clear;        // inner edge of the lip

assert(base_t >= 8, str("OBSOLETE adapter would be only ", base_t, " mm"));
assert(slide > sock_depth + gap_socket + 5, "OBSOLETE adapter: slide must pull the hex out of the socket");
echo(str("OBSOLETE (Rev I) old adapter skarsta_mount.stl: base_t = ", base_t, " mm, base_len = ", base_len, " mm (frozen at axis ", o_sock_z,
         " mm below the desktop, actual ", sock_z, " mm) - do not print"));

// ---------------------------------------------- derived: whole leg and bottom limit switch
leg_cy        = gb_d / 2;                  // leg tube axis in Y (2026-11-16: the tube is 70 mm deep like the leg head -> flush with it,
                                           //   axis in the middle, an assumption to be checked by photo. The printed parts do not depend on the position)
floor_z      = -(desk_h - top_t);         // floor in desk coordinates
tube_bot_z    = -gb_h - outer_l;           // bottom end of the outer tube
clip_y        = (gb_d - leg_d) / 2 - clip_t;   // front face of the clips on the tube
// bottom limit switch (2026-11-16, post on the foot): D2F body vertical BEHIND the rear wall of the outer tube at its end, roller
// at the bottom (sw_roll_up above the tube end), points back (+Y) at the clamp post on the foot (lead-in ramp at the top, dwell down to the foot)
z_rb          = tube_bot_z + sw_roll_up;   // roller axis of the bottom limit switch (clip flush with the tube end)
y_band_back   = leg_cy + (leg_d + tube_fit) / 2 + clip_t;   // rear face of the clip band
// bottom limit switch cable (2026-11-16): at the BACK along the rear wall of the outer tube (previously on the −X side), cable holder on the band left of the D2F
sr_x          = sw_bot_x - 10;                               // cable axis in X
sr_y          = y_band_back + 1.6 + (d_sw + 0.4) / 2;        // cable axis in the clip's cable holder
sr_yt         = leg_cy + leg_d / 2 + d_sw / 2 + 0.2;         // cable axis on the rear tube wall above the clip (cable clips)
sr_z0         = 17;                                          // bottom of the cable holder above the tube end (above the upper M2 screw)
sw_bot_face_y = y_band_back + sw_adj + 0.5 + sw_h;          // body actuating face (body behind the band even at adjustment −sw_adj)
y_post_ref    = y_band_back + roll_free_band + roll_gap;   // top edge of the lead-in ramp (free roller roll_gap in front of it), 2026-12-05 from the
                                                            //   measured roller (previously sw_bot_face_y + 0.5 + lev_t + roll_d)
y_dwell       = y_post_ref - bot_cam_t;    // post dwell face = clamp face (presses the lever by sw_pt + sw_press)
sw_slot_off   = roll_free_band - (sw_bot_face_y - y_band_back) - roll_free_face;   // actual D2F offset in the slots (+2, drawing only)
// D2F mounting hole axes along the body, measured from the roller axis
sw_hole_dz    = [for (s = [-1, 1]) sw_l - 1 - (sw_l / 2 + s * d2f_pitch / 2)];
// side plate on the +X side of the body, slots in the lever direction (Y), sits against the rear face of the band
bch_x0        = sw_bot_x + sw_t / 2;
bch_hy        = sw_bot_face_y - sw_hole_v;     // D2F hole axis in Y (slot center)
bch_y0        = y_band_back - 1;               // reaches 1 mm into the band
bch_y1        = bch_hy + sw_adj + sw_hole_d / 2 + 2;   // rear edge of the side plate
bot_clip_sx   = 8;                             // split plane of the bottom clip (ears clear of the limit switch side plate)
// post: lead-in ramp (length ramp_l) -> trips after trip_d from the top edge -> dwell down to the clamp base
function ramp_l(t) = t / tan(cam_ang);
trip_d        = (roll_gap + sw_pt) / tan(cam_ang); // travel along the ramp until tripping
// heights ABOVE THE TOP SURFACE OF THE FOOT, at h_min (IKEA end stop) the end of the outer tube is at tube_foot_gap
r0_h          = tube_foot_gap + sw_roll_z;      // roller axis at the IKEA end stop (clip flush with the tube end), measured 2026-12-05
bot_trip_h    = r0_h + sw_margin;               // roller axis at the moment of tripping
bot_ramp_h    = bot_trip_h + trip_d;            // top edge of the lead-in ramp = top of the post
bot_dwell_h   = bot_ramp_h - ramp_l(bot_cam_t); // upper start of the dwell
in_top_h_min  = h_min - top_t - gb_h;                  // gearbox bottom above the floor at h_min
overlap_hmax  = foot_h + in_l - (h_max - top_t + tube_bot_z);
assert(bot_cam_t > roll_gap + sw_pt, "the post lead-in ramp is too low -> the limit switch will not trip");
assert(bot_cam_t - roll_gap <= sw_pt + sw_ot,
       "the post lead-in ramp is too high -> it pushes the D2F lever past its overtravel");
assert(sw_margin - clip_up_max >= overrun_mm + 2,
       str("after clip adjustment the limit switch would trip only ", sw_margin - clip_up_max, " mm above the end stop (overrun ", overrun_mm, " + 2 mm)"));
assert(sw_margin + 5 <= fw_bot_release_mm,
       "after cranking down to the end stop the switch would not release within bot_release_max_cm (R2) on the way up -> FAULT, lower sw_margin");
assert(r0_h - roll_d / 2 >= 1, "the roller would hit the foot at the IKEA end stop");
assert(sw_roll_up - 1 >= 0, "the D2F body would stick out below the tube end and hit the foot at the end stop");
assert(bch_y1 + 1.5 < y_dwell, "the limit switch side plate would hit the clamp on the foot at the end stop");
assert(y_band_back + clip_ear_l + 1.5 < y_dwell, "the rear clip ear would hit the clamp on the foot at the end stop");
assert(bch_x0 + ch_t + 1 < bot_clip_sx - clip_gap / 2 - clip_ear_t, "the limit switch side plate would intrude into the rear clip ear");
assert(sr_z0 >= sw_roll_up + max(sw_hole_dz) + 2, "the cable holder would cover the upper M2 screw of the limit switch");
assert(sr_x + (d_sw + 0.4) / 2 + 1.8 + 1 < sw_bot_x - sw_t / 2 - 1.3, "the cable holder would hit the M2 screw heads");
assert(sr_y + (d_sw + 0.4) / 2 + 1.6 + 1.5 < y_dwell, "the cable holder would hit the clamp on the foot at the end stop");
fp_xi    = foot_w / 2 + fp_clr;                      // inner face of the upper part posts
fp_xs    = fp_xi + fp_tw / 2;                        // M3 screw axis (x = ±fp_xs)
fp_xe    = fp_xi + fp_tw;                            // outer end of the upper part and the bar
fp_scr_y = y_dwell + fp_l / 2;                       // screws at the middle of the clamp length
fp_bar_z = -foot_tot_h - fp_bar_t;                   // bottom of the bar
fp_nut_clr = 0.2;                                     // tight nut pocket (the nut does not fall out)
fp_nut_z = fp_bar_z + 0.2 + m3_nut_h / 2;            // nut axis in the pocket on the underside of the bar (recessed 0.2)
fp_tip_z = fp_bar_z + 0.3;                           // screw tip flush with the bottom of the nut (does not stick out towards the floor)
fp_seat_z = fp_tip_z + fp_scr_l;                     // head seating surface in the post counterbore
fp_tw_z  = -foot_tot_h + fp_tw_gap;                  // bottom of the posts
fp_nut_R = (m3_nut_af + fp_nut_clr) / cos(30) / 2;   // nut pocket radius across corners
assert(foot_gap - fp_bar_t >= 1.5, "the lower clamp bar would be too close to the floor");
assert(fp_tip_z >= fp_bar_z + 0.2, "the clamp screw would stick out below the bar -> shorter screw");
assert(fp_bar_t - (m3_nut_h + 0.2) >= 2.5, "too little material left above the nut pocket in the bar");
assert(fp_seat_z <= fp_base_t - 1, "the screw is short, the head would sit above the upper part -> longer screw");
assert(fp_seat_z - fp_tw_z >= 6, "too little material left in the post under the screw head -> shorter screw");
assert(fp_tw >= fp_cb_d + 1.8, "the post is too narrow for the head counterbore (wall < 0.9 mm)");
assert(fp_xs + fp_nut_R + 0.6 <= fp_xe, "the nut pocket would break out of the end of the bar");
assert(fp_l >= 2 * fp_nut_R + 2 && fp_l >= fp_cb_d + 2 && fp_l >= post_d + 2, "the clamp is too short (nut pocket, counterbore, post)");
assert(foot_h + in_l < in_top_h_min, "the inner tube would hit the gearbox at h_min -> shorten in_l");
// ---- collar at the foot (tube_collar), locally z = 0 top surface of the foot, x and y as the desk
h_stop    = h_min + col_h;                              // lowest desktop position with the collar (by crank), the motor stays higher
col_xo    = leg_w / 2 - col_inset;                      // outer face of the ring in X (±)
col_y0    = leg_cy - leg_d / 2 + col_inset;             // front face of the ring
col_y1    = leg_cy + leg_d / 2 - col_inset;             // rear face of the ring
col_yi0   = leg_cy - (in_d + col_fit_y) / 2;            // inner faces (narrower tube)
col_yi1   = leg_cy + (in_d + col_fit_y) / 2;
col_xl    = col_sx - col_gap / 2;                       // right end of the left part
col_xr    = col_sx + col_gap / 2;                       // left end of the right part
col_yb    = y_dwell + post_d + col_gus;                 // rear end of the block (base of the post gusset)
col_scr_y = [col_y0 - col_fl / 2, col_y1 + col_fl / 2]; // screws in the front and rear flange
col_scr_z = col_base_h / 2;
col_seat_x = col_xo - col_cb_h;                         // head seating surface in the counterbore (right part)
col_tip_x  = col_seat_x - col_scr_l;                    // screw tip (in the left part)
col_nut_x0 = col_tip_x + 0.2;                           // nut fully on the thread, tip 0.2 mm past it
col_nut_x1 = col_l1 - col_xo + ceil((col_nut_x0 + m3_nut_h + 0.3 + col_xo - col_l1) / col_lh) * col_lh;   // end of the pocket
                                                        //   in X = ceiling when printed on its side (z' = x + col_xo) on a layer boundary
col_nut_w  = m3_nut_af + 0.3;                           // pocket in Y (flats vertical -> the nut cannot turn)
col_nut_zb = col_scr_z - m3_nut_af / cos(30) / 2 - 0.15;   // pocket bottom (open from the top)
col_wt     = (leg_w - 2 * tube_t) / 2;                  // inner face of the wide tube wall in X (±)
assert(sw_margin - clip_up_max - col_h >= overrun_mm + 2,
       str("collar: after clip adjustment the motor would run down to the ring (remaining ", sw_margin - clip_up_max - col_h, " mm, overrun ", overrun_mm, " + 2) -> lower col_h"));
assert(col_h - col_base_h >= 3, "collar: the clip and D2F side plate would land on the flanges and block at the new end stop");
assert(col_h + sw_roll_z - roll_d / 2 >= col_base_h + 1, "collar: the roller would hit the block at the new end stop");
assert(col_wt + 0.5 <= col_xo, "collar: the wide tube wall would miss the ring and not land on it");
assert(col_xo - in_w / 2 >= 3 && col_yi0 - col_y0 >= 3, "collar: the ring wall is thinner than 3 mm");
assert(col_post_x1 >= sw_bot_x + roll_w / 2 + 1, "collar: the post dwell does not cover the full roller width");
assert(col_tip_x >= -col_xo + 2 && col_nut_x0 > -col_xo + 1, "collar: the screw is too long, it would stick out of the left part");
assert(col_xl - col_nut_x1 >= 3, "collar: too little material left between the nut pocket and the split plane");
assert(col_xo - col_cb_h - col_xr >= 4, "collar: too little material left in the right part under the screw head");
assert(col_nut_zb >= 0.5, "collar: the nut pocket would break through the bottom");
assert(abs((col_nut_x1 + col_xo - col_l1) / col_lh - round((col_nut_x1 + col_xo - col_l1) / col_lh)) < 1e-6 &&
       abs((col_cb_h - col_l1) / col_lh - round((col_cb_h - col_l1) / col_lh)) < 1e-6,
       "collar: the ceiling of the nut pocket or counterbore is not on a layer boundary, the sacrificial bridges would smear");
assert(col_nut_w > m3_d + 2 && col_cb_d > m3_d + 2, "collar: the sacrificial bridges would be narrower than 1 mm");
assert(col_xr + 4 <= in_w / 2, "collar: the right 'C' is too short, it will not grip the narrower tube");
assert(col_gus >= 5 && col_gus_h - col_base_h >= 2 * col_gus && col_gus_h < bot_dwell_h, "collar: the post gusset is too small or taller than the post");
echo(str("bottom limit switch (post on the foot): trips ", sw_margin, " mm above the IKEA end stop with the clip flush with the tube end",
         " (clip higher by Δ <= ", clip_up_max, " mm -> Δ lower), post top ", bot_ramp_h, " mm above the foot, dwell from ",
         bot_dwell_h, " mm down, dwell face ", y_dwell - (leg_cy + leg_d / 2), " mm behind the rear tube wall,",
         " tube overlap at h_max: ", overlap_hmax, " mm"));
echo(str("Rev J bottom limit switch: press past the trip point ", sw_press, " mm (overtravel margin ", sw_ot - sw_press,
         " mm), lead-in ramp ", bot_cam_t, " mm, adjustment ±", sw_adj, " mm"));
echo("limit switch: clip 2× M3×12 + 2 M3 nuts, clamp 2× M3×8 + 2 M3 nuts, D2F 2× M2×10 + 2 M2 nuts");

// ---------------------------------------------- derived: box
box_base_h    = box_h - box_lid_h;         // base rim (42)
// local box coordinates -> desk: the box hangs LID DOWN (rotated 180° around the X axis), outer floor against the desktop underside (Z = 0)
function box_pt(p) = [box_x0 + p[0], box_y0 + box_d - p[1], -p[2]];
module place_box() { translate([box_x0, box_y0 + box_d, 0]) rotate([180, 0, 0]) children(); }
gl_out        = 16;                        // PLACEHOLDER protrusion of the PG7 / M12 cable glands out of the wall

// ============================================================ COLORS
C_DESK  = [0.93, 0.91, 0.86];
C_STEEL = [0.55, 0.57, 0.60];
C_IKEA  = [0.25, 0.25, 0.27];
C_MOTOR = [0.80, 0.82, 0.85];
C_CAN   = [0.30, 0.45, 0.75];
C_ENC   = [0.15, 0.15, 0.15];
C_BRKT  = [0.20, 0.20, 0.22];
C_CPL   = [0.85, 0.35, 0.20];
C_SPIDER= [0.95, 0.80, 0.10];
C_HEX   = [0.45, 0.30, 0.60];
C_PRINT = [0.15, 0.65, 0.45];
// --- full build (legend):
//   C_FLOOR     light beige      floor
//   C_FOOT      dark gray        leg foot
//   C_INNER     light steel      inner (fixed) tube
//   C_ALU       light aluminum   metal heatsinks
//   C_SW        magenta          D2F body (highlight only, the real one is black),  C_LEVER steel lever and roller
//   C_PRINT     green            printed parts (clips, end stop, cam, box holders)
//   C_CAM       orange           lead-in cam of the bottom limit switch (printed)
//   C_BOX       gray             IP67 box,  C_LID  transparent lid
//   C_PCB       green board      perfboard / ESP expansion board
//   C_PCB_BLK   black board      ESP32 DevKitC,  C_CAN_RF  silver module shield
//   C_PCB_BLUE  blue             LM2596,  C_PCB_TEAL  INA226,  C_PCB_RED  MD13S
//   C_TERM      green terminal block,  C_HDR black headers / sockets,  C_JST white JST-XH
//   C_WAGO      translucent gray + C_WAGO_LEV orange levers
//   C_BTN       black UP/DOWN buttons,  C_BTN_P blue P1–P3,  C_BTN_STOP red (power switch)
//   C_OLED      dark blue        OLED display
//   C_GLAND     black            PG7 / PG11 / M12 cable glands
//   C_PSU       black            PSU (Rev E: 20 V laptop adapter plugged into the power strip, hook-and-loop strap),  C_STRIP white 5× power strip
//   C_WIRE_RED / C_WIRE_BLK      motor M+ / M− (twisted pair)
//   C_WIRE_ENC  gray             encoder (shielded)
//   C_WIRE_SW   dark gray        bottom limit switch
//   C_WIRE_DC   black            PSU DC cable (20 V, cut off) -> M12 (AG-12) in the left box wall,  C_WIRE_AC  white  power strip cord
//   C_TIE       natural nylon    cable clips and cable ties
C_FLOOR    = [0.86, 0.84, 0.78];
C_FOOT     = [0.30, 0.30, 0.32];
C_INNER    = [0.70, 0.72, 0.75];
C_SW       = [0.85, 0.10, 0.60];
C_LEVER    = [0.78, 0.78, 0.80];
C_ALU      = [0.82, 0.84, 0.87];
C_BOX      = [0.58, 0.60, 0.62];
C_LID      = [0.75, 0.85, 0.95];
C_PCB      = [0.10, 0.45, 0.22];
C_PCB_BLK  = [0.12, 0.12, 0.14];
C_CAN_RF   = [0.85, 0.85, 0.88];
C_PCB_BLUE = [0.10, 0.30, 0.75];
C_PCB_TEAL = [0.05, 0.55, 0.60];
C_PCB_RED  = [0.75, 0.12, 0.12];
C_PERF     = [0.80, 0.62, 0.35];
C_TERM     = [0.15, 0.60, 0.25];
C_HDR      = [0.05, 0.05, 0.05];
C_JST      = [0.95, 0.95, 0.92];
C_WAGO     = [0.80, 0.82, 0.85];
C_WAGO_LEV = [1.00, 0.55, 0.05];
C_BTN      = [0.10, 0.10, 0.10];
C_BTN_P    = [0.15, 0.40, 0.90];
C_BTN_STOP = [0.90, 0.10, 0.10];
C_BEZEL    = [0.75, 0.75, 0.78];
C_OLED     = [0.05, 0.10, 0.35];
C_PMMA     = [0.85, 0.90, 1.00];
C_GLAND    = [0.10, 0.10, 0.12];
C_PSU      = [0.07, 0.07, 0.08];
C_STRIP    = [0.96, 0.96, 0.94];
C_CAM      = [0.95, 0.55, 0.10];
C_LABEL    = [0.60, 0.60, 0.62];
C_WIRE_RED = [0.85, 0.08, 0.08];
C_WIRE_BLK = [0.05, 0.05, 0.05];
C_WIRE_ENC = [0.62, 0.62, 0.64];
C_WIRE_SW  = [0.28, 0.28, 0.32];
C_WIRE_DC  = [0.02, 0.02, 0.02];
C_WIRE_AC  = [0.92, 0.92, 0.90];
C_TIE      = [0.95, 0.93, 0.82];
C_BRASS    = [0.80, 0.65, 0.25];
C_PLATE    = [0.62, 0.80, 0.70];   // printed mounting plate in the box (lighter shade of the printed parts)
C_SLEEVE   = [0.78, 0.79, 0.82];   // Rev I: M8 washer posts in the motor bracket
C_GUARD    = [0.60, 0.85, 0.72];   // Rev I: coupling guard (printed, lighter green than the bracket)


// ============================================================ DRIVE Rev I (2026-10-14): Chihai CHR-GM37-550ABHL 1:150 behind the REAR face of the leg
// PART "assembly" / "exploded" / "drive_side" / "motor_bracket" / "coupling_guard" / "front_cap" / "guard_view"
// Concept (corrected 2026-10-14: rear rail bolts 46.5 / 114.5 mm from the axis, original M8 × 20, blind thread): the socket axis is only 15 mm below the desktop -> motor with a 37 mm spur gearbox and an output shaft 7 mm off
// the gearbox axis, COAXIAL with the socket on the REAR face of the right leg, the body points back under the desktop, shaft at the TOP (gearbox 3.5 mm below the desktop).
//   - HEX PIN: 6 mm hex from the back, hex_in mm into the leg (engages the middle of the hex zone hexz), gap stub_gap, hex_in_cpl mm in the coupling.
//     The front part of the hex zone stays free -> the emergency crank works from the front even with the hex pin in the leg (power OFF, cap removed).
//   - COUPLING D25 × L30 6×7 (clamping hubs) sits 2.5 mm below the desktop: the desktop is the top cover.
//   - MOTOR BRACKET (PART "motor_bracket", PETG): block on the rear rail via 2 M8 bolts (replacing the original ones, longer by brk_m8_add) in STEEL
//     tubes Ø13 (the M8 preload goes through steel only, the plastic is held by the washer under the head) + front plate the motor hangs from by its face (4× M3).
//     Round holes 68 mm apart take the reaction torque by shape. Printed with the rear face (motor face) on the bed: the layers lie in the torque plane.
//   - COUPLING GUARD (PART "coupling_guard"): printed U-shell open upwards towards the desktop, 2× M3 from below into heat-set inserts in the bracket, 4 access
//     holes Ø5.8 in the bottom over the coupling clamp screws. Mandatory before the first run on the desk.
// Coordinates as everywhere: Y = 0 front face of the leg, +Y backwards, X = 0 / Z = axis_z socket axis, Z = 0 desktop underside.

// ---- MOTOR Chihai CHR-GM37-550ABHL, DC24V 85W, 1:150 (drawing from the seller listing)
gm_gb_d     = 37.4;   // MEASURED 2026-10-27: widest point Ø37.4 (cylinder behind the shaft 36.8), taken as the envelope, drawing Ø37
gm_gb_l     = 26.7;   // MEASURED 2026-10-27: 26.7 = the 26.5 variant (total length including the shaft 119.6)
gm_gb_l_alt = 29.0;   // second option from the table (not on the actual part), the checks below keep it as a margin
gm_can_l    = 57;     // 550 motor body [V drawing]
gm_can_d    = 37.4;   // MEASURED 2026-10-27 as an envelope: widest point of the motor 37.4 (the can was not measured separately, the drawing does not dimension it)
gm_pcb_d    = 34;     // PLACEHOLDER encoder board (green) at the end of the can
gm_enc_d    = 32;     // encoder cap Ø32 [V drawing]
gm_enc_l    = 15;     // 15 REF including the board [V drawing]
gm_conn     = [6, 17.5, 10];     // PLACEHOLDER XH2.54 6-pin connector on the edge of the encoder board with the plug: radial × tangential × along the axis
gm_conn_a   = 270;    // MEASURED 2026-10-27: connector at the BOTTOM (6 o'clock) with the shaft at the top, the edge without cable is flush with the can (0 = 3 o'clock = +X)
gm_plug_l   = 12;     // inserted plug + wire bend behind the connector (envelope)
gm_off      = 7;      // output shaft 7 mm off the gearbox axis [V drawing, measured 6.9], mounting: shaft at the TOP
gm_sh_d     = 6;      // Ø6 shaft with a D-flat [V]
gm_sh_flat  = 5.4;    // thickness across the flat [V, measured 5.4]
gm_sh_flat_l= 12;     // flat length from the shaft end [V]
gm_sh_l     = 21;     // the shaft protrudes 21 mm from the gearbox face INCLUDING the boss [V, measured 21.3]
gm_boss_d   = 12;     // boss Ø12 × 6 [V]
gm_boss_l   = 6;
gm_pcd      = 31;     // 6× M3 on a Ø31 pitch circle [V, measured about 30.6 across 2 screws, the Ø5 bracket holes cover that]
gm_m3_ang   = [0, 60, 120, 180, 240, 300];   // M3 holes from horizontal (2 holes horizontal, shaft at the top) [V drawing, verified on the part]
gm_rv_ang   = [30, 150, 270];   // 3 gearbox screws (recessed on the part, nothing protrudes) -> the bracket face is flat, no relief (dropped 2026-10-27)
gm_thr      = 8;      // MEASURED 2026-10-27: M3 thread in the face at least 8 mm (M3×8 goes in by hand up to the head), the drawing claimed 3
gm_mass     = 0.31;   // kg [V]
gm_T_max    = 3.4;    // Nm: gearbox limit 35 kg·cm [V NFP/PMD]

// ---- COUPLING D25 × L30, clamping hubs 6 × 7 (LH HWP XB25×30)
cpl_d       = 25;     // [V]
cpl_l       = 30;     // [V]
cpl_hub_l   = 10.8;   // PLACEHOLDER clamping hub length (from photo ~11)
cpl_cs_dz   = 5.5;    // PLACEHOLDER clamp screw axis from the outer hub face (from photo) - measure
cpl_cs_e    = 8.25;   // PLACEHOLDER offset of the M3 clamp screw axis from the coupling axis
cpl_cs_hz   = sqrt(pow(cpl_d / 2, 2) - pow(cpl_cs_e, 2));   // clamp screw head (screw vertical) from the axis ~ hub surface (9.4)

// ---- chain along the axis (Y): rear face of the leg -> hex pin -> coupling -> shaft -> motor face
hex_in      = 35;     // hex inserted into the leg from the back (~35)
stub_gap    = 3;      // gap rear face of the leg <-> front face of the coupling
hex_in_cpl  = 11;     // hex in the coupling (7 mm hub)
sh_in_cpl   = 11;     // motor shaft in the coupling (6 mm hub)
stub_l      = hex_in + stub_gap + hex_in_cpl;   // HEX PIN LENGTH = cut length of the hex (49)
stub_y0     = rear_y - hex_in;                  // front end of the hex pin in the leg (35)
stub_y1     = stub_y0 + stub_l;                 // rear end of the hex pin in the coupling (84)
cpl_y0      = rear_y + stub_gap;                // front face of the coupling (73)
cpl_y1      = cpl_y0 + cpl_l;                   // rear face of the coupling (103)
sh_tip_y    = cpl_y1 - sh_in_cpl;               // motor shaft end (92)
mface_y     = sh_tip_y + gm_sh_l;               // motor gearbox face (113)
boss_y0     = mface_y - gm_boss_l;              // boss face (107)
mface_dy    = mface_y - rear_y;                 // motor face behind the rear face of the leg (43)
gm_z        = axis_z - gm_off;                  // motor gearbox axis (-22): shaft at the top
gm_pcb_y    = mface_y + gm_gb_l + gm_can_l;     // encoder board (194)
gm_y1       = gm_pcb_y + gm_enc_l;              // end of the encoder cap (209)
gm_conn_r   = gm_pcb_d / 2 + 1;                      // connector center from the motor axis (radial, at the board edge)
gm_conn_c   = [gm_conn_r * cos(gm_conn_a), gm_z + gm_conn_r * sin(gm_conn_a)];   // [x, z] of the connector center
gm_cab_y    = gm_pcb_y + gm_conn[2] / 2 + 1.3;           // end of the cables behind the encoder connector (Y)
gm_pcb_y_alt = mface_y + gm_gb_l_alt + gm_can_l;         // the same with the longer 29 mm gearbox
gm_y1_alt   = gm_pcb_y_alt + gm_enc_l;
gm_cab_y_alt = gm_pcb_y_alt + gm_conn[2] / 2 + 1.3;
gm_y1_max   = max(gm_y1, gm_y1_alt);                     // longest possible motor (for collision checks)
gm_cab_y_max = max(gm_cab_y, gm_cab_y_alt);
// --- checks of the hex pin, coupling and shaft
eng_hex     = min(hexz[1], stub_y1) - max(hexz[0], stub_y0);    // hex pin engagement in the hex zone (15)
crank_free  = stub_y0 - hexz[0];                                 // free front part of the zone for the emergency crank from the front (15)
flat_in_hub = min(sh_tip_y + gm_sh_flat_l, cpl_y1) - max(sh_tip_y, cpl_y1 - cpl_hub_l);   // D-flat in the 6 mm clamping hub (10.8)
flat_in_cpl = min(sh_tip_y + gm_sh_flat_l, cpl_y1) - sh_tip_y;   // D-flat in the coupling (11)
boss_gap    = boss_y0 - cpl_y1;                                  // coupling <-> motor boss (4)
tips_gap    = sh_tip_y - stub_y1;                                // hex pin end <-> shaft end in the coupling (8)
hex_in_hub  = min(hex_in_cpl, cpl_hub_l);                        // hex in the 7 mm clamping hub (10.8)
cpl_desk    = sock_z - cpl_d / 2;                                // coupling below the desktop (2.5)
gm_desk     = -(gm_z + gm_gb_d / 2);                             // motor gearbox below the desktop (3.5)
can_desk    = -(gm_z + gm_can_d / 2);                            // motor can below the desktop (4.25)
enc_desk    = -(gm_z + gm_enc_d / 2);                            // encoder cap below the desktop (6)
assert(stub_y0 > hexz[0] && eng_hex >= 12, str("hex pin: engages only ", eng_hex, " mm in the hex zone (min 12)"));
assert(crank_free >= 12, str("hex pin: only ", crank_free, " mm of the hex zone left for the emergency crank from the front (min 12)"));
assert(flat_in_hub >= 10, str("the 6 mm shaft engages the D-flat in the clamping hub only ", flat_in_hub, " mm (min 10)"));
assert(boss_gap >= 1, str("the coupling would sit against the motor boss (gap ", boss_gap, " mm)"));
assert(tips_gap >= 3, str("the hex pin end and shaft end are only ", tips_gap, " mm apart in the coupling"));
assert(hex_in_hub >= 10, str("hex in the 7 mm clamping hub only ", hex_in_hub, " mm"));
assert(cpl_desk >= 1.5 && gm_desk >= 2 && can_desk >= 2 && enc_desk >= 2,
       str("motor / coupling too close to the desktop: coupling ", cpl_desk, ", gearbox ", gm_desk, ", can ", can_desk, ", encoder ", enc_desk));
assert(gm_conn_c[1] + gm_conn[1] / 2 * abs(cos(gm_conn_a)) + gm_conn[0] / 2 * abs(sin(gm_conn_a)) <= -2 - 4,
       "the encoder connector would hit the desktop (rotate the motor differently or use an angled plug)");

// ---- MOTOR BRACKET (PART "motor_bracket", PETG)
// M8 clamping = a POST OF STANDARD WASHERS (instead of a custom steel tube): m8_wn × DIN 125-A M8 in a Ø16.4 hole in the plastic, the plastic is
// 0.2 mm thinner than the post -> the M8 preload goes through steel only, on top 1× DIN 9021 M8 Ø24 over the plastic around the hole -> holds the bracket axially.
m8_wn       = 6;      // number of DIN 125-A M8 washers in the post (8 = fallback variant for a shallow thread, see the report)
sl_od       = 16;     // DIN 125-A M8: 8.4 × 16 × 1.6 [V standard]
sl_id       = 8.4;
sl_wt       = 1.6;
sl_stack    = m8_wn * sl_wt;           // steel in the post (9.6)
sl_bore     = 16.4;   // hole for the post in the plastic (tight: the reaction torque bears on it), the head of the OLD Ø13 bolt also passes through it
brk_tc      = sl_stack - 0.2;          // plastic at the clamping point (9.4) = 0.2 thinner than the post
brk_lh      = 0.2;    // layer height in the slicer (first layer too): 2 sacrificial bridges over the tunnel so the post hole prints without supports
m8_w_d      = 24;     // DIN 9021 M8: 8.4 × 24 × 2 under the head [V standard]
m8_w_t      = 2;
brk_tun_d   = 25;     // tunnel behind the post all the way out the back: the Ø24 washer, the head and a 6 mm hex key pass through
m8_L_new    = 30;     // new bolt M8 × 30 DIN 912 8.8 (standard): the thread is blind, see the engagement below
m8_under_k  = m8_L0 - 19.5;            // measured: M8 × 20 has 19.5 under the head -> actual length = nominal - 0.5
brk_m8_add  = sl_stack + m8_w_t;   // clamped length under the head (11.6): ideal length = 20 + 11.6 = 31.6
brk_fp_t    = 8;      // front (motor) plate
brk_adj     = 1;      // fine adjustment of the motor to the hex pin ±1 mm (M3 holes and boss hole with clearance)
brk_cb_d    = 9.6;    // counterbore for the M3 head (Ø5.5) + DIN 9021 M3 washer (Ø9 × 0.8)
m3_w_d      = 9;
m3_w_t      = 0.8;
brk_cb_h    = 3.3;    // counterbore: the M3 head protrudes 0.5 mm (M3 × 8: clamped 5.5 + 2.5 in the thread)
brk_m3_ang  = [0, 180, 240, 300];  // 4 face holes used (3, 9, 7 and 5 o'clock), 11 and 1 o'clock are under the coupling and the counterbore would merge with the boss hole
brk_m3_hole = 3 + 2 * brk_adj;    // M3 hole Ø5: before tightening the motor centers on the hex pin ±1 mm (coupling fitted on both pin and shaft)
brk_m3_L    = 8;      // M3 × 8 DIN 912 + M3 washer
brk_boss_hole = 15;   // boss Ø12 [V drawing] -> ±1.5, even at Ø13 ±1 remains = same as the M3 holes
brk_top     = -1.5;   // top edge of the front plate (1.5 mm below the desktop)
// MEASURED 2026-10-27 on the desk with a test strip (first 2 layers of the bracket): 2 sheet metal plates missing from the CAD
side_pl_x   = 25;     // side plate of the leg head runs the full desk depth on +X: inner face ~25 mm from the socket axis (20 from the edge of the Ø10.5 hole), rough
side_pl_h   = 41;     // reaches 41 mm below the desktop (38 from the plate above the bolts + its 3) - at the leg
side_pl_h_end = 16;   // MEASURED 2026-11-23: the bottom edge of the plate is beveled, at the desktop edge (front and back) only 16 mm
side_pl_full  = [0, gb_d];   // PLACEHOLDER: full height 41 only along the leg head, from there linear to the desktop edges (bevel start not measured)
top_pl_t    = 3;      // plate above the rear bolts just below the desktop: 3 mm thick
top_pl_l    = 10;     // sticks out 10 mm back from the rail wall, rounded edge
top_pl_x1   = -37;    // from photo: ends about 9 mm past the first M8 head towards the leg, does not reach over the coupling
brk_box_top = -5;     // top edge of the block above the rail in the band Y < brk_fl_y: 2 mm below the plate above the bolts (previously -4 only for possible flanges)
brk_ch      = 2.5;    // 45° chamfer on the top front edge of the block: margin for a possible radius in the corner between plate and wall
brk_fl_y    = rail_ry - rail_t + rail_fl + 1;   // beyond this Y (82) there can be no flange -> the block goes up to brk_top
brk_zb      = -43;    // bottom edge of the block and front plate (above the lower flange of the C-profile)
brk_x_in    = -24;    // inner end of the block (between the coupling guard and tunnel A)
brk_x_r     = 22.5;   // right edge of the front plate (Ø9.6 counterbore at the 3 o'clock hole: edge ≥ 2 mm), 2026-10-27 from 23.5 because of the side plate
brk_wall    = 4;      // walls around the pocket and tunnels
brk_gus_w   = 3;      // gusset block -> front plate next to the guard
brk_gus_y0  = 95;
gu_scr_y    = [88, 99.5];   // axes of the 2 guard screws (Y): since 2026-10-27 both on the block side (-X), the ear on +X dropped (it would hit the side plate)
key_s       = 2.5;  key_l1 = 56;  key_l2 = 18;  key_eng = 2.5;   // 2.5 mm hex key (ISO 2936: long arm 56, short 18)
key6_l1     = 90;   key6_l2 = 32;                                 // 6 mm hex key for M8 (ISO 2936)
brk_fp_y0   = mface_y - brk_fp_t;                  // front face of the front plate (105)
brk_m3_grip = brk_fp_t - brk_cb_h + m3_w_t;        // clamped length under the M3 head incl. washer (5.5)
brk_m3_eng  = brk_m3_L - brk_m3_grip;              // M3 engagement in the motor face (2.5)
brk_x_out   = rs_x[1] - brk_tun_d / 2 - brk_wall;  // outer end of the block (-127.2)
brk_rec_x   = max(rs_x[0] + sl_bore / 2 + 2, rail_bead[0] - 1.5);   // from this X on the block face is recessed (rail bead, leg) (-29.5)
brk_fr_rec  = rear_y + rail_bead[2] + 1;           // recessed block face (74)
brk_pk      = [rs_x[1] + brk_tun_d / 2 + brk_wall, rs_x[0] - brk_tun_d / 2 - brk_wall, brk_zb + brk_wall, brk_box_top - brk_wall];   // pocket X0 X1 Z0 Z1
brk_ins_xy  = [for (y = gu_scr_y) [brk_x_in - 4.5, y]];   // M3 heat-set inserts for the guard (into the block from below)
brk_ins_xtra = 0.3;                    // Rev J: insert hole only 0.3 deeper, so the 8 mm lug keeps a 2 mm wall (insert 5.7)
brk_m8_L    = m8_L_new;                            // length of the new M8 (30, ideal 31.6)
m8_eng0     = (m8_L0 - m8_under_k) - rail_t;       // original screw in the leg (17.5 mm, of which ~5 mm plain shank)
m8_eng0_thr = m8_eng0 - 5;                          // original thread engagement (~12.5)
m8_eng      = (m8_L_new - m8_under_k) - sl_stack - m8_w_t - rail_t;   // new M8 × 30 in the leg (15.9, fully threaded)
m8_hand_min = (m8_L_new - m8_under_k) - sl_stack - m8_w_t;            // hand test: M8 × 30 must thread in this far by hand from the rail face (17.9, with 8 washers 14.7)
function gm_hole_xz(a, r = gm_pcd / 2) = [r * cos(a), gm_z + r * sin(a)];

// ---- COUPLING GUARD (PART "coupling_guard", PETG)
fl_out_y1_c = rail_ry - rail_t + rail_fl;   // end of the flanges, if they pointed outward (81)
gu_clr      = 5;      // radial clearance to the Ø25 coupling
gu_t        = 3;      // wall
gu_ri       = cpl_d / 2 + gu_clr;     // inner half-width (17.5)
gu_ro       = gu_ri + gu_t;           // 20.5
gu_zi       = axis_z - gu_ri;         // inner bottom (-32.5)
gu_zo       = gu_zi - gu_t;           // outer bottom (-35.5)
gu_top      = -2;                     // top edges 2 mm below the desktop (gap ≤ 4)
gu_y0       = rear_y + 2;             // front end 2 mm from the rear face of the leg
gu_y1       = brk_fp_y0 - 1.5;        // rear end 1.5 mm from the face plate (face M3 heads protrude 0.5)
gu_lug_y0   = fl_out_y1_c + 1;        // lug (Y gu_lug_y0..gu_y1) = 84: behind the lower flange, in case one points outward
gu_lug_t    = 4;
gu_lug_z1   = brk_zb;                 // lug sits under the bracket block / ear
gu_lug_z0   = gu_lug_z1 - gu_lug_t;
gu_lug_x    = [brk_x_in - 8, gu_ro];   // lug on the left only (-32), on the right the guard ends at its wall
gu_acc_d    = 5.6;                    // access holes (ISO 13857: circle ≤ 6 mm, reach ≥ 5 mm). 2026-10-27 teardrop shape (5.8 -> 5.6), it still fits a Ø6 circle
gu_td_a     = 0.2;                    // teardrop: top truncated 1 layer above the circle (Hydra Research: horizontal holes, a = layer height)
// hole printed lying flat: circle + 45° tip pointing up in the print direction (+v), cut off at r + a, so the roof has no overhang
module teardrop_2d(d, a = gu_td_a, fn = 32) {
  intersection() { union() { circle(d = d, $fn = fn); rotate(45) square(d / 2); } translate([-d / 2, -d / 2]) square([d, d + a]); }
}
function td_encl_d(d, a = gu_td_a) = let(r = d / 2, t = r + a, w = r * sqrt(2) - t, c = (w * w + t * t - r * r) / (2 * (r + t))) 2 * (r + c);   // smallest circle enclosing the teardrop
gu_acc_y    = [cpl_y0 + cpl_cs_dz, cpl_y1 - cpl_cs_dz];   // above the clamp screws of the front (7) / rear (6) hub
gu_scr_L    = 8;                      // M3 × 8 from below: lug 4 + 4 in the insert
// --- bracket checks
fl_top_in   = -(rail_t + rail_r);                 // lower face of the upper flange + radius
fl_bot_in   = -rail_h + rail_t + rail_r;          // upper face of the lower flange + radius
fl_out_y1   = rail_ry - rail_t + rail_fl;          // end of the flanges, if they pointed outward (+Y)
brk_cpl_rad = -brk_x_in - cpl_d / 2;              // block <-> coupling, radial
brk_cpl_ax  = brk_fp_y0 - cpl_y1;                 // face plate <-> coupling, axial
brk_w_tun   = [brk_x_in - (rs_x[0] + brk_tun_d / 2), (rs_x[1] - brk_tun_d / 2) - brk_x_out,
               brk_top - (rs_z + brk_tun_d / 2), (rs_z - brk_tun_d / 2) - brk_zb,
               brk_pk[0] - (rs_x[1] + brk_tun_d / 2), (rs_x[0] - brk_tun_d / 2) - brk_pk[1]];   // walls around the tunnels and the pocket
brk_cb_edge = min([for (a = brk_m3_ang) let(p = gm_hole_xz(a))
                   min(brk_top - (p[1] + brk_cb_d / 2), (p[1] - brk_cb_d / 2) - brk_zb, p[0] > 0 ? brk_x_r - (p[0] + brk_cb_d / 2) : 99)]);
brk_m3_boss = min([for (a = brk_m3_ang) norm(gm_hole_xz(a) - [0, axis_z]) - brk_m3_hole / 2 - brk_boss_hole / 2]);
brk_cb_boss = min([for (a = brk_m3_ang) norm(gm_hole_xz(a) - [0, axis_z]) - brk_cb_d / 2 - brk_boss_hole / 2]);
brk_ins_w   = [brk_x_in - (brk_ins_xy[0][0] + ins_m3_d / 2), (gu_scr_y[1] - gu_scr_y[0]) - ins_m3_d,
               (rs_z - brk_tun_d / 2) - (brk_zb + ins_m3_l + brk_ins_xtra),
               (gu_scr_y[0] - m3_d / 2) - gu_lug_y0, gu_y1 - (gu_scr_y[1] + m3_d / 2)];   // insert walls: to the inner end of the block, between the inserts, below the tunnel (Z), lug edges
assert(-brk_top >= 1 && -brk_box_top >= 1, "bracket: top edge closer than 1 mm to the desktop");
assert(abs((mface_y - rail_ry - brk_tc) / brk_lh - round((mface_y - rail_ry - brk_tc) / brk_lh)) < 1e-6,
       "bracket: tunnel / stack hole transition is not on a 0.2 mm layer boundary, the sacrificial bridges would smear");
assert(brk_fl_y >= fl_out_y1 + 1 - 1e-6 && brk_fl_y < brk_fp_y0, "bracket: the taller part of the block would hit the C-channel flanges (if they pointed outward)");
assert(brk_top >= gm_z + gm_gb_d / 2 + 1, "bracket: face plate does not cover the top edge of the gearbox face");
assert(brk_box_top <= fl_top_in - 0.5 && brk_zb >= fl_bot_in + 0.5,
       str("bracket above the rail does not fit between the C-channel flanges (Z ", brk_box_top, "..", brk_zb, ", free ", fl_top_in, "..", fl_bot_in, ")"));
assert(gu_lug_y0 >= fl_out_y1 + 1, "guard lug under the block would hit the lower C-channel flange (if it pointed outward)");
assert(brk_rec_x <= rail_bead[0] - 1 && brk_fr_rec >= rail_ry + rail_bead[2] + 1, "bracket: block face at the leg does not clear the rail bead");
assert(brk_rec_x - (rs_x[0] + sl_bore / 2) >= 2 - 1e-6, "bracket: wall between the tube A hole and the face recess < 2 mm");
assert(brk_rec_x <= -gb_w / 2 - 1 && brk_fr_rec >= rear_y + 2, "bracket: block would rest against the rear face of the leg (it protrudes 2 mm in front of the rail)");
assert(min(brk_w_tun) >= brk_wall - 1e-6, str("bracket: wall around tunnel / pocket < ", brk_wall, " mm: ", brk_w_tun));
assert(brk_cpl_rad >= 3 && brk_cpl_ax >= 1.5, str("bracket: block / face plate too close to the coupling (", brk_cpl_rad, " / ", brk_cpl_ax, ")"));
assert(sl_bore >= m8_hd + 0.2 && sl_bore - sl_od <= 0.4 + 1e-6, "bracket: stack hole does not pass the old M8 head / stack has too much play in the hole");
assert(abs(sl_stack - brk_tc - 0.2) < 1e-6 && brk_tc >= 6, "bracket: clamped plastic must be 0.2 thinner than the washer stack (and at least 6 mm)");
assert(m8_eng >= 12 && m8_eng <= m8_eng0 + 1e-6, str("M8 × ", m8_L_new, ": in the leg ", m8_eng, " mm (min 12, max as the original ", m8_eng0, ")"));
assert(brk_tun_d >= m8_w_d + 1 && m8_w_d >= sl_bore + 2, "bracket: tunnel does not pass the Ø24 washer / washer does not overlap the stack hole");
assert(brk_box_top - (rs_z + brk_tun_d / 2) >= 2 - 1e-6, "bracket: tunnel roof in the flange zone < 2 mm");
assert(brk_m3_L == brk_m3_grip + 2.5 && brk_m3_eng <= gm_thr - 0.5 && brk_m3_eng >= 2.5 - 1e-6,
       str("face M3: length ", brk_m3_L, " ≠ grip ", brk_m3_grip, " + 2.5 or bottoms out in the 3 mm thread"));
assert(brk_cb_edge >= 2 && brk_m3_boss >= 2 && brk_cb_boss >= -1e-6 + 0,
       str("bracket: material around the face holes < 2 mm (edge ", brk_cb_edge, ", boss ", brk_m3_boss, " / ", brk_cb_boss, ")"));
assert(min(brk_ins_w) >= 2, str("bracket: wall around the guard M3 insert < 2 mm: ", brk_ins_w));
assert(brk_x_in + brk_gus_w <= -gu_ro - 0.5 && brk_x_in <= -gu_ro - 0.5,
       "bracket: block / gusset closer than 0.5 mm to the guard (the guard must come off downward)");
// 2026-10-27: measured sheet-metal plates at the leg (side_pl_*, top_pl_*)
assert(max(brk_x_r, gu_ro, gm_gb_d / 2, gm_can_d / 2, cpl_d / 2) <= side_pl_x - 2,
       str("drive closer than 2 mm to the leg side plate (X ", side_pl_x, "): plate ", brk_x_r, ", guard ", gu_ro, ", motor ", gm_gb_d / 2));
assert(brk_box_top <= -top_pl_t - 2 && brk_fl_y >= rail_ry + top_pl_l + 1, "bracket: block hits the plate above the screws");
assert(top_pl_x1 <= -gu_ro - 2 && top_pl_x1 <= -cpl_d / 2 - 2, "plate above the screws would reach over the coupling / guard (they are only 2 mm below the desktop)");
assert(brk_x_in <= -gm_gb_d / 2 - 2, "bracket: block hits the motor gearbox");
assert(brk_x_out - brk_x_r > -(bed_xy - 10) && brk_top - brk_zb < bed_xy - 10 && mface_y - rail_ry < bed_xy - 10, "bracket does not fit the 220 × 220 bed");
// --- guard checks (ISO 13857: gap ≤ 4 mm with reach ≥ 2 mm, round hole ≤ 6 mm with reach ≥ 5 mm to the rotating part)
gu_slot_top = norm([gu_ri, gu_top - axis_z]) - cpl_d / 2;               // gap at the desktop -> coupling
gu_slot_fr  = norm([gu_ri - cpl_d / 2, cpl_y0 - gu_y0]);                // front gap (at the leg) -> coupling edge
gu_slot_rr  = norm([gu_ri - cpl_d / 2, max(0, gu_y1 - cpl_y1)]);        // rear gap (at the face plate) -> coupling edge
gu_hole_rch = (axis_z - cpl_d / 2) - gu_zi;                              // access hole -> bottom of the coupling
gu_key_z    = (axis_z - cpl_cs_hz + key_eng) - key_l1;                   // plane of the short arm of the 2.5 hex key (long arm up through the hole)
assert(gu_ri - cpl_d / 2 >= 5 - 1e-6 && gu_hole_rch >= 5 - 1e-6, "guard: radial clearance to the coupling < 5 mm");
assert(-gu_top <= 4 && -gu_top >= 1, "guard: gap to the desktop outside 1–4 mm");
assert(gu_y0 - rear_y <= 4 && gu_y0 - rear_y >= 0.5 && brk_fp_y0 - gu_y1 <= 4 && brk_fp_y0 - gu_y1 >= 0.5,
       "guard: gap to the rear face of the leg / to the bracket face plate outside 0.5–4 mm");
assert(gu_y0 <= cpl_y0 - 0.5 && gu_y1 >= cpl_y1 + 0.5 && gu_y0 <= rear_y + 4, "guard does not cover the whole coupling and the exposed part of the hex pin");
assert(gu_slot_top >= 2 && gu_slot_fr >= 2 && gu_slot_rr >= 2, str("guard: reach from the gap to the coupling < 2 mm (", gu_slot_top, " / ", gu_slot_fr, " / ", gu_slot_rr, ")"));
assert(td_encl_d(gu_acc_d) <= 6 && gu_hole_rch >= 5 - 1e-6, "guard: access hole (teardrop) does not fit a 6 mm circle or reach to the hub < 5 mm");
assert(key_s / cos(30) + 0.6 <= gu_acc_d, "guard: 2.5 hex key does not pass through the access hole");
assert(gu_key_z <= gu_lug_z0 - 3 - 5, str("guard: short arm of the 2.5 hex key (Z ", gu_key_z, ") cannot swing below the guard lugs"));
assert(gu_acc_y[0] - gu_acc_d / 2 >= gu_y0 + 1.5 && gu_acc_y[1] + gu_acc_d / 2 <= gu_y1 - 1.5, "guard: access hole too close to the guard edge");
assert(gu_scr_L - gu_lug_t <= ins_m3_l && gu_scr_L - gu_lug_t >= 3, "guard: lug M3 screw does not reach the insert / punches through it");
assert(gu_y1 <= brk_fp_y0 - 0.5 && gu_lug_x[0] >= brk_x_out && brk_ins_xy[0][0] + ins_m3_d / 2 <= brk_x_in - 2, "guard: lug / inserts outside the bracket block");

// ---- front cap (PART "front_cap"): closes the FRONT crank opening in the leg face. Rev I: the hex pin ends 35 mm INSIDE the leg, nothing protrudes at the front ->
// the cap is a plug into the bushing (Ø tun_d) + flange + short grip with 2 tabs for a cable tie (tether, so vibration cannot shake it out).
// Emergency mode: power OFF, cap out, crank from the front (engages crank_free mm of the hex, the hex pin stays in the leg), turn, cap back in, then homing.
cap_open_d   = tun_d; // PLACEHOLDER face opening = inner Ø of the black bushing (the Ø10 crank rod passes through it, ~Ø10.5 from a photo), measure it
cap_plug_l   = 8;     // plug into the bushing
cap_fl_t     = 3;     // flange sits against the leg face
cap_fl_r     = cap_open_d / 2 + 6;   // flange over the bushing (Ø14 from a photo): R 11.25 -> 3.75 mm below the desktop
cap_ro       = 6;     // grip (cylinder) R
cap_len      = cap_fl_t + 9;          // cap length from the leg face outward (12)
cap_tab_l    = 7;     // tab along the axis (from the outer end)
cap_tab_h    = 6;     // radial tab overhang beyond the grip
cap_tab_t    = 4;     // tab thickness (tangential)
cap_tie      = [2.5, 1.1];   // cable tie 2.5 × ~1.1 mm
cap_slot     = [3.2, 1.8];   // cable tie slot: axial × radial (print: horizontal tunnel, 1.8 mm roof)
cap_slot_r   = cap_ro + cap_tab_h / 2;
cap_cone_h   = cap_fl_r - cap_ro;     // 2026-10-27: 45° cone under the flange (prints grip down without supports, previously a 5.25 mm overhang)
function cap_cone_r(y) = cap_ro + (y + cap_fl_t + cap_cone_h);   // cone radius at Y
assert(cap_cone_r(-cap_len + (cap_tab_l + cap_slot[0]) / 2) <= cap_slot_r - cap_slot[1] / 2 - 0.5,
       "cap: cone under the flange covers the cable tie slot");
assert(sock_z - cap_fl_r >= 1, str("cap: flange would hit the desktop (", sock_z - cap_fl_r, " mm)"));
assert(cap_fl_r >= bush_d / 2 + 2 && cap_fl_r <= gb_w / 2 - 1, "cap: flange does not cover the bushing / overhangs the leg face");
assert(cap_plug_l <= hexz[0] - 3, "cap: plug would reach into the hex zone");
assert(cap_slot[0] >= cap_tie[0] + 0.5 && cap_slot[1] >= cap_tie[1] + 0.5, "cap: slot too narrow for a 2.5 mm cable tie");
assert(cap_slot_r - cap_slot[1] / 2 - cap_ro >= 1.2 && cap_ro + cap_tab_h - (cap_slot_r + cap_slot[1] / 2) >= 1.2
       && (cap_tab_l - cap_slot[0]) / 2 >= 1.2, "cap: wall around the cable tie slot < 1.2 mm");
assert(cap_ro + cap_tab_h <= cap_fl_r + 2, "cap: tabs extend beyond the flange");

echo(str("Rev I DRIVE (2026-10-14): 6 mm hex pin CUT LENGTH ", stub_l, " mm (", hex_in, " in the leg + ", stub_gap, " gap + ", hex_in_cpl,
         " in the coupling), in the hex zone ", hexz, " engages ", eng_hex, " mm, free at the front ", crank_free, " mm for the crank, coupling Y ", cpl_y0, "..", cpl_y1,
         ", shaft in the coupling ", sh_in_cpl, " (D flat in the hub ", flat_in_hub, ", in the coupling ", flat_in_cpl, "), to the boss ", boss_gap,
         " mm. MOTOR FACE ", mface_dy, " mm behind the rear face of the leg (Y ", mface_y, "), encoder end Y ", gm_y1, " (", gm_y1 - rear_y, " behind the leg)"));
echo(str("Rev I gaps below the desktop: motor gearbox ", gm_desk, ", can ", can_desk, ", encoder ", enc_desk, ", coupling ", cpl_desk,
         ", face plate and rear part of the bracket block ", -brk_top, ", block above the rail (flange zone) ", -brk_box_top, ", guard ", -gu_top, " mm"));
echo(str("Rev I BRACKET: M8 clamp = stack of ", m8_wn, "× DIN 125-A M8 (Ø", sl_od, " × ", sl_wt, ") = ", sl_stack, " mm of steel in a hole Ø", sl_bore,
         ", clamped plastic ", brk_tc, " mm (0.2 thinner), on top DIN 9021 M8 Ø", m8_w_d, " × ", m8_w_t, " (holds the bracket) -> ideal length 20 + ", brk_m8_add,
         " = ", m8_L0 + brk_m8_add, ", use M8 × ", m8_L_new, " DIN 912 8.8: in the leg ", m8_eng, " mm of full thread (original M8 × 20: ", m8_eng0, " mm, of which ~",
         m8_eng0_thr, " thread + 5 plain shank, rail wall ", rail_t, " PLACEHOLDER, hand test: by hand at least ", m8_hand_min, " mm from the rail face). Face plate ", brk_fp_t, " mm, counterbore Ø", brk_cb_d, " × ", brk_cb_h,
         " -> M3 × ", brk_m3_L, " + washer DIN 9021 M3 Ø", m3_w_d, " (", len(brk_m3_ang), " pcs, grip ", brk_m3_grip, ", engagement ", brk_m3_eng, " in thread ", gm_thr,
         "), holes Ø", brk_m3_hole, " + boss Ø", brk_boss_hole, " = adjustment ±", brk_adj, " mm. Block X ", brk_x_out, "..", brk_x_in, ", Y ", rail_ry, "..", mface_y,
         " (top edge ", brk_box_top, " up to Y ", brk_fl_y, ", then ", brk_top, "), plate up to X ", brk_x_r, " (side plate ", side_pl_x, "). Coupling radial ", brk_cpl_rad, ", axial ",
         brk_cpl_ax, " mm. Tunnel walls [inner, outer, roof, bottom, pocket B, pocket A] ", brk_w_tun, ", tunnel roof in the flange zone ", brk_box_top - (rs_z + brk_tun_d / 2)));
echo(str("Rev I GUARD: U-shell R ", gu_ri, "/", gu_ro, " (clearance to coupling ", gu_ri - cpl_d / 2, "), Y ", gu_y0, "..", gu_y1, " (gap to leg ",
         gu_y0 - rear_y, ", to bracket ", brk_fp_y0 - gu_y1, "), to desktop ", -gu_top, " mm, gaps -> coupling ", gu_slot_top, " / ", gu_slot_fr, " / ", gu_slot_rr,
         " mm. 4 holes Ø", gu_acc_d, " at x = ±", cpl_cs_e, ", Y ", gu_acc_y, " (reach ", gu_hole_rch, "), 2× M3 × ", gu_scr_L,
         " from below into the block inserts (X ", brk_ins_xy[0][0], ", Y ", gu_scr_y, "). 2.5 hex key: long arm up through the hole, short arm at Z ", gu_key_z));
echo(str("Rev I FRONT CAP: plug Ø", cap_open_d - 0.3, " × ", cap_plug_l, " (PLACEHOLDER opening ", cap_open_d, "), flange R ", cap_fl_r,
         " (", sock_z - cap_fl_r, " mm below the desktop), grip R ", cap_ro, ", length ", cap_len, ", 2 tabs for a 2.5 mm cable tie (horizontal)"));
echo("OBSOLETE (Rev I 2026-10-14): the old concept with a Chihai 36GP motor on the FRONT socket (adapter skarsta_mount.stl with PART \"print\" / \"base\", 36GP L-bracket, D19 and the old coupling guard) is OBSOLETE. The STL stays only as an archive and is not drawn in any scene.");

// ============================================================ DRIVE MODELS Rev I (visualization + printable parts)
module ycylx(d, y0, y1, x = 0, z = 0, fn = 48) { translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(d = d, h = y1 - y0, $fn = fn); }
// Chihai GM37 1:150 motor as mounted on the desk: gearbox face Y = mface_y, body +Y, gearbox axis (0, gm_z), shaft on the socket axis
module gm37() {
  color(C_MOTOR) difference() {
    ycylx(gm_gb_d, mface_y, mface_y + gm_gb_l, 0, gm_z, 72);
    for (a = gm_m3_ang) let(p = gm_hole_xz(a)) ycylx(2.5, mface_y - 0.01, mface_y + gm_thr, p[0], p[1], 12);
  }
  color(C_HDR) for (a = gm_rv_ang) let(p = gm_hole_xz(a)) ycylx(5, mface_y - 0.4, mface_y + 0.01, p[0], p[1], 16);   // hatched rings from the drawing
  color(C_CAN) ycylx(gm_can_d, mface_y + gm_gb_l, gm_pcb_y, 0, gm_z, 72);
  color(C_PCB) ycylx(gm_pcb_d, gm_pcb_y, gm_pcb_y + 1.6, 0, gm_z, 64);
  color(C_ENC) ycylx(gm_enc_d, gm_pcb_y + 1.6, gm_y1, 0, gm_z, 64);
  // XH 6pin connector + header at the encoder board edge (PLACEHOLDER position and angle), wires toward the rear
  color(C_JST) translate([gm_conn_c[0], gm_pcb_y - gm_conn[2] / 2 + 0.8, gm_conn_c[1]]) rotate([0, -gm_conn_a, 0])
    translate([-gm_conn[0] / 2, 0, -gm_conn[1] / 2]) cube([gm_conn[0], gm_conn[2], gm_conn[1]]);
  // boss + D-flat shaft (flat on top)
  color(C_MOTOR) ycyl(gm_boss_d, boss_y0, mface_y + 0.01);
  color([0.70, 0.70, 0.72]) difference() {
    ycyl(gm_sh_d, sh_tip_y, boss_y0 + 0.01, 32);
    translate([-5, sh_tip_y - 1, axis_z + gm_sh_flat - gm_sh_d / 2]) cube([10, gm_sh_flat_l + 1, 5]);
  }
}
// hex pin (6 mm, 304 stainless)
module stub_bar() { color(C_HEX) translate([0, stub_y0, axis_z]) rotate([-90, 0, 0]) rotate([0, 0, 30]) hex_prism(sock_hex, stub_l); }
// D25 × L30 coupling: 2 clamping hubs + spider, clamp screws vertical with heads DOWN (under the guard access holes)
module cpl_d25() {
  hl = cpl_hub_l;
  color(C_CPL) difference() {
    union() { ycyl(cpl_d, cpl_y0, cpl_y0 + hl, 64); ycyl(cpl_d, cpl_y1 - hl, cpl_y1, 64); }
    ycyl(7, cpl_y0 - 1, cpl_y0 + hl + 0.1, 24);
    ycyl(6, cpl_y1 - hl - 0.1, cpl_y1 + 1, 24);
    for (y = [cpl_y0, cpl_y1 - hl]) translate([0, y - 0.1, axis_z - 0.5]) cube([cpl_d, hl + 0.2, 1]);   // clamp slit
    for (y = gu_acc_y) translate([cpl_cs_e, y, axis_z - cpl_d]) cylinder(d = 5.8, h = cpl_d / 2 - cpl_cs_hz + 2.6, $fn = 20);   // head counterbore
  }
  color(C_SPIDER) ycyl(cpl_d - 1, cpl_y0 + hl, cpl_y1 - hl, 64);
  color(C_HDR) for (y = gu_acc_y) translate([cpl_cs_e, y, axis_z - cpl_cs_hz]) difference() {
    cylinder(d = 5.4, h = 2.6, $fn = 20);
    translate([0, 0, -0.01]) cylinder(d = 2.9, h = 1.6, $fn = 6);
  }
}
// ---- motor bracket: face plate (x, z) = block + motor section + base of the guard ear, through holes
module brk_fp_2d() {
  difference() {
    union() {
      translate([brk_x_out, brk_zb]) square([brk_x_in - brk_x_out + 0.01, brk_top - brk_zb]);
      hull() {
        translate([brk_x_in - 4, brk_zb]) square([1, brk_top - brk_zb]);
        translate([brk_x_r - 3, brk_top - 3]) circle(r = 3, $fn = 24);
        translate([brk_x_r - 1, brk_zb]) square([1, 1]);
      }
    }
    translate([0, axis_z]) circle(d = brk_boss_hole, $fn = 48);                // M8 tunnels are subtracted by the 3D cylinder only (otherwise a double face in preview)
    for (a = brk_m3_ang) translate(gm_hole_xz(a)) circle(d = brk_m3_hole, $fn = 24);
  }
}
module motor_bracket_body() {
  difference() {
    union() {
      translate([0, mface_y, 0]) rotate([90, 0, 0]) linear_extrude(brk_fp_t) brk_fp_2d();                       // face plate
      translate([0, brk_fl_y + 0.01, 0]) rotate([90, 0, 0]) linear_extrude(brk_fl_y - rail_ry + 0.01)             // block above the rail (flange zone)
        translate([brk_x_out, brk_zb]) square([brk_x_in - brk_x_out, brk_box_top - brk_zb]);
      translate([0, brk_fp_y0 + 0.01, 0]) rotate([90, 0, 0]) linear_extrude(brk_fp_y0 - brk_fl_y + 0.02)         // block behind the flanges (taller)
        translate([brk_x_out, brk_zb]) square([brk_x_in - brk_x_out, brk_top - brk_zb]);
      translate([0, 0, brk_zb]) linear_extrude(brk_top - brk_zb)                                                 // gusset block -> plate
        polygon([[brk_x_in - 0.01, brk_gus_y0], [brk_x_in - 0.01, brk_fp_y0 + 0.01], [brk_x_in + brk_gus_w, brk_fp_y0 + 0.01]]);
    }
    for (x = rs_x) {
      ycylx(sl_bore, rail_ry - 1, rail_ry + brk_tc - 2 * brk_lh + 0.01, x, rs_z, 64);   // hole for the M8 washer stack (clamped section)
      // sacrificial bridges (printed motor face down): 1st layer above the Ø25 tunnel has a slot as wide as the hole, 2nd layer a square, then the round hole
      translate([x, rail_ry + brk_tc + 0.01, rs_z]) rotate([90, 0, 0]) linear_extrude(brk_lh + 0.01)
        intersection() { square([brk_tun_d, sl_bore], center = true); circle(d = brk_tun_d - 0.1, $fn = 64); }
      translate([x, rail_ry + brk_tc - brk_lh + 0.01, rs_z]) rotate([90, 0, 0]) linear_extrude(brk_lh + 0.02) square(sl_bore, center = true);
      ycylx(brk_tun_d, rail_ry + brk_tc, mface_y + 1, x, rs_z, 64);              // tunnel: Ø24 washer, head, hex key from the rear
    }
    translate([brk_pk[0], rail_ry - 1, brk_pk[2]]) cube([brk_pk[1] - brk_pk[0], brk_fp_y0 - rail_ry + 1, brk_pk[3] - brk_pk[2]]);   // pocket
    translate([brk_rec_x, rail_ry - 1, brk_zb - 1]) cube([brk_x_in - brk_rec_x + 1, brk_fr_rec - rail_ry + 1, brk_top - brk_zb + 2]);   // recess at the leg
    for (a = brk_m3_ang) let(p = gm_hole_xz(a)) ycylx(brk_cb_d, brk_fp_y0 - 0.01, brk_fp_y0 + brk_cb_h, p[0], p[1], 32);   // M3 counterbores
    for (p = brk_ins_xy) translate([p[0], p[1], brk_zb - 0.01]) cylinder(d = ins_m3_d, h = ins_m3_l + brk_ins_xtra, $fn = 24);      // guard M3 inserts
    translate([brk_x_out - 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(brk_x_in - brk_x_out + 2)                                  // chamfer at the plate above the screws
      polygon([[rail_ry - 1, brk_box_top - brk_ch - 1], [rail_ry - 1, brk_box_top + 1], [rail_ry + brk_ch + 1, brk_box_top + 1]]);
  }
}
// purchased bracket parts: tubes, washers and new M8 screws (e > 0: exploded rearward behind the bracket)
module brk_hw(e = 0) {
  ob = 3.6 * e;
  os = e > 0 ? ob + mface_dy + 12 : 0;  ow = e > 0 ? os + 18 : 0;  oh = e > 0 ? ow + brk_m8_L + 8 : 0;
  for (x = rs_x) {
    for (k = [0 : m8_wn - 1])                                                       // DIN 125-A M8 washer stack
      color(k % 2 == 0 ? C_SLEEVE : C_NUT) translate([x, rail_ry + os + k * sl_wt, rs_z]) rotate([-90, 0, 0]) difference() {
        cylinder(d = sl_od, h = sl_wt, $fn = 40); translate([0, 0, -1]) cylinder(d = sl_id, h = sl_wt + 2, $fn = 24); }
    color(C_NUT) translate([x, rail_ry + sl_stack + ow, rs_z]) rotate([-90, 0, 0]) difference() {     // DIN 9021 M8 Ø24
      cylinder(d = m8_w_d, h = m8_w_t, $fn = 48); translate([0, 0, -1]) cylinder(d = 8.4, h = 4, $fn = 24); }
    color(C_SCREW) translate([x, rail_ry + sl_stack + m8_w_t + oh, rs_z]) rotate([-90, 0, 0]) {       // M8 × 30
      difference() { cylinder(d = m8_hd, h = m8_hh, $fn = 40); translate([0, 0, m8_hh - 4]) cylinder(d = 6 / cos(30), h = 5, $fn = 6); }
      translate([0, 0, -(brk_m8_L - m8_under_k)]) cylinder(d = 7.8, h = brk_m8_L - m8_under_k + 0.01, $fn = 24);
    }
  }
}
// motor face M3 screws + washers in the counterbores (e: exploded forward in front of the face plate)
module brk_m3_hw(e = 0) {
  for (a = brk_m3_ang) let(p = gm_hole_xz(a)) translate([p[0], brk_fp_y0 + brk_cb_h - e * 1.2, p[1]]) rotate([90, 0, 0]) {
    color(C_NUT) difference() { cylinder(d = m3_w_d, h = m3_w_t, $fn = 24); translate([0, 0, -1]) cylinder(d = 3.2, h = 3, $fn = 12); }
    color(C_SCREW) translate([0, 0, m3_w_t]) difference() { cylinder(d = 5.5, h = 3, $fn = 24); translate([0, 0, 1.5]) cylinder(d = 2.5 / cos(30), h = 2, $fn = 6); }
    color(C_SCREW) translate([0, 0, -brk_m3_grip - brk_m3_eng + m3_w_t]) cylinder(d = 2.9, h = brk_m3_L, $fn = 12);
  }
}
// ---- coupling guard: U profile (x, z) and rear lugs
module gu_profile_2d() {
  difference() {
    hull() {
      for (s = [-1, 1]) translate([s * (gu_ro - 3), gu_zo + 3]) circle(r = 3, $fn = 24);
      translate([-gu_ro, gu_top - 1]) square([2 * gu_ro, 1]);
    }
    translate([-gu_ri, gu_zi]) square([2 * gu_ri, gu_top - gu_zi + 1]);
  }
}
module gu_lug_2d() {
  for (s = [-1]) {                                  // 2026-10-27: left only (leg side plate on the right)
    xo = gu_lug_x[0];
    translate([s < 0 ? -gu_ro : gu_ri, gu_lug_z0]) square([gu_t, gu_zo + 3 - gu_lug_z0]);          // web down (within the guard footprint)
    translate([min(xo, s * gu_ri), gu_lug_z0]) square([abs(xo - s * gu_ri), gu_lug_t]);            // lug under the bracket block / ear
  }
}
module guard_body() {
  difference() {
    union() {
      translate([0, gu_y1, 0]) rotate([90, 0, 0]) linear_extrude(gu_y1 - gu_y0) gu_profile_2d();
      translate([0, gu_y1, 0]) rotate([90, 0, 0]) linear_extrude(gu_y1 - gu_lug_y0) gu_lug_2d();
    }
    for (x = [-cpl_cs_e, cpl_cs_e], y = gu_acc_y) translate([x, y, gu_zo - 1]) linear_extrude(gu_t + 2) mirror([0, 1]) teardrop_2d(gu_acc_d);   // access holes (teardrop, tip toward the leg = up when printing)
    for (p = brk_ins_xy) translate([p[0], p[1], gu_lug_z0 - 1]) linear_extrude(gu_lug_t + 2) mirror([0, 1]) teardrop_2d(m3_d, fn = 20);   // lug M3 holes (teardrop)
  }
}
module guard_hw(e = 0) {
  color(C_SCREW) for (p = brk_ins_xy) translate([p[0], p[1], gu_lug_z0 - e]) {
    translate([0, 0, -3]) difference() { cylinder(d = 5.5, h = 3, $fn = 24); translate([0, 0, -0.01]) cylinder(d = 2.5 / cos(30), h = 1.5, $fn = 6); }
    cylinder(d = 2.9, h = gu_scr_L, $fn = 12);
  }
}
module brk_inserts() {                        // M3 heat-set inserts for the guard (in the bracket)
  color(C_BRASS) for (p = brk_ins_xy) translate([p[0], p[1], brk_zb]) difference() {
    cylinder(d = ins_m3_d, h = ins_m3_l, $fn = 20); translate([0, 0, -1]) cylinder(d = 3, h = ins_m3_l + 2, $fn = 12); }
}
module coupling_guard_installed(ghost = false) { color(C_GUARD, ghost ? 0.3 : 1) guard_body(); }

// ---- FIT TEMPLATE (PART "bracket_template", ~15 min print): flat 1 mm strip slipped over the 2 heads of the REAR M8 screws
// (Ø13.6 holes at the model positions, heads protrude 8.5 mm) with a Ø7.4 hole on the model socket axis. Push a 6 mm hex key through it into the socket:
// if it goes in freely, the screw positions in the model are right. If not: 4 windows 1.5 mm (up, down, left, right) with a 1 mm scale ->
// the tunnel edge (Ø10.5, PLACEHOLDER) should be at mark 5 everywhere, the offset reads directly. No lettering and no bridge over the rail bead.
tpl_t      = 1;           // 2026-10-14: 1 mm is enough (as requested), just a check strip
tpl_hole   = 13.6;      // holes over the Ø13 M8 heads
tpl_c_d    = 7.4;       // center hole for the 6 hex key: 6.93 mm across corners, + clearance and MINI over-extrusion (~0.2) -> 7.4
tpl_slot   = [1.5, 9];  // windows: width × length from center (ticks 4–9 mm, long one at 5)
tpl_tick   = [0.45, 0.4];   // scale tick: width × depth (1 mm plate)
tpl_z      = [-29, -4];     // 2026-10-14 simplified (as requested): just a strip over both screws and the axis, no lettering and no bridge over the bead
tpl_x      = [rs_x[1] - tpl_hole / 2 - 3, tpl_slot[1] + 2];
assert(tpl_hole >= m8_hd + 0.5 && tpl_t <= m8_hh - 3, "template: hole does not clear the M8 head / plate is thicker than the heads");
assert(tpl_z[1] <= fl_top_in - 0.5 && tpl_z[0] >= fl_bot_in + 0.5 && -tpl_z[1] >= 1, "template: does not fit between the rail flanges / below the desktop");
assert(axis_z + tpl_slot[1] <= tpl_z[1] - 1.5 && axis_z - tpl_slot[1] >= tpl_z[0] + 1.5, "template: window cuts through the edge");
assert(rs_z - tpl_hole / 2 >= tpl_z[0] + 1.5 && rs_z + tpl_hole / 2 <= tpl_z[1] - 1.5, "template: M8 head hole cuts through the edge");
module tpl_2d() {                                        // outline in (X, Z): one rounded strip
  difference() {
    offset(r = 3, $fn = 24) offset(delta = -3) translate([tpl_x[0], tpl_z[0]]) square([tpl_x[1] - tpl_x[0], tpl_z[1] - tpl_z[0]]);
    for (x = rs_x) translate([x, rs_z]) circle(d = tpl_hole, $fn = 48);
    translate([0, axis_z]) circle(d = tpl_c_d, $fn = 40);
    for (a = [0, 90, 180, 270]) translate([0, axis_z]) rotate(a) translate([0, -tpl_slot[0] / 2]) square([tpl_slot[1], tpl_slot[0]]);
  }
}
module tpl_marks_2d() {                                  // only ticks every 1 mm along the windows (long at 5 and 10), no lettering
  translate([0, axis_z]) for (a = [0, 90, 180, 270]) rotate(a) for (d = [4 : tpl_slot[1]])
    translate([d - tpl_tick[0] / 2, tpl_slot[0] / 2 + 0.6]) square([tpl_tick[0], d % 5 == 0 ? 3 : 1.6]);
}
module bracket_template_body() {                          // as mounted on the desk: seating face Y = rear_y (rail face / leg face), plate toward +Y
  difference() {
    translate([0, rear_y + tpl_t, 0]) rotate([90, 0, 0]) linear_extrude(tpl_t) tpl_2d();
    translate([0, rear_y + tpl_t - tpl_tick[1], 0]) rotate([-90, 0, 0]) mirror([0, 1, 0]) linear_extrude(tpl_tick[1] + 1) tpl_marks_2d();
  }
}
module print_bracket_template() { translate([0, 0, -rear_y]) rotate([90, 0, 0]) bracket_template_body(); }   // seating face down
// check on the desk: template over the original rear screws, 6 mm hex key through the hole into the socket (no bracket or motor)
module template_view() {
  drive_desk();
  ikea_leg(60, C_STEEL, -175, true);
  color(C_PLATE) bracket_template_body();
  color(C_HDR) {
    translate([0, rear_y - 22, axis_z]) rotate([-90, 0, 0]) rotate([0, 0, 30]) hex_prism(6, 110);    // long arm of the 6 hex key
    translate([-3.46, rear_y + 82, axis_z - 30]) cube([6.93, 6, 30 + 3]);                              // short arm down
  }
}
echo(str("Rev I TEMPLATE bracket_template: plate ", tpl_t, " mm, holes Ø", tpl_hole, " at X ", rs_x, " Z ", rs_z, ", center hole Ø", tpl_c_d, " on the socket axis, 4 windows ",
         tpl_slot, " with a 1 mm scale (tunnel edge Ø", tun_d, " should be at mark 5)"));
// whole drive as mounted on the desk (e > 0: exploded along the axis, guard down)
module drive_unit(guard = true, e = 0, gghost = false, bghost = false) {
  translate([0, 1.0 * e, 0]) stub_bar();
  translate([0, 2.0 * e, 0]) cpl_d25();
  translate([0, 3.6 * e, 0]) { if (!bghost) color(C_PRINT) motor_bracket_body(); brk_m3_hw(e); brk_inserts(); }
  translate([0, 5.0 * e, 0]) gm37();
  brk_hw(e);
  if (guard) translate([0, 2.0 * e, -1.6 * e]) guard_hw(0.8 * e);
  if (bghost) translate([0, 3.6 * e, 0]) color(C_PRINT, 0.45) motor_bracket_body();   // transparent parts last
  if (guard) translate([0, 2.0 * e, -1.6 * e]) coupling_guard_installed(gghost);
}

// ---- front cap (plug into the bushing, flange, grip, 2 cable tie tabs)
module cap_cyl(r, y0, y1, fn = 64) { translate([0, y0, 0]) rotate([-90, 0, 0]) cylinder(r = r, h = y1 - y0, $fn = fn); }
module front_cap_body() {                     // local: Y = 0 leg face, -Y outward (toward the user), axis X = Z = 0
  difference() {
    union() {
      cap_cyl(cap_open_d / 2 - 0.15, 0, cap_plug_l - 1);                                                      // plug
      translate([0, cap_plug_l - 1, 0]) rotate([-90, 0, 0]) cylinder(r1 = cap_open_d / 2 - 0.15, r2 = cap_open_d / 2 - 1, h = 1, $fn = 48);
      for (a = [0, 120, 240]) rotate([0, a, 0]) translate([cap_open_d / 2 - 0.45, 1, -0.6]) cube([0.75, cap_plug_l - 3, 1.2]);   // 3 crush ribs
      cap_cyl(cap_fl_r, -cap_fl_t, 0);                                                                         // flange
      cap_cyl(cap_ro, -cap_len, -cap_fl_t + 0.01);                                                             // grip
      translate([0, -cap_fl_t - cap_cone_h, 0]) rotate([-90, 0, 0]) cylinder(r1 = cap_ro, r2 = cap_fl_r, h = cap_cone_h + 0.01, $fn = 64);   // 45° cone under the flange
      for (a = [0, 180]) rotate([0, a, 0]) translate([cap_ro - 1, -cap_len, -cap_tab_t / 2]) cube([cap_tab_h + 1, cap_tab_l, cap_tab_t]);   // 2 tabs
    }
    for (a = [90, 270]) rotate([0, a, 0]) translate([cap_fl_r - 3.5, -cap_fl_t - cap_cone_h - 0.01, -3]) cube([4, 1.6 + cap_cone_h, 6]);   // 2 coin slots (also through the cone, so they are reachable from outside)
    for (a = [0, 180]) rotate([0, a, 0])                                                                   // cable tie slot
      translate([cap_slot_r - cap_slot[1] / 2, -cap_len + (cap_tab_l - cap_slot[0]) / 2, -cap_tab_t / 2 - 1]) cube([cap_slot[1], cap_slot[0], cap_tab_t + 2]);
  }
}
module front_cap_installed(ghost = false) { translate([0, 0, axis_z]) color(C_PRINT, ghost ? 0.3 : 1) front_cap_body(); }   // tabs horizontal
module print_front_cap() { translate([0, 0, cap_len]) rotate([90, 0, 0]) front_cap_body(); }   // grip down, axis vertical

// ---- cap for a PG7 / MGS-12 cable gland (PART "gland_cap"), replacement for a lost one. The PG7 cap also fits the MGS-12 (tested 2026-11-20).
// MEASURED 2026-11-22: body thread Ø 11.5, 4 turns = 6.7 mm (pitch 1.675 -> between 1.5 and 1.75, both variants are printed),
// cable hole Ø 8, height 14, hex 15.4. Thread length and inner cone were an estimate (MGS-12 drawing: L2 = 12.1), the printed cap fits (2026-11-23).
gc_thr_d   = 11.7;   // outer thread Ø on the body (finger side), MEASURED 2026-11-22 a second time across the crests (first reading 11.5)
gc_pitch   = 1.75;   // pitch. TESTED 2026-11-23: the 1.75 ring (3 grooves) fits exactly. Marking: 1.25 = 1 groove on the side, 1.5 = 2, 1.75 = 3
gc_clear   = 0.7;    // clearance on the thread major diameter
gc_flank   = 0.7;    // outward offset of the thread flanks (radial), clearance normal to the flank is half of it. Tests 1 and 2 had no flank clearance and would not go on.
gc_nut_min = 10.7;   // smallest Ø across the crests in the cap, original MEASURED 2026-11-23 Ø 10.3
gc_h       = 14;     // cap height
gc_af      = 15.4;   // hex across flats
gc_hole    = 8;      // cable hole
gc_thr_len = 7.5;    // thread length in the cap. TESTED 2026-11-23: the cap seats almost onto the body, just right
gc_top     = 1.5;    // end wall thickness around the hole
// threaded solid to subtract: the cross-section has an angle-dependent radius (60° profile, clipped to minor and major Ø), the twist makes the helix
module gc_thread_cut(d_maj, p, len) {
  n = 96;
  r_at = function(a) min(d_maj / 2, max(gc_nut_min / 2, gc_thr_d / 2 + 0.108 * p + gc_flank - 0.866 * p * abs(a - 180) / 180));
  linear_extrude(height = len, twist = -360 * len / p, slices = ceil(len / p * n), convexity = 10)   // negative twist = right-hand thread (verified)
    polygon([for (i = [0 : n - 1]) let (a = i * 360 / n) [r_at(a) * cos(a), r_at(a) * sin(a)]]);
}
module gland_cap_body(p = gc_pitch) {         // open end (toward the gland body) at z = 0, end face with the hole at z = gc_h
  d_maj = gc_thr_d + gc_clear;
  d_min = max(gc_nut_min, gc_thr_d + 2 * (0.108 * p + gc_flank - 0.866 * p));
  rc = gc_af / 2 / cos(30);                   // radius across corners
  marks = (p > 1.6) ? 3 : (p > 1.4) ? 2 : 1;
  difference() {
    intersection() {
      cylinder(d = gc_af / cos(30), h = gc_h, $fn = 6);
      hull() {                                // rounded top, chamfered bottom edge
        translate([0, 0, 0.6]) cylinder(r = rc, h = 8.4, $fn = 96);
        cylinder(r = rc - 0.6, h = 0.1, $fn = 96);
        translate([0, 0, gc_h - 0.1]) cylinder(d = gc_hole + 4.4, h = 0.1, $fn = 96);
      }
    }
    translate([0, 0, -0.01]) gc_thread_cut(d_maj, p, gc_thr_len + 0.01);
    translate([0, 0, -0.01]) cylinder(d1 = d_maj + 0.8, d2 = d_min, h = 1.0, $fn = 96);                    // thread lead-in
    translate([0, 0, gc_thr_len - 0.01]) cylinder(d1 = d_min, d2 = gc_hole, h = gc_h - gc_top - gc_thr_len + 0.02, $fn = 96);   // cone squeezes the fingers
    translate([0, 0, gc_h - gc_top - 0.01]) cylinder(d = gc_hole, h = gc_top + 0.02, $fn = 96);
    for (i = [0 : marks - 1])                                                                              // variant mark: vertical grooves on one hex flat
      translate([(i - (marks - 1) / 2) * 2.6 - 0.6, gc_af / 2 - 0.5, -0.01]) cube([1.2, 1, 9.5]);
  }
}
// test ring: thread only (5 mm tall, lead-in on both sides), same side grooves as the cap
module gland_cap_test(p = gc_pitch, h = 5) {
  d_maj = gc_thr_d + gc_clear;
  d_min = max(gc_nut_min, gc_thr_d + 2 * (0.108 * p + gc_flank - 0.866 * p));
  marks = (p > 1.6) ? 3 : (p > 1.4) ? 2 : 1;
  difference() {
    cylinder(d = gc_af / cos(30), h = h, $fn = 6);
    translate([0, 0, -0.01]) gc_thread_cut(d_maj, p, h + 0.02);
    translate([0, 0, -0.01]) cylinder(d1 = d_maj + 0.8, d2 = d_min, h = 1.0, $fn = 96);
    translate([0, 0, h - 0.99]) cylinder(d1 = d_min, d2 = d_maj + 0.8, h = 1.0, $fn = 96);
    for (i = [0 : marks - 1])
      translate([(i - (marks - 1) / 2) * 2.6 - 0.6, -gc_af / 2 - 0.5, -0.01]) cube([1.2, 1, h + 0.02]);
  }
}
module print_gland_cap(p = gc_pitch) { translate([0, 0, gc_h]) rotate([180, 0, 0]) gland_cap_body(p); }   // hole face on the bed, no supports

// ---- print orientations (PETG): bracket on its rear face (= motor face seating surface) on the bed, layers in the plane of the motor torque,
// guard on its rear end on the bed (U profile grows upward, lugs away from the bed), both without supports
module print_motor_bracket() { translate([-(brk_x_out + brk_x_r) / 2, -(brk_zb + brk_top) / 2, mface_y]) rotate([-90, 0, 0]) motor_bracket_body(); }
module print_coupling_guard() { translate([0, -(gu_lug_z0 + gu_top) / 2, gu_y1]) rotate([-90, 0, 0]) guard_body(); }

// ---- leg (leg head = IKEA gearbox) with the socket tunnel, hex zone and bushings
module ikea_gearbox(ghost = false) {
  color(C_IKEA, ghost ? 0.3 : 1) difference() {
    translate([-gb_w / 2, 0, -gb_h]) cube([gb_w, gb_d, gb_h]);
    ycylx(tun_d, -0.1, hexz[0] + 0.01, 0, axis_z, 32);
    translate([0, hexz[0], axis_z]) rotate([-90, 0, 0]) rotate([0, 0, 30]) hex_prism(hexz_af, hexz[1] - hexz[0]);
    ycylx(tun_d, hexz[1] - 0.01, gb_d + 0.1, 0, axis_z, 32);
  }
  color(C_HDR, ghost ? 0.4 : 1) for (y = [-1, gb_d]) translate([0, y, axis_z]) rotate([-90, 0, 0]) difference() {   // black bushings (PLACEHOLDER at the rear)
    cylinder(d = bush_d, h = 1, $fn = 32); translate([0, 0, -1]) cylinder(d = tun_d, h = 3, $fn = 32); }
}
// frame rail C-channel along X: y_face = outer wall face (leg face plane, M8 heads sit on it), out = +1 face points +Y (rear) / -1 (front)
module c_rail(y_face, out, x0, xs) {          // xs = M8 screw axes of this rail
  yi  = y_face - out * rail_t;
  ya  = rail_fl_dir < 0 ? y_face : yi;
  yb  = rail_fl_dir < 0 ? y_face - out * rail_fl : yi + out * rail_fl;
  color(C_STEEL) difference() {
    union() {
      translate([x0, min(y_face, yi), -rail_h]) cube([rail_x1 - x0, rail_t, rail_h]);
      for (z = [-rail_t, -rail_h]) translate([x0, min(ya, yb), z]) cube([rail_x1 - x0, abs(yb - ya), rail_t]);
      // bead at the rail end (PLACEHOLDER from a photo), protrudes in front of the wall face
      translate([(rail_bead[0] + rail_bead[1]) / 2, y_face, -rail_h]) intersection() {
        scale([(rail_bead[1] - rail_bead[0]) / 2, rail_bead[2], 1]) cylinder(r = 1, h = rail_h, $fn = 32);
        translate([-20, out > 0 ? 0 : -20, -1]) cube([40, 20, rail_h + 2]);
      }
    }
    for (x = xs) translate([x, y_face, rs_z]) rotate([90, 0, 0]) cylinder(d = 8.5, h = 10, center = true, $fn = 24);
  }
}
module m8_head_at(x, y_seat, out) {           // original M8 DIN 912 screw (head on the rail face)
  color(C_SCREW) translate([x, y_seat, rs_z]) rotate([out > 0 ? -90 : 90, 0, 0]) difference() {
    cylinder(d = m8_hd, h = m8_hh, $fn = 40); translate([0, 0, m8_hh - 4]) cylinder(d = 6 / cos(30), h = 5, $fn = 6); }
}
// leg head + top of the outer tube + cross shaft + front and rear rail (rear_old = original rear rail screws, no drive)
module ikea_leg(tube_l = 110, tube_col = C_STEEL, rail_x0 = desk_x0, rear_old = false, gghost = false, with_gb = true) {
  if (with_gb) ikea_gearbox(gghost);
  color(tube_col) translate([-leg_w / 2, (gb_d - leg_d) / 2, -gb_h - tube_l]) cube([leg_w, leg_d, tube_l]);   // outer leg tube
  color(C_STEEL) translate([-gb_w / 2 - 60, gb_d / 2, -xshaft_z]) rotate([0, 90, 0]) hex_prism(12, 60);        // cross shaft (to the left leg, -X)
  c_rail(rail_in, -1, rail_x0, rsf_x);                                                                                // front rail
  c_rail(rail_ry, 1, rail_x0, rs_x);                                                                             // rear rail
  for (x = rsf_x) m8_head_at(x, rail_in, -1);
  if (rear_old) for (x = rs_x) m8_head_at(x, rail_ry, 1);
}

// ============================================================ DRIVE SCENES (PART assembly / exploded / drive_side / guard_view)
show_guard = true;     // coupling guard in the leg / full / under_layout assemblies
gv_cap     = true;     // PART guard_view: emergency mode with the front crank shown below
gv_ghost   = true;     // PART guard_view: transparent guard (false = opaque, detail from below with the access holes)
dv_detail  = false;    // PART drive_side: detail of the top part only (gaps below the desktop)
dv_ghost   = false;    // PART assembly: transparent bracket and guard (tubes, M8 screws, coupling and hex pin visible)
C_DIM      = [0.10, 0.28, 0.62];   // dimensions and labels (dark blue, red only for errors)
dv_rx      = 106;      // camera the labels turn toward (must match the render camera)
dv_rz      = 125;
dv_lbl     = false;    // PART assembly / exploded: part labels
function dv_r(v) = let(a = dv_rx, b = dv_rz, r = [v[0], v[1] * cos(a) - v[2] * sin(a), v[1] * sin(a) + v[2] * cos(a)])
  [r[0] * cos(b) - r[1] * sin(b), r[0] * sin(b) + r[1] * cos(b), r[2]];
// label facing the camera: p = point on the part, uv = on-screen label offset (mm), text left / right of the leader end
module lbl3(p, uv, s, sz = 4.5) {
  q = p + uv[0] * dv_r([1, 0, 0]) + uv[1] * dv_r([0, 1, 0]) + 160 * dv_r([0, 0, 1]);
  color(C_DIM) hull() { translate(p) sphere(d = 0.9, $fn = 8); translate(q) sphere(d = 0.9, $fn = 8); }
  color(C_DIM) translate(p) sphere(d = 2.2, $fn = 12);
  color(C_DIM) translate(q) rotate([dv_rx, 0, dv_rz]) translate([uv[0] >= 0 ? 1.5 : -1.5, 0, 0])
    linear_extrude(0.3) text(s, size = sz, font = pn_font, halign = uv[0] >= 0 ? "left" : "right", valign = "center");
}
module drive_labels(e = 0) {
  x = e > 0;                                  // the exploded view has different label offsets
  lbl3(x ? [rs_x[0] - 30, rail_ry, -40] : [-150, rail_ry, -38], x ? [40, -90] : [42, -14], "rear frame rail", 4);
  lbl3([rs_x[0], rail_ry + sl_stack + m8_w_t + 4 + (x ? 3.6 * e + mface_dy + 30 + brk_m8_L + 8 : 0), rs_z], x ? [-25, 45] : [45, -6],
       x ? "M8 × 30 + Ø24 washer + 6 M8 washers (2×)" : "2× M8 × 30 on a stack of 6 M8 washers", 4);
  lbl3([-90, mface_y + 3.6 * e, brk_zb + 6], x ? [-20, -45] : [35, -46], "motor bracket (PETG)", 4);
  lbl3(x ? [gu_ro, 85 + 2 * e, -26 - 1.6 * e] : [gu_ro, 80, -30], x ? [10, -55] : [22, -80], "coupling guard (2× M3 from below)", 4);
  lbl3([0, cpl_y0 + 12 + 2 * e, axis_z + cpl_d / 2], x ? [-10, 40] : [-8, 60], "coupling D25 × L30", 4);
  lbl3(x ? [0, rear_y + 1 + e, axis_z + 3] : [3, rear_y + 1.5, axis_z], x ? [-55, 30] : [-45, 50], str("hex pin 6 mm × ", stub_l), 4);
  lbl3([gm_gb_d / 2 - 2, mface_y + 60 + 5 * e, gm_z + 12], [20, 30], "motor GM37 1:150", 4);
  lbl3([gb_w / 2, 20, -45], x ? [5, -80] : [-20, 18], "leg head (IKEA gearbox)", 4);
}
module drive_desk(a = 0.45) { color(C_DESK, a) translate([-175, -40, 0]) cube([235, 300, top_t]); }
module drive_scene(e = 0, gghost = false, guard = true, bghost = false) {
  drive_desk();
  ikea_leg(60, C_STEEL, -175);
  translate([0, -2.2 * e, 0]) front_cap_installed();
  drive_unit(guard, e, gghost, bghost);
  leg_plates();                                 // transparent, drawn last
}
// 2026-10-27 measured plates that were missing in CAD: leg head side plate (+X, full depth) and the plate above the rear screws below the desktop
// side plate: profile in the YZ plane (full height at the leg head, tapering toward the desktop edges), 3 thick in X (PLACEHOLDER)
module side_plate() {
  translate([side_pl_x, 0, 0]) rotate([90, 0, 90]) linear_extrude(3)
    polygon([[desk_front_y, 0], [desk_back_y, 0], [desk_back_y, -side_pl_h_end], [side_pl_full[1], -side_pl_h],
             [side_pl_full[0], -side_pl_h], [desk_front_y, -side_pl_h_end]]);
}
module leg_plates(a = 0.25) {
  color(C_STEEL, a) intersection() { side_plate(); translate([side_pl_x - 1, -40, -side_pl_h - 1]) cube([5, 300, side_pl_h + 2]); }
  color(C_STEEL, a) translate([-175, rail_ry, -top_pl_t]) cube([top_pl_x1 + 175, top_pl_l, top_pl_t]);
}
// labels in the YZ plane (readable from +X), dimension = vertical line from the desktop to the part
module sv_text(y, z, s, sz = 4.2, ha = "left", col = C_DIM, x = 75) {
  color(col) translate([x, y, z]) rotate([90, 0, 90]) linear_extrude(0.4) text(s, size = sz, font = pn_font, halign = ha, valign = "center");
}
module sv_seg(a, b, d = 0.7, col = C_DIM, x = 75) { color(col) hull() { translate([x, a[0], a[1]]) sphere(d = d, $fn = 8); translate([x, b[0], b[1]]) sphere(d = d, $fn = 8); } }
module sv_dim(y, z1, label, ty, tz, sz = 3.6) {             // dimension from the desktop underside (Z 0) down to the part at Z z1 + leader to the label
  sv_seg([y, 0], [y, z1], 0.5);
  sv_seg([y - 1.6, 0], [y + 1.6, 0], 0.5);  sv_seg([y - 1.6, z1], [y + 1.6, z1], 0.5);
  sv_seg([y, z1 / 2], [ty - 0.8, tz], 0.35);
  sv_text(ty, tz, label, sz);
}
function cz(x) = str(x);   // number as a label
// side view from +X (+Y to the right): transparent leg head and guard -> hex pin in the tunnel, hex zone, coupling visible, dimensions below the desktop
module drive_side() {
  zd = dv_detail;
  drive_desk(1);
  ikea_leg(zd ? 60 : 12, C_STEEL, -175, false, false, false);
  drive_unit(false);
  front_cap_installed();
  coupling_guard_installed(true);  guard_hw();                 // transparent parts last (otherwise they hide what is behind them)
  ikea_gearbox(true);
  if (!zd) {
    sv_text(-28, 30, "desktop 22.5 mm (underside = 0)", 4);
    sv_text(-2, -104, "front face", 3, "center");
    sv_text(rear_y, -104, "rear face", 3, "center");
    sv_seg([0, -100], [0, -78], 0.35);  sv_seg([rear_y, -100], [rear_y, -78], 0.35);
    rows = [[hexz[0], hexz[1], -78, str("pinion hex engages only ", hexz[0], "–", hexz[1], " mm from the face")],
            [hexz[0], stub_y0, -84, str("free for the crank from the front ", crank_free, " mm")],
            [stub_y0, stub_y1, -90, str("hex pin 6 mm, cut ", stub_l, " mm = ", hex_in, " in the leg + ", stub_gap, " + ", hex_in_cpl, " in the coupling")],
            [rear_y, mface_y, -96, str("motor face ", mface_dy, " mm behind the rear face of the leg")]];
    for (r = rows) {
      sv_seg([r[0], r[2]], [r[1], r[2]], 0.5);  for (y = [r[0], r[1]]) sv_seg([y, r[2] + 1.6], [y, r[2] - 1.6], 0.5);
      sv_text(mface_y + 6, r[2], r[3], 3.2);
      sv_seg([r[1] + 1, r[2]], [mface_y + 5, r[2]], 0.15);
    }
    sv_text(mface_y + 26, -50, "motor GM37 1:150, shaft 7 mm above the gearbox axis", 3.2);
    sv_text(-28, -40, "gaps below the desktop: see detail", 3);
  } else {
    dims = [[gu_y0 + 1.5,   gu_top,    str("guard ", cz(-gu_top), " mm"),             60, 6],
            [cpl_y0 + 7,   -cpl_desk, str("coupling ", cz(cpl_desk), " mm"),         84, 11],
            [brk_fp_y0 + 4, brk_top,   str("bracket ", cz(-brk_top), " mm"),          100, 5],
            [mface_y + 14, -gm_desk,   str("gearbox ", cz(gm_desk), " mm"),          121, 11]];
    for (d = dims) {
      sv_seg([d[0], 0], [d[0], d[1]], 0.25);  sv_seg([d[0] - 1, d[1]], [d[0] + 1, d[1]], 0.25);  sv_seg([d[0] - 1, 0], [d[0] + 1, 0], 0.25);
      lx = d[3] < d[0] ? d[3] + 0.6 + len(d[2]) * 1.15 : d[3] - 0.6;
      sv_seg([d[0], 0.3], [lx, d[4] - 0.2], 0.16);
      sv_text(d[3], d[4], d[2], 2.0);
    }
    sv_text(60, 18, "gaps below the desktop underside", 2.2);
  }
}
// transparent guard (clamp screws under the holes) + emergency mode below: cap off, crank from the front into the free part of the hex, hex pin stays
module guard_view() {
  drive_desk();
  ikea_leg(60, C_STEEL, -175);
  drive_unit(true, 0, gv_ghost);
  if (gv_cap) translate([0, 0, -110]) {
    color(C_DESK, 0.3) translate([-175, -160, 0]) cube([235, 420, top_t]);
    ikea_leg(60, C_STEEL, -175, false, false, false);
    drive_unit(false);
    color(C_STEEL) ycyl(10, -150, hexz[0] - 3, 32);                                             // Ø10 crank rod (grooved)
    color(C_LEVER) translate([0, hexz[0] - 3, axis_z]) rotate([-90, 0, 0]) rotate([0, 0, 30])
      hex_prism(sock_hex, stub_y0 - 0.5 - (hexz[0] - 3));                                       // crank hex in the free front part of the zone, up to the hex pin
    ikea_gearbox(true);                                                                         // transparent, drawn last
  }
}
// 2026-11-13: box LID DOWN, screwed by its bottom to the desktop underside (4 wood screws through the corner recesses, 3.5 × 16 since 2026-11-23), check
module box_hung() {
  color(C_DESK, 0.35) translate([box_x0 - 60, box_y0 - 40, 0]) cube([box_w + 120, box_d + 80, top_t]);
  place_box() enclosure(lid = true);
}

// ============================================================ HELPERS
module hex_prism(af, h) { cylinder(d = af / cos(30), h = h, $fn = 6); }
module ycyl(d, y0, y1, fn = 48) {           // cylinder along Y on the socket axis
  translate([0, y0, axis_z]) rotate([-90, 0, 0]) cylinder(d = d, h = y1 - y0, $fn = fn);
}
module slot2d(len, w) { hull() { circle(d = w); translate([0, len]) circle(d = w); } }

// ============================================================ PRINTED ADAPTER - OBSOLETE (Rev I 2026-10-14)
// OBSOLETE: the concept "36GP motor on the front socket, sliding adapter below the desktop" is no longer valid (socket axis only 15 mm below the desktop).
// The module stays only for the skarsta_mount.stl archive (PART "print" / "base", frozen dimensions). DO NOT PRINT. New part: motor_bracket.
// Plate screwed to the desktop underside with 4 wood screws (slots +-3 mm in X).
// The L-bracket foot slides in from the rear between the rails (rails = reaction torque),
// 2 M4 screws with nuts in a T-slot -> slide back by `slide` and full removal
// of the motor when you want to turn the crank. Front end stop = repeatable working position.
module mount_base() {
  difference() {
    union() {
      // main block
      translate([-(lip_in + lip_w), base_y0, -base_t]) cube([2 * (lip_in + lip_w), base_len, base_t]);
      // rails against foot rotation
      for (s = [-1, 1]) translate([s > 0 ? lip_in : -(lip_in + lip_w), base_y0, -base_t - lip_h])
        cube([lip_w, base_len - stop_t, lip_h]);
      // front end stop (full width)
      translate([-(lip_in + lip_w), foot_y1, -base_t - lip_h]) cube([2 * (lip_in + lip_w), stop_t, lip_h + base_t]);
      // wood screw wings (thinner, at the desktop)
      for (s = [-1, 1]) translate([s > 0 ? lip_in + lip_w - 1 : -(lip_in + lip_w + wing_w - 1), base_y0, -8])
        cube([wing_w, base_len, 8]);
      // wing ribs (triangular gusset block -> wing)
      for (s = [-1, 1]) for (y = [base_y0, (base_y0 + base_y1) / 2 - 2, base_y1 - 4])
        mirror([s > 0 ? 0 : 1, 0, 0]) translate([lip_in + lip_w - 1, y, 0])
          rotate([90, 0, 0]) translate([0, 0, -4]) linear_extrude(4)
            polygon([[0, -base_t], [0, 0], [wing_w - 12, 0], [wing_w - 12, -8], [1, -base_t]]);
    }
    // T-slots for the M4 screws (open at the rear = motor removal)
    for (s = [-1, 1]) translate([s * br_hole_pitch / 2, 0, 0]) {
      y_drive = foot_y1 - br_hole_y;           // foot hole position in the working position
      // slot neck (from the bottom face)
      translate([0, 0, -base_t - 0.01]) linear_extrude(4.2)
        translate([0, base_y0 - 5]) slot2d(y_drive - base_y0 + 5, slot_w);
      // nut channel (open at the rear)
      translate([-(nut_af + 2 * nut_clear) / 2, base_y0 - 1, -base_t + 4])
        cube([nut_af + 2 * nut_clear, y_drive - base_y0 + 1 + nut_af / 2, nut_h + 0.6]);
      // clearance for the screw shank above the nut (longer screws)
      translate([0, 0, -base_t + 4]) linear_extrude(base_t - 4 - 2)
        translate([0, base_y0 - 5]) slot2d(y_drive - base_y0 + 5, slot_w);
    }
    // wood screw holes, slots in X (+-3 mm axis adjustment)
    for (s = [-1, 1]) for (y = [base_y0 + 12, base_y1 - 12]) {
      xc = s * (lip_in + lip_w + wing_w / 2 - 1);
      translate([xc - wood_slot / 2, y, -9]) linear_extrude(10) hull() {
        circle(d = wood_d); translate([wood_slot, 0]) circle(d = wood_d); }
      translate([xc - wood_slot / 2, y, -9]) linear_extrude(9 - 3.5) hull() {
        circle(d = wood_head_d); translate([wood_slot, 0]) circle(d = wood_head_d); }
    }
    // lightening / motor cable pass-through in the middle (above the motor)
    translate([0, (base_y0 + foot_y0) / 2 + 4, -base_t - 1]) linear_extrude(base_t - 3)
      offset(r = 3) square([12, 20], center = true);
    // 2x M3 heat-set inserts for the cable holder (strain relief)
    for (x = [-8, 8]) translate([x, base_y0 + 7, -base_t - 0.01]) cylinder(d = ins_m3_d, h = ins_m3_l + 1);
    // Omron D2F "motor engaged" (optional) in the front end stop: pocket + 2x M2
    // Rev E: ENGAGED switch DROPPED, the pocket and holes stay unused because the
    // adapter geometry is frozen (skarsta_mount.stl) until the motor position is re-measured. Delete on rework
    translate([br_w / 2 - 14, foot_y1 - 0.01, -base_t - lip_h - 0.01]) {
      cube([13.2, 3.4, 7.0]);                                  // lever pocket
    }
    for (dx = [0, d2f_pitch]) translate([br_w / 2 - 11 + dx, foot_y1 + stop_t / 2, -base_t - lip_h - 0.01])
      cylinder(d = ins_m2_d, h = 6);
  }
}

// ============================================================ MODELS (visualization)
// Rev I: leg head, rails and drive live in the "DRIVE MODELS Rev I" block (ikea_leg, drive_unit, drive_scene).
// ---- OBSOLETE (Rev I 2026-10-14): old 36GP motor, its L-bracket, D19 coupling and short hex pin, archive only, no scene draws them
module motor36() {
  // gearbox
  color(C_MOTOR) ycyl(m_d, gb_face_y - gb36_l, gb_face_y);
  // motor body
  color(C_CAN) ycyl(m_d - 1, gb_face_y - gb36_l - can_l, gb_face_y - gb36_l);
  // encoder + connector
  color(C_ENC) ycyl(m_d - 2, gb_face_y - gb36_l - can_l - enc_l, gb_face_y - gb36_l - can_l);
  color(C_ENC) translate([-6, gb_face_y - gb36_l - can_l - enc_l - 6, axis_z + m_d / 2 - 12]) cube([12, 6, 8]);
  // boss + shaft (D)
  color(C_MOTOR) ycyl(boss_d, gb_face_y, boss_y1);
  color([0.7, 0.7, 0.7]) difference() {
    ycyl(shaft_d, boss_y1, shaft_tip_y);
    translate([-5, boss_y1 + 5, axis_z + shaft_d / 2 - shaft_flat]) cube([10, shaft_l, 5]);
  }
}
module l_bracket() {
  color(C_BRKT) difference() {
    union() {
      // face (vertical), hangs below the foot
      translate([-br_w / 2, gb_face_y, foot_z - br_face_h]) cube([br_w, br_t, br_face_h]);
      // foot (horizontal) on top, sits on the adapter
      translate([-br_w / 2, foot_y0, foot_z - br_t]) cube([br_w, br_foot_l, br_t]);
    }
    translate([0, gb_face_y - 1, axis_z]) rotate([-90, 0, 0]) cylinder(d = boss_d + 1, h = br_t + 2);
    for (a = [45 : 360 / face_holes : 404]) translate([face_pcd / 2 * cos(a), gb_face_y - 1, axis_z + face_pcd / 2 * sin(a)])
      rotate([-90, 0, 0]) cylinder(d = 3.4, h = br_t + 2, $fn = 16);
    for (s = [-1, 1]) translate([s * br_hole_pitch / 2, foot_y1 - br_hole_y, foot_z - br_t - 1])
      cylinder(d = br_hole_d, h = br_t + 2, $fn = 16);
  }
  // M4 screws (from below, with washer)
  color([0.1, 0.1, 0.1]) for (s = [-1, 1]) translate([s * br_hole_pitch / 2, foot_y1 - br_hole_y, foot_z - br_t - 3]) {
    cylinder(d = 7, h = 3); cylinder(d = 4, h = 3 + br_t + 12); }
}
module coupling() {
  color(C_CPL) difference() {
    union() { ycyl(cp_d, cp_y0, cp_y0 + cp_l * 0.4); ycyl(cp_d, cp_y1 - cp_l * 0.4, cp_y1); }
    ycyl(8, cp_y0 - 1, cp_y0 + shaft_in_cp);
  }
  color(C_SPIDER) ycyl(cp_d - 1, cp_y0 + cp_l * 0.4, cp_y1 - cp_l * 0.4);
}
module hex_stub() {
  color(C_HEX) translate([0, cp_y1 - hex_in_cp, axis_z]) rotate([-90, 0, 0]) rotate([0, 0, 30]) hex_prism(sock_hex, hex_len);
}

// ---- Rev I drive assemblies (PART "assembly" / "exploded")
module assembly() { drive_scene(0, dv_ghost, true, dv_ghost); if (dv_lbl) drive_labels(0); }
module exploded() { drive_scene(30); if (dv_lbl) drive_labels(30); }
// PART bracket_view: the motor bracket alone as mounted on the desk (explainer image), bv_side "rear" = from the motor, "front" = leg side
//   labels are added by an external script: bv_mark >= 0 draws only the marker of point no. bv_mark (the script reads its pixel)
bv_side = "rear";
bv_mark = -1;
bv_pts_rear  = concat([for (a = brk_m3_ang) [gm_hole_xz(a)[0], mface_y, gm_hole_xz(a)[1]]],                  // 0-3 M3 holes
                [[0, mface_y, axis_z], [rs_x[0], mface_y, rs_z], [rs_x[1], mface_y, rs_z],                     // 4 boss, 5-6 tunnels
                 [-60, 180, 0]]);                                                                               // 7 desktop
bv_pts_front = concat([[rs_x[1], rail_ry, -37], [rs_x[0], rail_ry, rs_z], [rs_x[1], rail_ry, rs_z],                    // 0 face toward the rail, 1-2 stack holes
                [(brk_pk[0] + brk_pk[1]) / 2, rail_ry, (brk_pk[2] + brk_pk[3]) / 2], [12, brk_fp_y0, -6]],      // 3 pocket, 4 face plate
                [for (a = [0, 240, 300]) [gm_hole_xz(a)[0], brk_fp_y0, gm_hole_xz(a)[1]]]);                    // 5-7 M3 counterbores
module bracket_view() {
  pts = bv_side == "rear" ? bv_pts_rear : bv_pts_front;
  if (bv_mark >= 0) color("black") translate(pts[bv_mark]) sphere(d = 3, $fn = 16);
  else { color(C_PRINT) motor_bracket_body(); if (bv_side == "rear") drive_desk(0.18); }
}

// ============================================================ CABLES (helper functions)
// Cable = chain of spheres joined by hull(), the path is smoothed with Chaikin's algorithm.
function chaikin1(p) = concat([p[0]],
  [for (i = [0 : len(p) - 2]) each [0.75 * p[i] + 0.25 * p[i + 1], 0.25 * p[i] + 0.75 * p[i + 1]]],
  [p[len(p) - 1]]);
function smooth(p, n) = n <= 0 ? p : smooth(chaikin1(p), n - 1);
function unit(v) = v / norm(v);
function cum_len(p) = [for (i = 0, s = 0; i < len(p); s = s + (i < len(p) - 1 ? norm(p[i + 1] - p[i]) : 0), i = i + 1) s];
function resample(p, step) = concat(
  [for (i = [0 : len(p) - 2]) let(a = p[i], b = p[i + 1], n = max(1, ceil(norm(b - a) / step)))
     for (k = [0 : n - 1]) a + (b - a) * k / n],
  [p[len(p) - 1]]);
function perp_u(d) = abs(unit(d)[2]) > 0.9 ? unit(cross(d, [1, 0, 0])) : unit(cross(d, [0, 0, 1]));
// helix around the path (twisted pair)
function twisted(p, r, pitch, ph) = let(s = cum_len(p), n = len(p))
  [for (i = [0 : n - 1]) let(d = p[min(i + 1, n - 1)] - p[max(i - 1, 0)], u = perp_u(d),
     v = unit(cross(d, u)), a = 360 * s[i] / pitch + ph) p[i] + r * (cos(a) * u + sin(a) * v)];

module cable(pts, d, col, sm = 3) {
  p = smooth(pts, sm);
  color(col) for (i = [0 : len(p) - 2]) hull() {
    translate(p[i]) sphere(d = d, $fn = cable_fn);
    translate(p[i + 1]) sphere(d = d, $fn = cable_fn);
  }
}
module twisted_pair(pts, d, c1, c2, pitch = 24) {
  p = resample(smooth(pts, 3), 3);
  cable(twisted(p, d / 2, pitch, 0), d, c1, 0);
  cable(twisted(p, d / 2, pitch, 180), d, c2, 0);
}
// adhesive mount on the desktop underside + cable tie (cable axis along X, ax = rotation)
module tie_mount(x, y, ax = 0, w = 5, h = 5) {
  color(C_TIE) translate([x, y, 0]) rotate([0, 0, ax]) {
    translate([-10, -10, -4]) cube([20, 20, 4]);
    difference() {
      translate([-2, -w / 2 - 1.2, z_run - h / 2 - 1.2]) cube([4, w + 2.4, -4 - (z_run - h / 2 - 1.2) + 0.01]);
      translate([-3, -w / 2, z_run - h / 2]) cube([6, w, h]);
    }
  }
}
// cable tie around the outer tube + the bottom limit switch cable
module tube_tie(z) {
  color(C_TIE) translate([0, leg_cy, z]) linear_extrude(4) difference() {
    hull() { square([leg_w + 2.6, leg_d + 2.6], center = true); translate([sr_x, sr_yt - leg_cy]) circle(d = d_sw + 2.6, $fn = 16); }
    hull() { square([leg_w, leg_d], center = true); translate([sr_x, sr_yt - leg_cy]) circle(d = d_sw, $fn = 16); }
  }
}

// ============================================================ FULL LEG
module desk_full() {
  color(C_DESK, 0.35) translate([desk_x0, desk_front_y, 0]) cube([desk_x1 - desk_x0, desk_back_y - desk_front_y, top_t]);
}
module floor_patch() {
  color(C_FLOOR) translate([-860, desk_front_y - 100, floor_z - 2]) cube([1110, desk_back_y - desk_front_y + 200, 2]);
}
// inner (fixed) tube + T foot, the outer tube is in ikea_leg(outer_l)
module leg_lower(in_col = C_INNER) {
  color(in_col) translate([0, leg_cy, floor_z + foot_h]) linear_extrude(in_l) difference() {
    square([in_w, in_d], center = true);
    square([in_w - 2 * tube_t, in_d - 2 * tube_t], center = true);
  }
  // foot (2026-11-16 from a photo): top plate foot_plate_t with overhang foot_ovh, a narrower hollow tube under it
  color(C_FOOT) {
    translate([-foot_w / 2, leg_cy - foot_l / 2, floor_z + foot_h - foot_plate_t]) cube([foot_w, foot_l, foot_plate_t]);
    translate([-(foot_w / 2 - foot_ovh), leg_cy - foot_l / 2, floor_z + foot_h - foot_tot_h])
      cube([foot_w - 2 * foot_ovh, foot_l, foot_tot_h - foot_plate_t + 0.01]);
  }
  // leveling feet only at the foot ends
  color(C_HDR) for (y = [leg_cy - foot_l / 2 + 20, leg_cy + foot_l / 2 - 20])
    translate([0, y, floor_z]) cylinder(d = 30, h = foot_h - foot_tot_h + 0.01, $fn = 24);
}

// ============================================================ LIMIT SWITCHES
// Omron D2F-L: local body X 0..sw_l, Y 0..sw_t, Z 0..sw_h, actuator side Z = 0,
// lever below it, roller at the free end (X = sw_l - 1), terminals on top.
module d2f() {
  color(C_SW) cube([sw_l, sw_t, sw_h]);
  color(C_LEVER) for (x = [1.5, sw_l / 2, sw_l - 1.5]) translate([x - 0.4, sw_t / 2 - 1.2, sw_h]) cube([0.8, 2.4, 3.5]);
  color([0.85, 0.20, 0.10]) translate([sw_l / 2 - 1, sw_t / 2 - 0.8, -0.5]) cube([2, 1.6, 0.5]);   // plunger
  if (!roll_top) {
    color(C_LEVER) translate([0.5, 0.6, -0.5 - lev_t]) cube([sw_l - 0.5, sw_t - 1.2, lev_t]);     // lever
    color(C_LEVER) translate([sw_l - 1, (sw_t - roll_w) / 2, -0.5 - lev_t - roll_d / 2])
      rotate([-90, 0, 0]) cylinder(d = roll_d, h = roll_w, $fn = 24);                              // roller
  } else {   // 2026-12-05 actual part: pivot at the sw_l end (bottom, on the clip), roller near x = 1.5 (top), free lever at an angle
    rx = sw_l - 1 - (sw_roll_z - sw_roll_up);   // roller axis along the body
    rz = -(roll_free_face - roll_d / 2);        // roller axis from the actuator face
    color(C_LEVER) hull() {
      translate([sw_l - 1, 0.6, -0.5 - lev_t]) cube([0.5, sw_t - 1.2, lev_t]);
      translate([rx, 0.6, rz]) cube([0.5, sw_t - 1.2, lev_t]);
    }
    color(C_LEVER) translate([rx, (sw_t - roll_w) / 2, rz]) rotate([-90, 0, 0]) cylinder(d = roll_d, h = roll_w, $fn = 24);
  }
}
// ---- Rev E: SPLIT clip band around the outer tube (a closed band could only be fitted after taking the leg apart).
// Half side = −1 / +1 from the split plane x = sx, M3 ears at front and rear (nut pocket on the +1 side),
// clamping gap clip_gap -> the screws pull the band side walls onto the tube. Print: band axis vertical, no supports.
function clip_scr_dz(h) = h > 30 ? [h * 0.22, h * 0.78] : [h / 2];
module rrect_2d(w, d, r) { offset(r = r, $fn = 40) square([w - 2 * r, d - 2 * r], center = true); }   // rectangle with rounded corners
module clip_band_half(z0, h, side, sx) {
  e0 = sx + side * clip_gap / 2;                       // half edge at the split
  xe = side > 0 ? e0 : e0 - clip_ear_t;
  yf = leg_cy - (leg_d + tube_fit) / 2 - clip_t;  yb = leg_cy + (leg_d + tube_fit) / 2 + clip_t;
  difference() {
    union() {
      translate([0, 0, z0]) linear_extrude(h) intersection() {
        difference() {   // 2026-11-16: inner corners R tube_r (hugs the rounded tube corners), outer R tube_r + clip_t
          translate([0, leg_cy]) rrect_2d(leg_w + 2 * clip_t, leg_d + tube_fit + 2 * clip_t, tube_r + clip_t);
          translate([0, leg_cy]) rrect_2d(leg_w, leg_d + tube_fit, tube_r);
        }
        translate([side > 0 ? e0 : e0 - 200, -100]) square([200, 300]);
      }
      for (y = [yf - clip_ear_l, yb - clip_t]) translate([xe, y, z0]) cube([clip_ear_t, clip_ear_l + clip_t, h]);
    }
    for (k = [0, 1], dz = clip_scr_dz(h)) translate([e0, k == 0 ? yf - clip_ear_l / 2 : yb + clip_ear_l / 2, z0 + dz]) {
      rotate([0, 90, 0]) cylinder(d = m3_d, h = 2 * clip_ear_t + 4, center = true, $fn = 20);
      // front ear: nut in the pocket on the +1 side, head on −X (there is room at the front)
      if (k == 0 && side > 0) translate([clip_ear_t - m3_nut_h - 0.4, 0, 0]) rotate([0, 90, 0])
        cylinder(d = (m3_nut_af + 0.3) / cos(30), h = m3_nut_h + 1, $fn = 6);
      // 2026-11-17 rear ear: the D2F cheek plate and cable holder are on −X, no room for a hex key -> head on +X (toward the desk
      // edge, clear), nut in a slot inside ear −1, OPEN AT THE TOP (drop it in from the top edge of the band, no tool needed)
      if (k == 1 && side < 0) translate([-clip_ear_t + clip_nut_skin, -(m3_nut_af + 0.3) / 2, -m3_nut_af / cos(30) / 2 - 0.15])
        cube([m3_nut_h + 0.4, m3_nut_af + 0.3, h]);
    }
  }
}
// M3 × 12 screws + nuts in the ears (visualization)
module clip_screws(z0, h, sx) {
  yf = leg_cy - (leg_d + tube_fit) / 2 - clip_t;  yb = leg_cy + (leg_d + tube_fit) / 2 + clip_t;
  for (dz = clip_scr_dz(h)) {
    translate([sx, yf - clip_ear_l / 2, z0 + dz]) rotate([0, 90, 0]) {          // front: head −X, nut +X
      color(C_HDR) translate([0, 0, -clip_gap / 2 - clip_ear_t - 3]) cylinder(d = 5.5, h = 3, $fn = 16);
      color(C_NUT) translate([0, 0, clip_gap / 2 + clip_ear_t - m3_nut_h - 0.2]) cylinder(d = m3_nut_af / cos(30), h = m3_nut_h, $fn = 6);
    }
    translate([sx, yb + clip_ear_l / 2, z0 + dz]) rotate([0, 90, 0]) {          // rear: head +X, nut in the slot of ear −1
      color(C_HDR) translate([0, 0, clip_gap / 2 + clip_ear_t]) cylinder(d = 5.5, h = 3, $fn = 16);
      color(C_NUT) translate([0, 0, -clip_gap / 2 - clip_ear_t + clip_nut_skin + 0.2]) rotate([0, 0, 30])
        cylinder(d = m3_nut_af / cos(30), h = m3_nut_h, $fn = 6);
    }
  }
}
// strain relief: printed cable holder on the side of the band (s = +1 / −1 tube side in X) + cable tie,
// c = center of the vertical cable. The limit switches move with the desk -> a short arc is enough, no service loop.
// Rev H (print without supports): ch = -1 adds a 45° wedge under the body toward the band.
// z1 = top edge of the body, the bottom clip is printed upside down and the body grows from the bed.
module sr_clip_body(c, s, ch = 0, z1 = undef) {     // printable part (part of the clip half)
  xa = s * (leg_w / 2 + clip_t - 0.5);  xb = c[0] + s * (d_sw / 2 + 1.6);
  zt = is_undef(z1) ? c[2] + 4 : z1;  w = abs(xb - xa);
  y0 = c[1] - d_sw / 2 - 2.5;  y1 = c[1] + d_sw / 2 + 2.5;
  difference() {
    union() {
      translate([min(xa, xb), y0, c[2] - 4]) cube([w, y1 - y0, zt - (c[2] - 4)]);
      if (ch < 0) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0)
        polygon([[xa, c[2] - 4 + 0.01], [xb, c[2] - 4 + 0.01], [xa, c[2] - 4 - w]]);
    }
    translate([c[0], c[1], c[2] - 5 - (ch < 0 ? w : 0)]) cylinder(d = d_sw + 0.4, h = zt - c[2] + 6 + (ch < 0 ? w : 0), $fn = 16);
  }
}
module sr_tie(c) {
  color(C_TIE) translate([c[0], c[1], c[2] + 4]) difference() {
    cylinder(d = d_sw + 2.4, h = 1.5, $fn = 16); translate([0, 0, -1]) cylinder(d = d_sw, h = 4, $fn = 16); }
}
// 2026-11-16: cable holder at the REAR of the clip band, left of the D2F and above its M2 screws (a hex key reaches them from the side).
// The cable runs straight down the rear wall of the tube, through the hole, and gets a cable tie above the clip. Print: the clip is turned
// with the top edge of the band on the bed -> the holder (top part of the band) grows from the bed, no supports.
module sr_back_body() {
  w = d_sw + 0.4 + 2 * 1.8;
  y0 = y_band_back - 0.6;  y1 = sr_y + (d_sw + 0.4) / 2 + 1.6;
  difference() {
    translate([sr_x - w / 2, y0, tube_bot_z + sr_z0]) cube([w, y1 - y0, clip_h - sr_z0]);
    translate([sr_x, sr_y, tube_bot_z + sr_z0 - 1]) cylinder(d = d_sw + 0.4, h = clip_h - sr_z0 + 2, $fn = 20);
    // 2026-11-17: slot toward the rear (narrower than the cable) -> the cable snaps in even with the D2F already soldered, then the cable tie
    translate([sr_x - sr_slot / 2, sr_y, tube_bot_z + sr_z0 - 1]) cube([sr_slot, 10, clip_h - sr_z0 + 2]);
  }
}
sr_slot = 3.4;   // cable holder slot (a Ø 4 cable snaps into it)
// ---- Rev E: bottom limit switch cheek plate with ±sw_adj SLOTS along the lever direction (D2F trip point spread) and
// recessed M2 nut channels (the nut cannot turn in the channel -> a screwdriver from the other side is enough).
// M2 × 10 screws through the D2F mounting holes. Adjustment: loosen, slide, tighten.
// bottom (2026-11-16): plate in the YZ plane on the +X side of the body, BEHIND the rear face of the band and at its height (nothing hangs below the end
// of the tube), slots in Y, screw heads on the −X side
module bot_cheek() {
  difference() {
    translate([bch_x0, bch_y0, tube_bot_z]) cube([ch_t, bch_y1 - bch_y0, clip_h]);
    for (dz = sw_hole_dz) translate([0, bch_hy, z_rb + dz]) {
      hull() for (dy = [-sw_adj, sw_adj]) translate([bch_x0 - 1, dy, 0]) rotate([0, 90, 0])
        cylinder(d = sw_hole_d, h = ch_t + 2, $fn = 16);
      hull() for (dy = [-sw_adj, sw_adj]) translate([bch_x0 + ch_t - m2_nut_h - 0.2, dy, 0]) rotate([0, 90, 0])
        rotate([0, 0, 30]) cylinder(d = (m2_nut_af + 0.3) / cos(30), h = m2_nut_h + 0.21, $fn = 6);
    }
  }
}
// ---- CLAMP WITH POST on the top plate of the foot behind the right leg (2026-11-16, v2 in 2 parts 2026-11-17). Local z = 0 is the top
// face of the foot plate, x and y as on the desk. The upper part face and the post dwell face lie in the y_dwell plane, so the dwell
// continues down to the foot (at the IKEA end stop the roller runs on the base face). Print both parts: face (y_dwell) on the bed,
// cross-section lying flat, no supports.
module foot_post_body() {                            // UPPER part: base + narrow screw posts + post with the lead-in ramp
  difference() {
    union() {
      translate([-fp_xe, y_dwell, 0]) cube([2 * fp_xe, fp_l, fp_base_t]);
      for (s = [-1, 1]) translate([s > 0 ? fp_xi : -fp_xe, y_dwell, fp_tw_z]) cube([fp_tw, fp_l, fp_base_t - fp_tw_z]);
      // post: dwell face at y_dwell, lead-in ramp cam_ang at the top to y_post_ref
      translate([sw_bot_x - post_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(post_w)
        polygon([[y_dwell, fp_base_t - 1], [y_dwell, bot_dwell_h], [y_post_ref, bot_ramp_h],
                 [y_dwell + post_d, bot_ramp_h], [y_dwell + post_d, fp_base_t - 1]]);
    }
    for (s = [-1, 1]) translate([s * fp_xs, fp_scr_y, 0]) {
      translate([0, 0, fp_tw_z - 1]) cylinder(d = m3_d, h = fp_base_t - fp_tw_z + 2, $fn = 20);
      translate([0, 0, fp_seat_z]) cylinder(d = fp_cb_d, h = fp_base_t - fp_seat_z + 1, $fn = 28);   // head counterbore
    }
  }
}
module foot_bar_body() {                             // LOWER part: flat bar under the foot, M3 nuts in pockets FROM BELOW
  difference() {
    translate([-fp_xe, y_dwell, fp_bar_z]) cube([2 * fp_xe, fp_l, fp_bar_t]);
    for (s = [-1, 1]) translate([s * fp_xs, fp_scr_y, 0]) {
      translate([0, 0, fp_bar_z - 1]) cylinder(d = m3_d, h = fp_bar_t + 2, $fn = 20);
      translate([0, 0, fp_bar_z - 0.01]) rotate([0, 0, 30]) cylinder(r = fp_nut_R, h = m3_nut_h + 0.2 + 0.01, $fn = 6);
    }
  }
}
module foot_post(fc = C_CAM) {                       // on the foot (desk coords, foot at floor_z + foot_h)
  translate([0, 0, floor_z + foot_h]) {
    color(fc) foot_post_body();
    color(fc) foot_bar_body();
    for (s = [-1, 1]) translate([s * fp_xs, fp_scr_y, 0]) {   // M3×20 (head recessed in the post) + nut in the bar
      color(C_HDR) translate([0, 0, fp_seat_z]) cylinder(d = 5.5, h = 3, $fn = 16);
      color(C_NUT) translate([0, 0, fp_nut_z - m3_nut_h / 2]) rotate([0, 0, 30]) cylinder(d = m3_nut_af / cos(30), h = m3_nut_h, $fn = 6);
    }
  }
}
// bottom (home): split clip at the end of the outer tube, D2F body BEHIND the rear wall on the cheek plate, roller at the bottom points (+Y)
// rearward at the clamp post on the foot -> rides up the lead-in ramp and stays on the dwell down to the IKEA end stop
module limit_bottom() {
  color(C_PRINT) {
    for (s = [-1, 1]) clip_band_half(tube_bot_z, clip_h, s, bot_clip_sx);
    bot_cheek();
    sr_back_body();
  }
  clip_screws(tube_bot_z, clip_h, bot_clip_sx);
  sr_tie([sr_x, sr_y, tube_bot_z + clip_h - 3.5]);
  multmatrix([[0,  1,  0, sw_bot_x - sw_t / 2],
              [0,  0, -1, sw_bot_face_y + sw_slot_off],
              [-1, 0,  0, z_rb + sw_l - 1]]) d2f();
  for (dz = sw_hole_dz) translate([0, bch_hy + sw_slot_off, z_rb + dz]) {          // M2: head on −X, nut in the channel
    color(C_HDR) translate([bch_x0 - sw_t, 0, 0]) rotate([0, -90, 0]) cylinder(d = 3.8, h = 1.3, $fn = 16);
    color(C_NUT) translate([bch_x0 + ch_t - m2_nut_h - 0.1, 0, 0]) rotate([0, 90, 0]) rotate([0, 0, 30])
      cylinder(d = m2_nut_af / cos(30), h = m2_nut_h, $fn = 6);
  }
}
// 2026-11-17: exploded view of how the D2F limit switch is held on the clip (slotted cheek plate, 2× M2×10 through the D2F, M2 nuts in the channel)
sw_view_e = 14;   // explode distance of sw_mount_view (0 = assembled)
module sw_mount_view(e = sw_view_e) {
  color(C_PRINT) { clip_band_half(tube_bot_z, clip_h, -1, bot_clip_sx); bot_cheek(); }
  color([0.55, 0.57, 0.6], 0.35) translate([-leg_w / 2, leg_cy - leg_d / 2, tube_bot_z]) cube([leg_w, leg_d, 40]);   // transparent tube
  translate([-e, 0, 0]) multmatrix([[0,  1,  0, sw_bot_x - sw_t / 2],
                                    [0,  0, -1, sw_bot_face_y],
                                    [-1, 0,  0, z_rb + sw_l - 1]]) d2f();
  for (dz = sw_hole_dz) translate([0, bch_hy, z_rb + dz]) {
    color(C_HDR) translate([bch_x0 - sw_t - 2 * e, 0, 0]) rotate([0, 90, 0]) {
      cylinder(d = 3.8, h = 1.6, $fn = 16);  cylinder(d = 2, h = 10 + 1.6, $fn = 12);
    }
    color(C_NUT) translate([bch_x0 + ch_t + e, 0, 0]) rotate([0, 90, 0]) rotate([0, 0, 30])
      cylinder(d = m2_nut_af / cos(30), h = m2_nut_h, $fn = 6);
  }
}
// ---- COLLAR AT THE BASE OF THE NARROWER TUBE with a post (2026-11-28, replaces foot_post). Local z = 0 is the top face of the foot, x and y
// as on the desk. side −1 = left part (ring from −col_xo to col_xl, flanges, block under the D2F, post with a brace), side +1 = right
// "C" (from col_xr to col_xo). Print both parts on their side (outer face ±col_xo on the bed): the post has layers along its length
// (a kick will not snap it along a layer), screw holes are vertical, sacrificial bridges sit above the nut pockets and head counterbores,
// no supports.
module tube_collar_half(side) {
  xa = side < 0 ? -col_xo : col_xr;  xb = side < 0 ? col_xl : col_xo;
  difference() {
    intersection() {
      union() {
        linear_extrude(col_h) difference() {                                           // ring
          translate([0, leg_cy]) rrect_2d(2 * col_xo, col_y1 - col_y0, tube_r);
          translate([0, leg_cy]) rrect_2d(in_w, in_d + col_fit_y, tube_r);
        }
        translate([-col_xo, col_y0 - col_fl, 0]) cube([2 * col_xo, col_fl + 1, col_base_h]);   // front flange
        translate([-col_xo, col_y1 - 1, 0]) cube([2 * col_xo, col_fl + 1, col_base_h]);        // rear flange
        if (side < 0) {
          translate([-col_xo, col_y1 - 1, 0]) cube([col_arm_x1 + col_xo, col_yb - col_y1 + 1, col_base_h]);   // block
          translate([-col_xo, 0, 0]) rotate([90, 0, 90]) linear_extrude(col_post_x1 + col_xo)                  // post
            polygon([[y_dwell, col_base_h - 0.01], [y_dwell, bot_dwell_h], [y_post_ref, bot_ramp_h],
                     [y_dwell + post_d, bot_ramp_h], [y_dwell + post_d, col_gus_h], [col_yb, col_base_h - 0.01]]);
        }
      }
      translate([xa, col_y0 - col_fl - 1, -1]) cube([xb - xa, col_yb - col_y0 + col_fl + 2, bot_ramp_h + 2]);
    }
    // chamfer at the tube base (weld, fillet)
    hull() {
      translate([0, leg_cy, -0.01]) linear_extrude(0.01) rrect_2d(in_w + 2 * col_weld, in_d + col_fit_y + 2 * col_weld, tube_r + col_weld);
      translate([0, leg_cy, col_weld]) linear_extrude(0.01) rrect_2d(in_w, in_d + col_fit_y, tube_r);
    }
    for (y = col_scr_y) translate([0, y, col_scr_z]) {
      translate([col_tip_x - 1, 0, 0]) rotate([0, 90, 0]) cylinder(d = m3_d, h = col_xo - col_tip_x + 2, $fn = 20);
      if (side > 0) translate([col_seat_x, 0, 0]) rotate([0, 90, 0]) cylinder(d = col_cb_d, h = col_cb_h + 1, $fn = 28);
      if (side < 0) translate([col_nut_x0, -col_nut_w / 2, col_nut_zb - col_scr_z]) cube([col_nut_x1 - col_nut_x0, col_nut_w, col_base_h]);
      // 2026-11-29 sacrificial bridges (Hydra Research), printed on its side: layer 1 above the cavity has a hole-width slot along the bridges,
      // layer 2 a square, then the round hole. Left half: roof of the nut pocket (z' = x + col_xo), bridges across the pocket in Y
      // (the pocket is open to the flange edge, bridges along Z would hang). Right half: roof of the head counterbore (z' = col_xo − x).
      if (side < 0) {
        translate([col_nut_x1 - 0.01, -col_nut_w / 2, -m3_d / 2]) cube([col_lh + 0.02, col_nut_w, m3_d]);
        translate([col_nut_x1 + col_lh - 0.01, -m3_d / 2, -m3_d / 2]) cube([col_lh + 0.02, m3_d, m3_d]);
      }
      if (side > 0) {
        translate([col_seat_x + 0.01, 0, 0]) rotate([0, -90, 0]) linear_extrude(col_lh + 0.02)
          intersection() { square([m3_d, col_cb_d], center = true); circle(d = col_cb_d - 0.1, $fn = 28); }
        translate([col_seat_x - col_lh + 0.01, 0, 0]) rotate([0, -90, 0]) linear_extrude(col_lh + 0.02) square(m3_d, center = true);
      }
    }
  }
}
module tube_collar_hw(e = 0) {                         // M3×20 from the right (head in the counterbore) + nut in the left half's pocket
  for (y = col_scr_y) translate([0, y, col_scr_z]) {
    translate([2 * e, 0, 0]) color(C_HDR) {
      translate([col_seat_x, 0, 0]) rotate([0, 90, 0]) cylinder(d = 5.5, h = 3, $fn = 16);
      translate([col_tip_x, 0, 0]) rotate([0, 90, 0]) cylinder(d = 3, h = col_scr_l, $fn = 12);
    }
    translate([0, 0, e]) color(C_NUT) translate([col_nut_x0 + 0.15, 0, 0]) rotate([0, 90, 0])   // flats vertical
      cylinder(d = m3_nut_af / cos(30), h = m3_nut_h, $fn = 6);
  }
}
module tube_collar(fc = C_CAM) {                       // on the foot (desk coords)
  translate([0, 0, floor_z + foot_h]) {
    color(fc) for (s = [-1, 1]) tube_collar_half(s);
    tube_collar_hw();
  }
}
module limit_switches() {
  limit_bottom();
  tube_collar();
}

// ============================================================ BOX (local)
// Local coordinates: X 0..200 (left to right seen from the front), Y 0..120 (0 = front wall),
// Z 0..55 (0 = floor). Floor at the bottom, lid at the top against the desktop.
module rbox(w, d, h, r) {
  hull() for (x = [r, w - r], y = [r, d - r]) translate([x, y, 0]) cylinder(r = r, h = h, $fn = 24);
}
// 2026-11-13: the real box (measured). It has no ears, the hangers are dropped. Full-height corner posts (at the top a brass thread for the
// lid, next to it a Ø 4 hole right through the floor for mounting), 16 low posts with a Ø 2.4 hole on the floor.
col_boxes = [for (sx = [0, 1], sy = [0, 1])
  [sx == 0 ? bw_x : box_w - bw_x - col_x, sy == 0 ? bw_y : box_d - bw_y - col_y, box_floor,
   sx == 0 ? bw_x + col_x : box_w - bw_x, sy == 0 ? bw_y + col_y : box_d - bw_y, box_base_h]];
mh_xy = [for (sx = [0, 1], sy = [0, 1]) [sx == 0 ? mh_in : box_w - mh_in, sy == 0 ? mh_in : box_d - mh_in]];
module box_bosses() { for (p = bs_xy) translate([p[0], p[1], box_floor - 0.01]) difference() {
  cylinder(d = bs_d, h = bs_h + 0.01, $fn = 28);
  translate([0, 0, 0.01]) cylinder(d = bs_hole, h = bs_h + 1, $fn = 20);
} }
module box_cols() {
  for (c = col_boxes) translate([c[0] - 0.01, c[1] - 0.01, c[2] - 0.01]) cube([c[3] - c[0] + 0.02, c[4] - c[1] + 0.02, c[5] - c[2] + 0.01]);
}
module box_shell() {
  color(C_BOX) difference() {
    union() {
      difference() {
        rbox(box_w, box_d, box_base_h, box_r);
        translate([bw_x, bw_y, box_floor]) cube([box_w - 2 * bw_x, box_d - 2 * bw_y, box_base_h]);
      }
      box_cols();
      // guide tongue on the inner edge of the rim (fits into the lid groove)
      translate([0, 0, box_base_h - 0.01]) difference() {
        translate([bw_x - 1.2, bw_y - 1.2, 0]) cube([box_w - 2 * bw_x + 2.4, box_d - 2 * bw_y + 2.4, box_tongue]);
        translate([bw_x, bw_y, -1]) cube([box_w - 2 * bw_x, box_d - 2 * bw_y, box_tongue + 2]);
      }
    }
    // 4 mounting holes in the corners (position PLACEHOLDER): Ø 9 recess from the rim, Ø 4 through the floor
    for (p = mh_xy) translate([p[0], p[1], 0]) {
      translate([0, 0, -1]) cylinder(d = mh_d, h = box_base_h + box_tongue + 2, $fn = 20);
      translate([0, 0, box_base_h - mh_pocket_h]) cylinder(d = mh_pocket_d, h = mh_pocket_h + box_tongue + 1, $fn = 28);
    }
    // left wall: MGS-12 PSU DC cable, MGS-12 J9, fuse (round hole)
    for (p = [[jack_y, jack_z, m12_hole], [gl9_y, gl9_z, m12_hole], [fuse_y, fuse_z, fu_hole_d]])
      translate([-1, p[0], p[1]]) rotate([0, 90, 0]) cylinder(d = p[2], h = bw_x + 2, $fn = 40);
    // right wall: encoder PG7, motor M12, bottom limit switch PG7
    for (i = [0 : len(gl_y) - 1]) translate([box_w - bw_x - 1, gl_y[i], gl_zl]) rotate([0, 90, 0]) cylinder(d = gl_d[i], h = bw_x + 2, $fn = 40);
    // wall P: J8B PG7 and J8A M12
    for (i = [0 : len(g8_x) - 1]) translate([g8_x[i], -1, g8_z]) rotate([-90, 0, 0]) cylinder(d = g8_d[i], h = bw_y + 2, $fn = 40);
  }
  box_bosses();
}
module box_lid() {
  color(C_LID, 0.28) translate([0, 0, box_base_h]) difference() {
    rbox(box_w, box_d, box_lid_h, box_r);
    translate([bw_x, bw_y, -1]) cube([box_w - 2 * bw_x, box_d - 2 * bw_y, box_lid_h - box_lid_top + 1]);
  }
}
// 4 countersunk 3.5 × 16 wood screws (2026-11-23): from inside through the corner recesses, head at the bottom of the recess (slightly countersunk floor), screw goes through the 4 mm floor into the desktop
mh_floor = box_base_h - mh_pocket_h;              // plastic under the recess (about 4)
mh_desk  = mh_scr_l - mh_floor;                   // how deep the screw bites into the desktop
assert(mh_desk >= 10 && mh_desk <= top_t - 5, str("box wood screw bites into the desktop ", mh_desk, " mm (should be 10 to ", top_t - 5, ")"));
module box_screws() {
  color(C_BTN) for (p = mh_xy) translate([p[0], p[1], 0]) {
    translate([0, 0, mh_floor - mh_scr_l]) cylinder(d = 3.5, h = mh_scr_l - 2, $fn = 12);
    translate([0, 0, mh_floor - 2.2]) cylinder(d1 = 3.5, d2 = 7, h = 2.2, $fn = 20);
  }
}
module pg7(plug = false, w = bw_x) {                   // axis +Z out of the wall, Z = 0 outer wall face
  color(C_GLAND) {
    cylinder(d = (pg7_af - 1) / cos(30), h = 5, $fn = 6);                       // body hex (16 mm wrench)
    translate([0, 0, 5]) cylinder(d = 13, h = 6, $fn = 24);
    translate([0, 0, 11]) cylinder(d1 = 13, d2 = 8, h = gl_out - 11, $fn = 24);
    translate([0, 0, -w - 3]) cylinder(d = pg7_af / cos(30), h = 3, $fn = 6);   // lock nut inside (SW 17)
  }
  if (plug) color(C_HDR) translate([0, 0, gl_out - 0.5]) cylinder(d = 6, h = 1.5, $fn = 16);
}
module m12(w = bw_x) {                               // Rev H: KSS AG-12 (M12 × 1.25) for motor and J9 (PLACEHOLDER shape, nut SW m12_af)
  color(C_GLAND) {
    cylinder(d = m12_body_af / cos(30), h = 5, $fn = 6);                         // body hex
    translate([0, 0, 5]) cylinder(d = 13, h = 6, $fn = 24);
    translate([0, 0, 11]) cylinder(d1 = 13, d2 = 8, h = gl_out - 11, $fn = 24);
    translate([0, 0, -w - 3]) cylinder(d = m12_af / cos(30), h = 3, $fn = 6);   // lock nut inside
  }
}
module pg11(w = bw_x) {                              // 2026-10-15: PG11 for the J8 cable (PLACEHOLDER dimensions: thread Ø18.6, nut SW 22)
  color(C_GLAND) {
    rotate([0, 0, 30]) cylinder(d = pg11_af / cos(30), h = 6, $fn = 6);
    translate([0, 0, 6]) cylinder(d = 18.6, h = 6, $fn = 32);
    translate([0, 0, 12]) cylinder(d1 = 18.6, d2 = 12, h = gl_out - 12, $fn = 32);
    translate([0, 0, -w - 3.5]) rotate([0, 0, 30]) cylinder(d = pg11_af / cos(30), h = 3.5, $fn = 6);   // lock nut inside
  }
}
module pg9(w = bw_x) {                               // Rev F: PG9 for the J8 cable (PLACEHOLDER dimensions: thread Ø15.2, nut SW 20), unused since 2026-10-15
  color(C_GLAND) {
    rotate([0, 0, 30]) cylinder(d = pg9_af / cos(30), h = 5.5, $fn = 6);
    translate([0, 0, 5.5]) cylinder(d = 15.2, h = 6, $fn = 28);
    translate([0, 0, 11.5]) cylinder(d1 = 15.2, d2 = 9.5, h = gl_out - 11.5, $fn = 28);
    translate([0, 0, -w - 3.5]) rotate([0, 0, 30]) cylinder(d = pg9_af / cos(30), h = 3.5, $fn = 6);   // lock nut inside
  }
}
// fuse holder in box coordinates (axis X, Z = fuse_z): flange + cap outside, nut, body and tabs inside
module fuse_holder() {
  translate([0, fuse_y, fuse_z]) {
    color(C_HDR) rotate([0, -90, 0]) {
      cylinder(d = fu_flange_d, h = fu_flange_t, $fn = 40);                                    // flange (outside)
      translate([0, 0, fu_flange_t]) cylinder(d = fu_flange_d - 2, h = fu_cap_out, $fn = 40);   // cap PLACEHOLDER
    }
    color(C_HDR) rotate([0, 90, 0]) {
      cylinder(d = fu_thread_d, h = bw_x + fu_nut_t + 2, $fn = 40);                            // thread Ø 11.5
      translate([0, 0, bw_x]) cylinder(d = fu_nut_af / cos(30), h = fu_nut_t, $fn = 6);         // nut (14 mm wrench)
      translate([0, 0, bw_x + fu_nut_t]) cylinder(d = 11, h = fu_in - fu_nut_t - 5, $fn = 32);  // body PLACEHOLDER Ø 11
    }
    color(C_BRASS) translate([bw_x + fu_in - 6, -1.5, -0.4]) cube([6, 3, 0.8]);                // solder tab at the end
    color(C_BRASS) translate([bw_x + fu_in - 10, -0.4, 4.5]) cube([4, 0.8, 3]);                // side tab
  }
}
module panel_left() {
  translate([0, gl9_y, gl9_z]) rotate([0, -90, 0]) m12();               // J9 (cable to the switch in the controller)
  translate([0, jack_y, jack_z]) rotate([0, -90, 0]) m12();             // cut-off DC cable of the adapter PSU
  // PSU DC cable through the box to the fuse (above WAGO +VIN, to the rear fuse tab)
  cable([[bw_x + 3, jack_y, jack_z], [12, jack_y + 2, jack_z + 1], [20, 48, jack_z + 3], [bw_x + fu_in + 3, fuse_y - 4, fuse_z - 2]], 3.5, C_WIRE_DC, 2);
  fuse_holder();
}
// ---- Rev F: main board SKARSTA-MAIN 70 × 100 mm + ESP32-DevKitC in female headers (parts per the PCB layout)
// Local (x to the right, y toward the back wall, 0,0 = front left corner of the board), KiCad (px, py) -> (px, mp_d - py).
mp_zp    = box_floor + mp_so + pcb_t;                // top face of the board (Z in the box)
mp_zb    = mp_zp + esp_sock_h;                       // underside of the ESP32 board
esp_x0   = 68.4 - 18 * 2.54 - 1.29;                  // ESP32 edge at the USB end (px)
esp_y0   = 9.5 - (esp_wid - 25.40) / 2;              // ESP32 edge at header J2 (py)
esp_mod  = [25.5, 18];                               // WROOM-32: module at the antenna end (length × width)
// [name, pin count, pin 1 px, pin 1 py, kind]  (pin row along X)
mp_conn  = [["J8B", 8, 10.5, 95.5, "xh"], ["J8A", 4, 35.0, 95.5, "xh"], ["J2", 4, 58, 77, "xh"], ["J3", 2, 61.5, 50.5, "xh"], ["J4", 2, 61.5, 60, "xh"],
            ["H2", 2, 63.5, 42.5, "pin"], ["H3", 4, 58, 85.5, "pin"]];
function mpbox(px0, py0, px1, py1, z0, z1) = [mp_x0 + px0, mp_y0 + mp_d - py1, z0, mp_x0 + px1, mp_y0 + mp_d - py0, z1];
function mp_fp(c, m = 0) = c[4] == "xh"
  ? mpbox(c[2] - 2.45 - m, c[3] - 2.875 - m, c[2] + (c[1] - 1) * 2.5 + 2.45 + m, c[3] + 2.875 + m, mp_zp, mp_zp + 7)
  : mpbox(c[2] - 1.27 - m, c[3] - 1.27 - m, c[2] + (c[1] - 1) * 2.54 + 1.27 + m, c[3] + 1.27 + m, mp_zp, mp_zp + 2.5);
mp_plug_h = 12;                                      // mated housing + wire bend above the board (envelope)
function mp_env(c) = let(b = mp_fp(c, 0.3)) [b[0], b[1], mp_zp, b[3], b[4], mp_zp + mp_plug_h];
module mp_cube(b) { translate([b[0], b[1], b[2]]) cube([b[3] - b[0], b[4] - b[1], b[5] - b[2]]); }
module main_pcb() {
  color(C_PCB) difference() {
    mp_cube([mp_x0, mp_y0, mp_zp - pcb_t, mp_x0 + mp_w, mp_y0 + mp_d, mp_zp]);
    for (x = [mp_hole_in, mp_w - mp_hole_in], y = [mp_hole_in, mp_d - mp_hole_in])
      translate([mp_x0 + x, mp_y0 + y, mp_zp - pcb_t - 1]) cylinder(d = 3.2, h = pcb_t + 2, $fn = 20);
  }
  // Rev G: the posts are on the printed mounting plate (box_plate_body)
  // ESP32: 2 female headers 1×19 (J2 fixed, J3 one of two rows) + DevKitC board + WROOM + USB + EN/BOOT
  color(C_HDR) for (py = [9.5, 9.5 + 22.86]) mp_cube(mpbox(esp_x0 + 0.02, py - 1.27, esp_x0 + 48.26, py + 1.27, mp_zp, mp_zb));
  color(C_PCB_BLK) mp_cube(mpbox(esp_x0, esp_y0, esp_x0 + esp_len, esp_y0 + esp_wid, mp_zb, mp_zb + pcb_t));
  ym = esp_y0 + esp_wid / 2;
  xa = esp_x0 + esp_len;                              // board end at the antenna
  color(C_PCB_BLK) mp_cube(mpbox(xa - esp_mod[0], ym - esp_mod[1] / 2, xa, ym + esp_mod[1] / 2, mp_zb + pcb_t, mp_zb + pcb_t + 0.8));
  color(C_CAN_RF) mp_cube(mpbox(xa - esp_mod[0] + 0.5, ym - 8, xa - esp_mod[0] + 18.5, ym + 8, mp_zb + pcb_t + 0.8, mp_zb + pcb_t + 3.2));
  color(C_CAN_RF) mp_cube(mpbox(esp_x0 - 1.5, ym - 4, esp_x0 + 5, ym + 4, mp_zb + pcb_t, mp_zb + pcb_t + 2.7));   // USB
  color(C_HDR) for (dy = [-10.5, 7.5]) mp_cube(mpbox(esp_x0 + 9, ym + dy, esp_x0 + 12.5, ym + dy + 3, mp_zb + pcb_t, mp_zb + pcb_t + 1.5));
  // connectors: JST-XH 7 mm / pin headers 2.54
  for (c = mp_conn) {
    b = mp_fp(c);
    color(c[4] == "xh" ? C_JST : C_HDR) mp_cube(b);
    if (c[4] == "pin") color(C_BRASS) for (k = [0 : c[1] - 1])
      translate([mp_x0 + c[2] + k * 2.54, mp_y0 + mp_d - c[3], mp_zp]) cylinder(d = 0.7, h = 8, $fn = 8);
  }
  // U1 74HCT153 in a DIP-16 socket (capacitor C1 and the other passives are not drawn)
  color(C_HDR) mp_cube(mpbox(22.7, 43.38 - 1.4, 43.1, 51 + 1.4, mp_zp, mp_zp + 5));
  color([0.18, 0.18, 0.20]) mp_cube(mpbox(24.0, 43.38 + 0.4, 41.78, 51 - 0.4, mp_zp + 5, mp_zp + 8.3));
}
// shunt Ohmite 13FR010E: axial body Ø5.2 × 14.5 mm between +VIN (WAGO) and MD13S VIN+, sits in 2 cradles on the mounting plate
module shunt() {
  translate([shu_x, shu_y0, shu_z]) rotate([-90, 0, 0]) {
    color([0.88, 0.82, 0.68]) cylinder(d = shu_d, h = shu_l, $fn = 28);
    color([0.75, 0.75, 0.78]) for (z = [-shu_lead, shu_l]) translate([0, 0, z]) cylinder(d = 1.0, h = shu_lead, $fn = 10);
  }
}
module lm2596() {                            // LM2596 with voltmeter 66 × 35.6 (MEASURED), holes 60.0 × 29.3
  color(C_PCB_BLUE) difference() {
    cube([66, lm_wd, pcb_t]);
    for (x = [lm_hole_y, 66 - lm_hole_y], y = [lm_hole_z, lm_wd - lm_hole_z]) translate([x, y, -1]) cylinder(d = 3, h = pcb_t + 2, $fn = 16);
  }
  color(C_HDR) translate([18, 12, pcb_t]) cube([12, 12, 7]);                               // inductor
  color(C_HDR) translate([33, 4, pcb_t]) cube([10, 9, 4.5]);                               // LM2596S
  color([0.10, 0.10, 0.40]) for (y = [9, 27]) translate([8, y, pcb_t]) cylinder(d = 8, h = 11, $fn = 20);
  color(C_PCB_BLUE) translate([33, 22, pcb_t]) cube([9.5, 9.5, 10]);                        // trimmer
  color(C_BRASS) translate([37.75, 26.75, pcb_t + 10]) cylinder(d = 2.5, h = 1, $fn = 12);
  color(C_HDR) translate([45, 12, pcb_t]) cube([20, 12, 7]);                               // voltmeter
  color([0.90, 0.15, 0.10]) translate([46, 13.5, pcb_t + 7]) cube([18, 9, 0.3]);
}
module ina226() {                            // MEASURED 19 × 21: 4 Ø 3 holes on the left (IN+ IN+ IN− IN−), 8-pin header on the right
  color(C_PCB_TEAL) difference() {
    cube([ina_w, ina_l, pcb_t]);
    for (y = [3, 8, 13, 18]) translate([2.9, y, -1]) cylinder(d = 3, h = pcb_t + 2, $fn = 16);
  }
  color(C_HDR) translate([6.5, 7.5, pcb_t]) cube([3.2, 6.3, 0.8]);                         // shunt R100
  color(C_HDR) translate([9.5, 3, pcb_t]) cube([4, 5, 1.2]);                               // INA226
  color(C_HDR) translate([ina_w - 2.6, 1.5, pcb_t]) cube([2.5, ina_l - 3, 2.5]);           // 8-pin header
}
module md13s() {                             // Cytron MD13S 33.5 × 60.8 (color only for contrast)
  color(C_PCB_RED) cube([md_w, md_l, pcb_t]);
  color(C_TERM) translate([2, md_l - 9, pcb_t]) cube([md_w - 4, 8, 10]);                           // VB+ VB− MA MB
  // 2026-11-14 from a photo of the real unit: no heatsink. 2 capacitors 330 µF (Ø 10 × 10.5), 4 transistors, terminal block at the back.
  color(C_ALU) for (y = [33, 45]) translate([26.5, y, pcb_t]) cylinder(d = 10, h = 11, $fn = 32);   // height 11 MEASURED 2026-11-14
  color([0.12, 0.12, 0.13]) for (x = [9, 17], y = [31, 42]) translate([x - 3.2, y, pcb_t]) cube([6.4, 6.2, 2.3]);
  color(C_JST) translate([md_jst_x[0], 0.5, pcb_t]) cube([md_jst_x[1] - md_jst_x[0], 6, 6]);   // white connector DIR / PWM / NC / GND (position from the 2026-11-14 photo)
  color(C_HDR) for (x = [5, 24]) translate([x, 10, pcb_t]) cube([4, 4, 2]);
}
module wago415(dir = 1) {                    // WAGO 221-415 (datasheet): 30 × 18.8 × 8.4, long side along X, wire entries on side dir (+1 = +Y, -1 = -Y)
  color(C_WAGO, 0.9) translate([0, 0, 0]) cube([wg_l, wg_d, wg_h - 1.8]);
  color(C_WAGO_LEV) for (i = [0 : 4]) translate([2.4 + i * 5.45, 3, wg_h - 1.8]) cube([4.6, wg_d - 6, 1.8]);
  color([0.25, 0.25, 0.28]) for (i = [0 : 4]) translate([2.9 + i * 5.45, dir > 0 ? wg_d - 0.1 : -0.1, 1.6]) cube([3.6, 0.2, 3.2]);   // wire entries
}
// ============================================================ MOUNTING PLATE (2026-11-13, from the measured box, PART "box_plate")
// Printed 6.5 mm plate lying on the box FLOOR. Underneath it has 16 pockets for the floor posts (the top face is solid) and is fixed with 8
// M3 × 8 DIN 912 screws into the floor posts (bs_scr) through Ø 10 rings. Cutouts for the corner posts. Carries: main board posts (Ø 8.5, M3 inserts)
// and MD13S posts (Ø 8.5, M3 inserts, taller), 2 INA226 posts (M2 × 10 through the outer IN+ / IN− holes) + a rest under the pin header, an LM2596 riser on edge
// along Y (4 horizontal posts, M3 × 8), 2 cradles for the Ohmite 13FR010E shunt and 2 WAGO pockets. Printed in 2 parts on the MINI (bp_split_x).
// MD13S holes measured since 2026-11-13 (spacing 27.8 × 55.5, Ø 3.0). The value derived from the 2.54 grid did not fit the test frame.
bp_x0 = bw_x + bp_m;  bp_x1 = box_w - bw_x - bp_m;
bp_y0 = bw_y + bp_m;  bp_y1 = box_d - bw_y - bp_m;
bp_cut_m = 1.5;     // clearance of the cutouts to the corner posts
bp_corner_r = 6;    // 2026-11-13: the box has fillets in the corners (groove between post and wall) -> outer plate corners at the cutouts rounded R 6
bp_cut = [for (c = col_boxes) [c[0] - bp_cut_m, c[1] - bp_cut_m, c[3] + bp_cut_m, c[4] + bp_cut_m]];   // cutouts for the corner posts
lm_head_d  = 5.5;   // head of the M3 × 8 DIN 912 screw
lm_head_h  = 3.0;
lm_rel_d   = 7;     // relief under the heads of the lower LM2596 screws (head reaches below the plate top face)
bp_ins_d   = ins_m3_d;
bp_ins_post_d = 8.5;   // post with M3 insert (wall (8.5 − 4.0) / 2 = 2.25 mm)
bp_st_post_d  = 6;     // post for an M3 screw (2.5 pilot, the M3 × 8 DIN 912 machine screw cuts its own thread)
bp_st_pilot   = 2.5;
bp_lh = 0.2;            // slicer layer height
// 2026-11-13: loops for 2.5 mm cable ties: 8 × 3 × 3 mm arch with a 4 × 1.6 mm tunnel (4 mm bridge, no supports). [X, Y, wire direction]
bp_ties = [[33, 13, "x"], [25, 88, "x"], [145.4, 27, "y"], [145.4, 55, "y"], [137.5, 8, "x"], [188, 78, "y"]];   // 2026-11-14: strip P on part B, + corner of strip F and at the motor gland
bp_tie_l = 8;  bp_tie_w = 3;  bp_tie_h = 3;  bp_tie_tun = [4, 1.6];
function bp_tie_box(t) = t[2] == "x" ? [t[0] - bp_tie_l / 2, t[1] - bp_tie_w / 2, bp_top, t[0] + bp_tie_l / 2, t[1] + bp_tie_w / 2, bp_top + bp_tie_h]
                                      : [t[0] - bp_tie_w / 2, t[1] - bp_tie_l / 2, bp_top, t[0] + bp_tie_w / 2, t[1] + bp_tie_l / 2, bp_top + bp_tie_h];
module bp_tie(t) {
  translate([t[0], t[1], bp_top - 0.01]) rotate([0, 0, t[2] == "x" ? 0 : 90]) difference() {
    translate([-bp_tie_l / 2, -bp_tie_w / 2, 0]) cube([bp_tie_l, bp_tie_w, bp_tie_h + 0.01]);
    translate([-bp_tie_tun[0] / 2, -bp_tie_w, -1]) cube([bp_tie_tun[0], 2 * bp_tie_w, bp_tie_tun[1] + 1.01]);
  }
}
bp_split_gap = 0.15;    // 2026-11-13: each part is 0.15 mm shorter at the split joint (0.3 gap) so the parts do not push apart
bp_post_flare = 1.5;   // conical foot of the insert posts
bp_wg_wall = 1.2;   // end snap walls of the WAGO pocket (thickness at the top)
bp_wg_wall_b = 2.0; // thickness at the base (2026-11-13)
bp_wg_ww   = 14;    // wall width along Y (2026-11-13, was 10)
bp_wg_lip  = 0.6;   // 2026-11-13 from 0.8: a thicker wall bends less
//   // the lip overhangs the WAGO top edge by 0.8 mm (wall face is 0.3 mm from the WAGO)
bp_wg_lip_h = 1.1;  //   lip height (flat underside = holds, 45° top = lead-in ramp when snapping in)
bp_wg_lip_z = bp_top + wg_h + 0.2;   //   underside of the lip (0.2 mm above the WAGO)
// cradles for the Ohmite 13FR010E shunt (Ø5.2 × 14.5)
shu_cr_d    = 5.4;  // cradle Ø (Ø5.2 + 0.2)
shu_cr_thr  = 4.6;  // throat above the axis (< Ø5.2 -> snaps in)
shu_cr_wall = 1.6;  // cradle arms
shu_cr_w    = 3;    // cradle width (Y)
shu_cr_pitch = 8;   // spacing of the 2 cradles (≤ 8 mm, both on the 14.5 mm body)
shu_cr_y    = [for (s = [-1, 1]) shu_y0 + shu_l / 2 + s * shu_cr_pitch / 2];   // cradle axes (Y)
shu_cr_top  = shu_z + shu_cr_d / 2 + 0.6;
md_term     = [md_x0 + 2, md_y0 + md_l - 9, bp_top + md_so + pcb_t, md_x0 + md_w - 2, md_y0 + md_l - 1, bp_top + md_so + pcb_t + 10];   // MD13S terminal block (VB+ VB− MA MB)
// 2026-11-14 WIRE ZONES: free space in front of each terminal / connector for the ferrule or plug and the wire bend.
// No part of another group may enter a zone (assert below). Before, the model only checked parts touching, not room for cables.
md_tz       = 16.5;  // 2026-11-14 from 13.5 (3 mm saved at the connector), behind the MD13S terminal block (0.75 wire with ferrule: 8 mm straight + bend)
md_jz       = 10;    // in front of the white MD13S connector: MEASURED 7 mm (plug + bend), margin 3
md_term_x   = [24.5, 19.4, 14.3, 9.3];   // X of terminals +, −, MA, MB from the left MD13S edge (terminals to the back). MEASURED 2026-11-14: "+" 9 mm from the nearer edge, pitch 5.08 (4 terminals centered: (33.5 − 3 × 5.08) / 2 = 9.1)
md_term_z   = bp_top + md_so + pcb_t + 4;   // axis of the wire entry into the terminal block (PLACEHOLDER 4 mm above the board)
lm_tz       = 8;     // in front of the converter IN terminals and behind the OUT terminals (thin 0.5 wire with no ferrule collar, bend right at the terminal)
lm_term_z   = lm_z0 + lm_wd / 2;    // converter terminals are in the middle of the short edges (from a photo)
bp_mp_posts  = [for (x = [mp_hole_in, mp_w - mp_hole_in], y = [mp_hole_in, mp_d - mp_hole_in]) [mp_x0 + x, mp_y0 + y]];
bp_md_posts  = [for (x = [md_hole_ix, md_hole_ix + md_hole_px], y = [md_hole_iy, md_hole_iy + md_hole_py]) [md_x0 + x, md_y0 + y]];
bp_m3_posts  = concat(bp_mp_posts, bp_md_posts);
bp_ina_posts = [for (h = ina_holes) [ina_x0 + h[0], ina_y0 + h[1]]];
bp_ina_rest  = [ina_x0 + 3.5, ina_y0 + 1, ina_x0 + 6.5, ina_y0 + 8];   // 2026-11-14 rotated + shortened (a plate screw sits under the back of the INA226)   // INA226 rest between the chip and the pin header (X0, Y0, X1, Y1)
bp_ins_hole_l = ins_m3_l + 1.3;   // hole for the M3 × 5.7 insert + tip of the M3 × 8 screw (7.0 mm from the post top)
lm_holes = [for (y = [lm_hole_y, lm_l - lm_hole_y], z = [lm_hole_z, lm_wd - lm_hole_z]) [lm_y0 + y, lm_z0 + z]];   // [Y, Z] of the LM2596 holes
module bp_post(x, y, d, h, hole_d, hole_l) {
  translate([x, y, bp_top - 0.01]) difference() {
    cylinder(d = d, h = h + 0.01, $fn = 32);
    if (hole_l > 0) translate([0, 0, h - hole_l]) cylinder(d = hole_d, h = hole_l + 1, $fn = 24);
  }
}
module bp_shunt_clip(yc) {                   // shunt cradle (axis Y): block with a Ø5.4 bore and a 4.6 throat above the axis + 45° lead-in ramp -> snaps in
  r = shu_cr_d / 2;  xo = r + shu_cr_wall;
  translate([shu_x, yc - shu_cr_w / 2, 0]) difference() {
    translate([-xo, 0, bp_top - 0.01]) cube([2 * xo, shu_cr_w, shu_cr_top - bp_top + 0.01]);
    translate([0, -1, shu_z]) rotate([-90, 0, 0]) cylinder(d = shu_cr_d, h = shu_cr_w + 2, $fn = 36);
    translate([-shu_cr_thr / 2, -1, shu_z + sqrt(r * r - pow(shu_cr_thr / 2, 2))]) cube([shu_cr_thr, shu_cr_w + 2, 10]);   // throat
    translate([0, shu_cr_w + 1, 0]) rotate([90, 0, 0]) linear_extrude(shu_cr_w + 2)                                      // 45° lead-in ramp
      polygon([[-shu_cr_thr / 2, shu_cr_top - 0.9], [shu_cr_thr / 2, shu_cr_top - 0.9], [shu_cr_thr / 2 + 1, shu_cr_top + 0.1], [-shu_cr_thr / 2 - 1, shu_cr_top + 0.1]]);
  }
}
module bp_wago_pocket(y0) {
  x0 = wg_x0;  yw = y0 + wg_d / 2 - bp_wg_ww / 2;
  zt = bp_wg_lip_z + bp_wg_lip_h;
  // flexible end walls + lip over the top edge of the WAGO body (the WAGO is pushed in from above, the walls spread and the lips snap in)
  for (e = [0, 1]) {
    xi = e == 0 ? x0 - 0.3 : x0 + wg_l + 0.3;                   // inner wall face
    d  = e == 0 ? 1 : -1;                                        // direction toward the WAGO
    // 2026-11-13: wall wider (14 mm) and thicker at the base (2.0 -> 1.2 at the top) so it does not snap off at the base, it stays flexible at the top
    translate([0, yw + bp_wg_ww, 0]) rotate([90, 0, 0]) linear_extrude(bp_wg_ww)
      polygon([[xi, bp_top - 0.01], [xi, zt], [xi - d * bp_wg_wall, zt], [xi - d * bp_wg_wall_b, bp_top - 0.01]]);
    translate([0, yw + bp_wg_ww, 0]) rotate([90, 0, 0]) linear_extrude(bp_wg_ww)
      polygon([[xi - d * 0.01, bp_wg_lip_z], [xi + d * (0.3 + bp_wg_lip), bp_wg_lip_z], [xi - d * 0.01, bp_wg_lip_z + bp_wg_lip_h]]);
  }
  // low guide rails along the long sides (only 2 mm: the wire entries are higher)
  for (yy = [y0 - 0.3 - 1.2, y0 + wg_d + 0.3]) translate([x0 - 0.3, yy, bp_top - 0.01]) cube([wg_l + 0.6, 1.2, 2.01]);
}
module bp_outline_2d(dl = 0) {
  offset(delta = dl) offset(r = bp_corner_r, $fn = 48) offset(delta = -bp_corner_r) difference() {   // convex corners rounded R 6
    hull() for (x = [bp_x0 + 2, bp_x1 - 2], y = [bp_y0 + 2, bp_y1 - 2]) translate([x, y]) circle(r = 2, $fn = 24);
    for (c = bp_cut) translate([c[0], c[1]]) square([c[2] - c[0], c[3] - c[1]]);
  }
}
// 2026-11-14: raised 0.6 mm labels on the plate top face (what goes where). [text, X, Y, size, rotation]
bp_lbl = [["GND", wg_x0 + wg_l / 2, wg_y[0] - 5.5, 4, 0], ["+VIN", wg_x0 + wg_l / 2, wg_y[0] + wg_d + 6, 4, 0],
          ["IN", lm_pcb_x0 - 5, lm_y0 - 6, 4, 0], ["OUT", lm_pcb_x0 - 5.5, lm_y0 + lm_l + 5.5, 3.5, 0],
          ["+", md_x0 + md_term_x[0], md_y0 + md_l + 9, 4, 0], ["–", md_x0 + md_term_x[1], md_y0 + md_l + 9, 4, 0],
          ["MA", md_x0 + md_term_x[2], md_y0 + md_l + 13.3, 2.7, 0], ["MB", md_x0 + md_term_x[3] - 1.5, md_y0 + md_l + 9, 2.7, 0],
          ["IN–", shu_x + 7.2, shu_y0 - 0.5, 3, 90], ["IN+", shu_x + 7.2, shu_y0 + shu_l + 2, 3, 90],
          ["A", 62, 100, 5, 0], ["B", 190, 52, 5, 0], ["P", 58, 9, 4.5, 0], ["P", 160, 8.5, 4.5, 0], ["L", 8.2, 92, 4.5, 90]];
module bp_labels() {
  for (t = bp_lbl) translate([t[1], t[2], bp_top - 0.01]) rotate([0, 0, t[4]]) linear_extrude(0.61)
    text(t[0], size = t[3], halign = "center", valign = "center", font = "Arial:style=Bold");
}
module box_plate_body() {
  color(C_PLATE) difference() {
    union() {
      // plate with a stepped chamfer on the bottom edge (fillet between the box floor and wall)
      // 2026-11-13: smooth 45° chamfer in 0.1 mm steps (before: 3 steps of 0.5 mm = overhangs in the slicer)
      for (i = [0 : bp_chamf / 0.1 - 1]) translate([0, 0, box_floor + i * 0.1]) linear_extrude(0.11) bp_outline_2d(-(bp_chamf - i * 0.1));
      translate([0, 0, box_floor + bp_chamf]) linear_extrude(bp_t - bp_chamf) bp_outline_2d();
      // main board SKARSTA-MAIN and MD13S: Ø8.5 posts with M3 insert (M3 × 8 screw)
      for (p = bp_mp_posts) bp_post(p[0], p[1], bp_ins_post_d, bp_so, bp_ins_d, 0);
      for (p = bp_md_posts) bp_post(p[0], p[1], bp_ins_post_d, md_so, bp_ins_d, 0);
      // 2026-11-13: base of the insert posts flared by a 45° cone (Ø +3 mm over 1.5 mm height): the post perimeters bond better with the plate,
      //   clipped by the plate outline (MD13S post at the corner cutout)
      intersection() {
        union() for (p = bp_m3_posts) translate([p[0], p[1], bp_top - 0.01]) cylinder(d1 = bp_ins_post_d + 2 * bp_post_flare, d2 = bp_ins_post_d, h = bp_post_flare + 0.01, $fn = 32);
        translate([0, 0, bp_top - 1]) linear_extrude(bp_post_flare + 2) bp_outline_2d();
      }
      // INA226: 2 posts (M2 × 10 through the outer IN+ / IN− holes) + a rest under the module board between the chip and the pin header
      for (p = bp_ina_posts) bp_post(p[0], p[1], 5, ina_so, 1.8, 0);
      translate([bp_ina_rest[0], bp_ina_rest[1], bp_top - 0.01]) cube([bp_ina_rest[2] - bp_ina_rest[0], bp_ina_rest[3] - bp_ina_rest[1], ina_so + 0.01]);
      // LM2596 on edge along Y: 4 mm riser + 4 horizontal Ø6 posts (axis X) for M3 × 8 screws
      translate([lm_sx1 - lm_ris_t, lm_y0 - 0.5, bp_top - 0.01]) cube([lm_ris_t, lm_l + 1, lm_z0 + lm_wd - 1 - bp_top + 0.01]);
      // upper posts stick out 3 mm horizontally from the riser -> 45° gusset underneath (prints without supports), lower ones sit in the plate
      for (h = lm_holes) hull() {
        translate([lm_pcb_x1 - 0.01, h[0], h[1]]) rotate([0, 90, 0]) cylinder(d = bp_st_post_d, h = lm_post_l + 0.02, $fn = 28);
        translate([lm_sx1 - lm_ris_t - 0.01, h[0] - bp_st_post_d / 2, h[1] - bp_st_post_d / 2 - lm_post_l]) cube([0.02, bp_st_post_d, 0.01]);   // 2026-11-14 gusset under all 4 (the lower ones no longer sit in the plate)
      }
      // shunt: 2 cradles
      for (y = shu_cr_y) bp_shunt_clip(y);
      // WAGO: 2 pockets
      for (y = wg_y) bp_wago_pocket(y);
      for (t = bp_ties) bp_tie(t);   // cable tie loops
      bp_labels();                   // 2026-11-14 raised 0.6 mm labels
      // rings under the plate screw heads
      for (p = bs_scr) translate([p[0], p[1], bp_top - 0.01]) cylinder(d = bp_ring_d, h = bp_ring_z - bp_top + 0.01, $fn = 36);
    }
    // pockets for the 16 floor posts (from below, 0.5 mm roof)
    for (p = bs_xy) translate([p[0], p[1], box_floor - 1]) cylinder(d = bp_pk_d, h = bp_pk_h + 1, $fn = 36);
    // holes for the M3 × 8 screws into the floor posts
    // 2026-11-13 sacrificial bridges (Hydra Research): layer 1 above the pocket has a hole-width slot, layer 2 a square, then the round hole
    for (p = bs_scr) translate([p[0], p[1], 0]) {
      translate([0, 0, box_floor + bp_pk_h - 0.01]) linear_extrude(bp_lh + 0.01) intersection() { square([bp_pk_d, 3.4], center = true); circle(d = bp_pk_d - 0.1, $fn = 36); }
      translate([0, 0, box_floor + bp_pk_h + bp_lh - 0.01]) linear_extrude(bp_lh + 0.02) square(3.4, center = true);
      translate([0, 0, box_floor + bp_pk_h + 2 * bp_lh]) cylinder(d = 3.4, h = bp_ring_z - box_floor, $fn = 24);
    }
    // M3 insert holes (main board: 1.5 mm into the plate, MD13S: in the post only)
    for (p = bp_mp_posts) translate([p[0], p[1], bp_top + bp_so - bp_ins_hole_l]) cylinder(d = bp_ins_d, h = bp_ins_hole_l + 1, $fn = 24);
    for (p = bp_md_posts) translate([p[0], p[1], bp_top + md_so - bp_ins_hole_l]) cylinder(d = bp_ins_d, h = bp_ins_hole_l + 1, $fn = 24);
    // 2026-11-13: lead-in chamfer at the insert hole mouths: Ø 5.0 -> 4.0 over 0.6 mm, the Ø 4.6 insert centers itself
    for (p = bp_mp_posts) translate([p[0], p[1], bp_top + bp_so - 0.6]) cylinder(d1 = bp_ins_d, d2 = bp_ins_d + 1, h = 0.61, $fn = 24);
    for (p = bp_md_posts) translate([p[0], p[1], bp_top + md_so - 0.6]) cylinder(d1 = bp_ins_d, d2 = bp_ins_d + 1, h = 0.61, $fn = 24);
    // INA226: M2 × 10 through the post and the plate
    for (p = bp_ina_posts) translate([p[0], p[1], box_floor - 1]) cylinder(d = 1.8, h = bp_t + ina_so + 2, $fn = 16);
    // LM2596: Ø2.5 pilot holes through the post and the riser (axis X)
    for (h = lm_holes) translate([lm_pcb_x1 - 0.5, h[0], h[1]]) rotate([90, 0, 90]) linear_extrude(lm_post_l + lm_ris_t + 1.5) teardrop_2d(bp_st_pilot, fn = 20);   // teardrop, tip up
    // relief under the heads of the lower LM2596 screws (the head is on the component side, reaches below the plate top face)
    // 2026-11-14: slot for the LM2596 bottom edge and the screw head relief dropped (module hangs 2.5 mm above the plate on its 4 screws only)
  }
}
// ---- mounting plate checks
bp_scr_m3 = 8;      // M3 × 8 screws into the inserts (main board, MD13S): PCB 1.6 + 6.4 mm
bp_st_scr = 8;      // M3 × 8 DIN 912 screws (LM2596): PCB 1.6 + 6.4 mm into the post and riser (7 mm)
bs_tip    = bp_ring_z - 8;                         // tip of the M3 × 8 plate screw (head on the ring)
bs_eng    = box_floor + bs_h - bs_tip;             // engagement in the floor post hole
function dmin(a, b) = min([for (p = a, q = b) norm([p[0] - q[0], p[1] - q[1]])]);
assert((bp_ins_post_d - bp_ins_d) / 2 >= 2 && (bp_st_post_d - bp_st_pilot) / 2 >= 1.2, "mounting plate: post wall around the insert < 2 mm / around the pilot hole < 1.2 mm");
assert(bp_scr_m3 - pcb_t <= bp_ins_hole_l - 0.3 && bp_scr_m3 - pcb_t >= 3, "mounting plate: M3 × 8 screw bottoms out in the insert hole / engages less than 3 mm");
assert(bp_top + bp_so - bp_ins_hole_l >= box_floor + 2, "main board: less than 2 mm of plate left under the insert hole");
assert(mp_zp - pcb_t - (bp_ring_z + 3) >= 2.5 - 0.001, str("main board: only ", mp_zp - pcb_t - (bp_ring_z + 3), " mm above the plate screw heads (soldered leads, min 2.5)"));
assert(md_so >= bp_ins_hole_l + 1, "MD13S: the insert hole must end at least 1 mm above the plate (the front posts sit over floor post pockets)");
assert(dmin(bp_mp_posts, bs_xy) >= bp_ins_d / 2 + bp_pk_d / 2 + 1, "main board: insert post sits over a floor post pocket");
assert(dmin(bp_ina_posts, bs_xy) >= 1.8 / 2 + bp_pk_d / 2 + 1, "INA226: M2 screw hole runs into a floor post pocket");
assert(10 - pcb_t <= bp_t + ina_so - 0.5, "INA226: M2 × 10 screw is longer than the through hole in the post and plate");
assert(bp_st_scr - pcb_t <= lm_post_l + lm_ris_t, "LM2596: screw is longer than post + riser");
assert(lm_post_l >= 2.5, "LM2596: posts shorter than 2.5 mm (soldered leads on the back of the module)");
assert(lm_z0 + lm_hole_z - lm_head_d / 2 >= bp_top + 0.5, "LM2596: lower screw head hits the plate");
assert(bs_tip >= box_floor + 0.2 && bs_eng >= 4, str("plate screw M3 × 8: tip ", bs_tip, " (hole bottom ", box_floor, "), engagement ", bs_eng, " mm"));
assert(len([for (p = bs_scr) if (len([for (q = bs_xy) if (norm([p[0] - q[0], p[1] - q[1]]) < 0.01) 1]) == 0) 1]) == 0, "plate screw not on a floor post");
assert(len([for (p = bs_scr) if (p[0] < bp_split_x) 1]) >= 3 && len([for (p = bs_scr) if (p[0] > bp_split_x) 1]) >= 3, "each plate part needs at least 3 screws");
assert(dmin(bs_xy, [[bp_split_x, 0]]) >= 0 && min([for (p = bs_xy) abs(p[0] - bp_split_x)]) >= bp_pk_d / 2 + 2, "plate split cut runs through a floor post pocket");
assert(shu_cr_pitch <= 8 && shu_cr_y[0] - shu_cr_w / 2 >= shu_y0 + 1 && shu_cr_y[1] + shu_cr_w / 2 <= shu_y0 + shu_l - 1
       && shu_cr_thr < shu_d && shu_cr_d > shu_d, "shunt: cradles are not on the 14.5 mm body / throat does not hold");
shu_lead_box = [shu_x - 0.5, shu_y0 - shu_lead, shu_z - 0.5, shu_x + 0.5, shu_y0 + shu_l + shu_lead, shu_z + 0.5];
shu_term_gap = box_gap(shu_lead_box, md_term);
assert(shu_term_gap >= 4, str("shunt: leads are ", shu_term_gap, " mm from the MD13S terminal block (min 4)"));
assert(bp_wg_lip_z + bp_wg_lip_h - bp_top <= 10 && wg_x0 + bp_wg_lip <= wg_x0 + 2.4 - 1 && wg_x0 + wg_l - bp_wg_lip >= wg_x0 + 2.4 + 4 * 5.45 + 4.6 + 0.3,
       "WAGO: lip reaches into the levers");
assert(fuse_z - fu_env_r >= bp_wg_lip_z + bp_wg_lip_h + 2, "WAGO: pocket lip is closer than 2 mm to the fuse body");
echo(str("2026-11-13 mounting plate ", bp_t, " mm on the floor (top face z ", bp_top, "), 16 pockets Ø", bp_pk_d, ", 8 screws M3×8 into the floor posts (tip ",
         bs_tip, ", engagement ", bs_eng, " mm), part A X ", bp_x0, "..", bp_split_x, " / part B X ", bp_split_x, "..", bp_x1, ". Posts: main board ", bp_so,
         " / MD13S ", md_so, " / INA226 ", ina_so, " mm. LM2596 on edge X ", lm_pcb_x0 - lm_comp, "..", lm_sx1, " Y ", lm_y0, "..", lm_y0 + lm_l,
         " Z ", lm_z0, "..", lm_z0 + lm_wd, ". Shunt Y ", shu_y0, "..", shu_y0 + shu_l, " (leads to the MD13S terminal block ", shu_term_gap, " mm)"));
// print: plate bottom down at the origin, part "A" / "B" = left / right half for the Prusa MINI (180 × 180)
module print_box_plate(part = "all") {
  translate([-bp_x0, -bp_y0, -box_floor]) intersection() {
    box_plate_body();
    if (part == "A") translate([-1, -1, -1]) cube([bp_split_x - bp_split_gap + 1, box_d + 2, 60]);
    else if (part == "B") translate([bp_split_x + bp_split_gap, -1, -1]) cube([box_w, box_d + 2, 60]);
    else translate([-1, -1, -1]) cube([box_w + 2, box_d + 2, 60]);
  }
}
// 1:1 paper template (top view of the mounting plate): outline, floor post pockets, screws, module outlines and holes
module box_template() {
  difference() {
    bp_outline_2d();
    bp_outline_2d(-0.4);
  }
  translate([bp_split_x - 0.15, bp_y0]) square([0.3, bp_y1 - bp_y0]);                                   // split line between parts A / B
  for (p = bs_xy) translate(p) difference() { circle(d = bs_d, $fn = 48); circle(d = bs_d - 0.6, $fn = 48); }   // floor posts
  for (p = bs_scr) translate(p) { circle(d = 2.4, $fn = 24); difference() { circle(d = bp_ring_d, $fn = 48); circle(d = bp_ring_d - 0.5, $fn = 48); } }
  module frame(x0, y0, w, h) translate([x0, y0]) difference() { square([w, h]); translate([0.3, 0.3]) square([w - 0.6, h - 0.6]); }
  module hole(p, d) translate(p) difference() { circle(d = d, $fn = 36); circle(d = d - 0.5, $fn = 36); }
  frame(mp_x0, mp_y0, mp_w, mp_d);
  for (p = bp_mp_posts) { hole(p, 3.2); hole(p, bp_ins_post_d); }
  frame(md_x0, md_y0, md_w, md_l);
  for (p = bp_md_posts) { hole(p, md_hole_d); hole(p, bp_ins_post_d); }
  frame(ina_x0, ina_y0, ina_w, ina_l);
  for (y = [3, 8, 13, 18]) hole([ina_x0 + ina_w - 2.9, ina_y0 + y], 3);
  frame(lm_pcb_x0 - lm_comp, lm_y0, lm_sx1 - (lm_pcb_x0 - lm_comp), lm_l);                               // LM2596 on edge (footprint)
  translate([lm_pcb_x0, lm_y0]) square([pcb_t, lm_l]);
  for (y = wg_y) frame(wg_x0, y, wg_l, wg_d);
  translate([shu_x - shu_d / 2, shu_y0]) frame(0, 0, shu_d, shu_l);
  translate([lm_pcb_x0 - lm_comp + 1, lm_y0 + lm_l / 2]) rotate(90) text("LM2596", size = 4, halign = "center", font = "Arial:style=Bold");
  translate([mp_x0 + mp_w / 2, mp_y0 + mp_d / 2]) text("MAIN BOARD", size = 4.5, halign = "center", font = "Arial:style=Bold");
  translate([md_x0 + md_w / 2, md_y0 + 30]) text("MD13S", size = 4.5, halign = "center", font = "Arial:style=Bold");
  translate([ina_x0 + ina_w / 2, ina_y0 + ina_l + 2]) text("INA226", size = 3, halign = "center");
  for (i = [0 : 1]) translate([wg_x0 + wg_l / 2, wg_y[i] + wg_d / 2 - 1.5]) text(i == 0 ? "WAGO GND" : "WAGO +VIN", size = 3, halign = "center");
  translate([bp_x0 + 40, bp_y0 - 6]) text("WALL P", size = 4, halign = "center", font = "Arial:style=Bold");
  translate([bp_x0 - 3, box_d / 2]) rotate(90) text("WALL L", size = 4, halign = "center", font = "Arial:style=Bold");
  translate([bp_split_x + 2, bp_y1 - 6]) text("A | B", size = 3);
  // 100 mm scale bar (check with a ruler after printing)
  translate([bp_x0, -14]) { square([100, 0.4]); for (x = [0 : 10 : 100]) translate([x - 0.2, 0]) square([0.4, x % 50 == 0 ? 4 : 2]); }
  translate([bp_x0 + 102, -14]) text("100 mm (print at 100 %, no scaling)", size = 3);
  translate([bp_x0, -22]) text(str("Box ", box_w, " × ", box_d, ": mounting plate 1:1, top view (lid up). Ring = floor post, double ring with dot = M3 × 8 screw into the post."), size = 2.8);
}
// mounting plate test frame (2026-11-13): only a 1 mm skeleton (5 layers), not a solid floor. Frame around the plate edge (cutouts in the corners),
// a crossbar at the A | B split, rings around the 16 floor post holes (the posts must pass through) and on part B 4 Ø 2.6 × 3 mm pins
// to check the MD13S holes (the only ones that were just calculated), joined by crossbars. Letters P and L on the frame.
bt_t   = 1.0;
bt_pin = 2.6;
bt_rim = 6;      // frame width around the edge
bt_bar = 3;      // crossbar width
// the front MD13S holes are above floor posts (the frame has a hole there) -> the MD13S pins are offset to the side, they only check the hole spacing
bt_md_off = [-2, 10.3];   // 2026-11-13 moved from 9.5 after measuring the MD13S holes (a pin must not sit over a floor post hole)
bt_pins   = [for (p = bp_md_posts) p + bt_md_off];   // MD13S only: the main board comes from our own KiCad design (exact), the INA226 is measured
assert(dmin(bt_pins, bs_xy) >= bp_pk_d / 2 + bt_pin / 2 + 0.5, str("test frame: pin over a floor post hole (", dmin(bt_pins, bs_xy), ")"));
module bt_bar2d(a, b, w = bt_bar) { hull() { translate(a) circle(d = w, $fn = 16); translate(b) circle(d = w, $fn = 16); } }
module box_plate_test_2d() {
  difference() {
    intersection() { bp_outline_2d(); union() {
      difference() { bp_outline_2d(); bp_outline_2d(-bt_rim); }                                   // frame
      translate([bp_split_x - bt_rim / 2, bp_y0]) square([bt_rim, bp_y1 - bp_y0]);                 // crossbar at the split
      for (p = bs_xy) translate(p) circle(d = bp_pk_d + 4, $fn = 48);                              // rings around the floor posts
      // MD13S pins: pads + rectangle of crossbars + 2 crossbars to the frame (right) and to the split crossbar (left)
      for (p = bt_pins) translate(p) circle(d = 6, $fn = 24);
      for (k = [[0, 1], [1, 3], [3, 2], [2, 0]]) bt_bar2d(bt_pins[k[0]], bt_pins[k[1]]);
      for (p = [bt_pins[2], bt_pins[3]]) bt_bar2d(p, [bp_x1 - 1, p[1]]);
      for (p = [bt_pins[0], bt_pins[1]]) bt_bar2d(p, [bp_split_x, p[1]]);
      translate([bt_pins[0][0] + 1, bt_pins[0][1] + 3.5]) square([bt_pins[2][0] - bt_pins[0][0] - 2, 6]);   // pad under the MD13S label
    } }
    for (p = bs_xy) translate(p) circle(d = bp_pk_d, $fn = 36);                                    // holes for the floor posts
  }
}
module box_plate_test_body() {
  color(C_PLATE) {
    translate([0, 0, box_floor]) linear_extrude(bt_t) box_plate_test_2d();
    for (p = bt_pins) translate([p[0], p[1], box_floor + bt_t - 0.01]) cylinder(d = bt_pin, h = 3, $fn = 20);   // the MD13S board is 1.6 mm
    translate([30, bp_y0 + 0.8, box_floor + bt_t - 0.01]) linear_extrude(0.6) text("P", size = 4.5, halign = "center", font = "Arial:style=Bold");
    translate([bp_x0 + bt_rim / 2, (bs_col_y[0] + bs_col_y[1]) / 2, box_floor + bt_t - 0.01]) linear_extrude(0.6) text("L", size = 4.5, halign = "center", valign = "center", font = "Arial:style=Bold");   // on the frame between the holes
    translate([(bt_pins[0][0] + bt_pins[2][0]) / 2, bt_pins[0][1] + 4.8, box_floor + bt_t - 0.01]) linear_extrude(0.6) text("MD13S", size = 3.5, halign = "center", font = "Arial:style=Bold");
  }
}
module print_box_plate_test(part = "all") {
  translate([-bp_x0, -bp_y0, -box_floor]) intersection() {
    box_plate_test_body();
    if (part == "A") translate([-1, -1, -1]) cube([bp_split_x + 1, box_d + 2, 60]);
    else if (part == "B") translate([bp_split_x, -1, -1]) cube([box_w, box_d + 2, 60]);
    else translate([-1, -1, -1]) cube([box_w + 2, box_d + 2, 60]);
  }
}
// 2026-11-13: small test coupon for the MD13S holes only (PART "box_md_test"): 4 pins at the real hole spacing on a stiff 1.2 mm frame
// (5 mm crossbars + 2 diagonals so the frame does not flex and hide a spacing error). Pin Ø 2.6 × 3.5 with a chamfered tip.
bmt_t = 1.2;  bmt_bar = 5;  bmt_pin_h = 3.5;   // the diagonals hold the shape in plane, 1.2 thickness is enough
module box_md_test() {
  q = bp_md_posts;   // order: [x0,y0], [x0,y1], [x1,y0], [x1,y1]
  translate([-q[0][0] + 5, -q[0][1] + 5, 0]) {
    linear_extrude(bmt_t) {
      for (p = q) translate(p) circle(d = 7, $fn = 32);
      for (k = [[0, 1], [1, 3], [3, 2], [2, 0]]) bt_bar2d(q[k[0]], q[k[1]], bmt_bar);
      for (k = [[0, 3], [1, 2]]) bt_bar2d(q[k[0]], q[k[1]], 4);
    }
    for (p = q) translate([p[0], p[1], bmt_t - 0.01]) {
      cylinder(d = bt_pin, h = bmt_pin_h - 0.5, $fn = 20);
      translate([0, 0, bmt_pin_h - 0.5]) cylinder(d1 = bt_pin, d2 = 1.8, h = 0.5, $fn = 20);
    }
    translate([(q[0][0] + q[2][0]) / 2, q[0][1] + 0.3, bmt_t - 0.01]) linear_extrude(0.6) text("MD13S", size = 3, halign = "center", valign = "center", font = "Arial:style=Bold");
  }
}
// 2026-11-14: WIRES INSIDE THE BOX (only for the picture and route checks, not for printing).
// zf = low, just above the mounting plate, upper level = above the modules. Colors: red +20 V, black GND, brown / blue motor and K2,
// orange +5 V, yellow / green signals, gray shielded cables.
show_wires = true;
C_W_P = [0.80, 0.10, 0.10];  C_W_N = [0.06, 0.06, 0.06];  C_W_BR = [0.45, 0.25, 0.10];  C_W_BL = [0.15, 0.35, 0.80];
C_W_5V = [0.95, 0.55, 0.10]; C_W_SIG = [0.95, 0.85, 0.15]; C_W_I2C = [0.20, 0.65, 0.30]; C_W_KEL = [0.60, 0.30, 0.75];
function wg_pole(i) = wg_x0 + 4.7 + i * 5.45;          // WAGO pole axis (X)
function md_tx(i) = md_x0 + md_term_x[i];              // MD13S terminal axis: 0 +, 1 −, 2 MA, 3 MB
module box_wires() {
  zf = bp_top + 1.6;  zw = bp_top + 3.2;  ya = wg_y[0] + wg_d;  yb = wg_y[1];   // WAGO channel ya..yb
  xe = wg_x0 + wg_l + 2.2;                             // exit from the channel (between WAGO and LM2596)
  zo = bp_wg_lip_z + bp_wg_lip_h + 1.8;                // above the WAGO +VIN end wall
  yt = md_y0 + md_l;                                   // MD13S edge with the terminal block
  yr = box_d - bw_y - 3;                               // channel along the back wall (behind the INA226)
  yg = wg_y[0];                                        // WAGO GND wire entries (toward wall P)
  // W1: WAGO +VIN (channel) -> exit to the right above the WAGO GND end wall -> front strip F -> strip P -> behind the INA226 -> rear shunt lead
  cable([[wg_pole(4), yb, zw], [wg_pole(4), yb - 4, zw], [xe, yb - 5, zo], [xe, 36, zo], [xe + 0.5, 22, zf + 3], [48, 6, zf], [100, 5.2, zf], [139, 5.2, zf],
         [144.5, 12, zf], [144.5, 60, zf], [145.5, 100, zf], [149, yr, zf], [168, yr, zf], [shu_x, yr - 0.5, shu_z], [shu_x, shu_y0 + shu_l + shu_lead, shu_z]], 2.3, C_W_P, 2);
  // W3: WAGO GND (entries toward wall P) -> straight into front strip F next to W1 -> zone behind the terminal block -> "−" terminal
  cable([[wg_pole(4), yg, zw], [wg_pole(4), yg - 6, zw], [40, 13, zf], [48, 8, zf], [100, 7.6, zf], [137, 7.6, zf],
         [142, 13, zf], [142, 60, zf], [143, 72, zf], [150, yt + 9, zf], [md_tx(1) - 4, yt + 9, zf + 2], [md_tx(1), yt + 7, md_term_z], [md_tx(1), yt - 1, md_term_z]], 2.3, C_W_N, 2);
  // W2 is not soldered: the front SHUNT LEAD (Ø 1 wire, not trimmed, in sleeving) bends up and goes straight into the MD13S "+" terminal
  cable([[shu_x, shu_y0, shu_z], [shu_x, shu_y0 - 5, shu_z + 1], [md_tx(0), yt + 6, md_term_z], [md_tx(0), yt - 1, md_term_z]], 1.4, C_W_P, 2);
  // W4 Kelvin: shunt leads right at the body -> INA226 IN+ / IN− holes
  cable([[shu_x, shu_y0 + shu_l + 1.5, shu_z], [shu_x - 5, shu_y0 + shu_l + 2.5, shu_z + 3], [ina_x0 + ina_w - 2.9, ina_y0 + ina_l - 5.5, bp_top + ina_so + pcb_t]], 1.2, C_W_KEL, 2);
  cable([[shu_x, shu_y0 - 1.5, shu_z], [shu_x - 5, shu_y0 - 1, shu_z + 3], [ina_x0 + ina_w - 2.9, ina_y0 + 5.5, bp_top + ina_so + pcb_t]], 1.2, C_W_KEL, 2);
  // W5 (+): WAGO +VIN channel -> exit to the right -> converter IN+ terminal.  W6 (−): WAGO GND from the front -> converter IN− terminal
  cable([[wg_pole(3), yb, zw], [wg_pole(3), yb - 4, zw + 1], [xe - 1.5, yb - 5, zo + 3], [xe - 1.5, 36, zo + 3], [45, 9, lm_term_z - 4], [lm_pcb_x0 - 4, lm_y0 - 5, lm_term_z], [lm_pcb_x0 - 4, lm_y0 + 2, lm_term_z]], 2.0, C_W_P, 2);
  cable([[wg_pole(3), yg, zw], [wg_pole(3), yg - 6, zw + 1], [38, 12, zf + 5], [46, 7.5, lm_term_z - 3], [lm_pcb_x0 - 8, lm_y0 - 5, lm_term_z], [lm_pcb_x0 - 8, lm_y0 + 2, lm_term_z]], 2.0, C_W_N, 2);
  // W7: converter OUT terminals -> J11 on the left edge of the main board (below the USB plug zone)
  for (k = [0, 1]) cable([[lm_pcb_x0 - 4 - 4 * k, lm_y0 + lm_l - 2, lm_term_z], [lm_pcb_x0 - 4 - 4 * k, lm_y0 + lm_l + 5, lm_term_z - 4], [lm_pcb_x0 + 2, lm_y0 + lm_l + 4.5 + 2 * k, mp_zp - 4],
         [lm_sx1 + 1.5, lm_y0 + lm_l + 3 + 2 * k, mp_zp - 4], [mp_x0 + 1.5, mp_y0 + 59 - 5 * k, mp_zp - 3], [mp_x0 + 3.6, mp_y0 + 59 - 5 * k, mp_zp + 0.5]], 2.0, k == 0 ? C_W_5V : C_W_N, 2);
  // K1 −: PSU cable gland -> WAGO GND pole 1 (from the front).  K2: J9 cable gland -> fuse (brown) and WAGO +VIN pole 1 in the channel (blue)
  cable([[bw_x + 3, jack_y, jack_z], [8, 30, 24], [14, 24, 22], [wg_pole(1), yg - 7, zw + 2], [wg_pole(1), yg, zw]], 2.3, C_W_N, 2);
  cable([[bw_x + 3, gl9_y, gl9_z], [10, 76, gl9_z + 6], [bw_x + fu_in + 4, fuse_y + 6, fuse_z + 5], [bw_x + fu_in - 8, fuse_y, fuse_z + 6]], 2.3, C_W_BR, 2);
  cable([[bw_x + 3, gl9_y, gl9_z], [6.5, 78, 24], [6.5, 54, 17], [10, 49, zw + 2], [wg_pole(2), yb - 9, zw + 1], [wg_pole(2), yb, zw]], 2.3, C_W_BL, 2);
  // K4 motor: cable gland in the right wall -> above the shunt -> MA / MB terminals from behind
  for (k = [0, 1]) cable([[box_w - bw_x - 3, gl_y[1], gl_zl], [box_w - bw_x - 12, gl_y[1], gl_zl + 1], [md_tx(2 + k) + 6, yt + 9.5 - 2.5 * k, gl_zl + 1], [md_tx(2 + k), yt + 7, md_term_z + 1],
         [md_tx(2 + k), yt - 1, md_term_z]], 2.3, k == 0 ? C_W_BR : C_W_BL, 2);
  // W8: main board H2 -> forward along strip P -> white MD13S connector (from the front)
  for (k = [0, 1]) cable([[mp_x0 + 63.5 + 2.54 * k, mp_y0 + mp_d - 42.5, mp_zp + 9], [140.5 + k, mp_y0 + mp_d - 44, mp_zp + 6], [146.5 + k, 55, zf + 3], [146.5 + k, 12 - 2 * k, zf + 3],
         [md_x0 + md_jst_x[0] + 4 + 3 * k, 6.5, md_term_z - 1], [md_x0 + md_jst_x[0] + 4 + 3 * k, md_y0 + 1, md_term_z - 1]], 1.3, C_W_SIG, 2);
  // W9: INA226 header -> above strip P (clear of the antenna) -> main board H3
  for (k = [0 : 3]) cable([[ina_x0 + 1.3, ina_y0 + 6 + 2.54 * k, bp_top + ina_so + pcb_t + 13], [ina_x0 - 1, ina_y0 - 6, bp_top + ina_so + pcb_t + 17], [147.5, 66, mp_zp + 14], [143, 36, mp_zp + 12],
         [mp_x0 + 58 + 2.54 * k, mp_y0 + mp_d - 85.5, mp_zp + 9]], 1.3, C_W_I2C, 2);
  // K5 encoder and K7 bottom limit switch: from the cable glands at the upper level above the MD13S to J2 and J4
  zu = bp_top + md_so + pcb_t + 16;   // above the MD13S capacitors (11 mm, measured) with margin
  cable([[box_w - bw_x - 3, gl_y[0], gl_zl], [box_w - bw_x - 9, gl_y[0], gl_zl + 3], [176, gl_y[0], zu], [150, 34, zu], [mp_x0 + 62, mp_y0 + mp_d - 77, mp_zp + 12], [mp_x0 + 62, mp_y0 + mp_d - 77, mp_zp + 6]], 4.5, C_WIRE_ENC, 2);
  cable([[box_w - bw_x - 3, gl_y[2], gl_zl], [box_w - bw_x - 9, gl_y[2], gl_zl + 3], [176, gl_y[2] - 2, zu], [150, 50, zu], [mp_x0 + 63, mp_y0 + mp_d - 60, mp_zp + 12], [mp_x0 + 63, mp_y0 + mp_d - 60, mp_zp + 6]], 4.0, C_WIRE_SW, 2);
  // 2026-11-14: cable ends OUTSIDE the box (45 mm past the wall) so the picture shows which cable leaves where
  wo = 45;
  for (i = [0 : 2]) cable([[box_w - bw_x - 3, gl_y[i], gl_zl], [box_w + 10, gl_y[i], gl_zl], [box_w + wo, gl_y[i], gl_zl]], [4.5, 5.8, 4.0][i], [C_WIRE_ENC, C_W_N, C_WIRE_SW][i], 0);
  for (i = [0 : 1]) cable([[g8_x[i], bw_y + 2, g8_z], [g8_x[i], -10, g8_z], [g8_x[i], -wo, g8_z]], [4.8, 4.0][i], [C_WIRE_ENC, C_WIRE_SW][i], 0);
  color([0.25, 0.25, 0.27]) translate([box_w + gl_out + 2, gl_y[1], gl_zl]) rotate([0, 90, 0]) cylinder(d = 17, h = 21, $fn = 32);   // ZCAT2017-0930 ferrite OUTSIDE past the motor cable gland
  cable([[bw_x + 3, jack_y, jack_z], [-10, jack_y, jack_z], [-wo, jack_y, jack_z]], 3.5, C_WIRE_DC, 0);
  cable([[bw_x + 3, gl9_y, gl9_z], [-10, gl9_y, gl9_z], [-wo, gl9_y, gl9_z]], 6.0, C_W_N, 0);
  // K3: J8B and J8A -> cable glands in wall P
  cable([[mp_x0 + 19, mp_y0 + mp_d - 95.5, mp_zp + 6], [mp_x0 + 19, mp_y0 + 3, mp_zp + 11], [g8_x[0], bw_y + 6, g8_z + 1], [g8_x[0], bw_y + 2, g8_z]], 4.8, C_WIRE_ENC, 2);
  cable([[mp_x0 + 39, mp_y0 + mp_d - 95.5, mp_zp + 6], [mp_x0 + 39, mp_y0 + 3, mp_zp + 11], [g8_x[1], bw_y + 6, g8_z + 1], [g8_x[1], bw_y + 2, g8_z]], 4.0, C_WIRE_SW, 2);
}
module enclosure(lid = true, hangers = false) {
  box_shell();
  if (show_wires) box_wires();
  panel_left();
  box_plate_body();                                             // printed mounting plate on the floor (pockets for the floor posts)
  main_pcb();                                                   // 70 × 100 mm + ESP32-DevKitC
  translate([lm_pcb_x1, lm_y0 + lm_l, lm_z0]) rotate([0, 0, -90]) rotate([90, 0, 0]) lm2596();   // LM2596 on edge along Y, components toward −X
  translate([ina_x0 + ina_w, ina_y0 + ina_l, bp_top + ina_so]) rotate([0, 0, 180]) ina226();
  translate([md_x0, md_y0, bp_top + md_so]) md13s();
  shunt();
  for (i = [0 : 1]) translate([wg_x0, wg_y[i], bp_top]) wago415(-1);          // 2026-11-14: front GND ★ entries toward wall P, rear +VIN entries into the channel
  for (i = [0 : len(gl_y) - 1]) translate([box_w, gl_y[i], gl_zl]) rotate([0, 90, 0]) { if (gl_type[i] == "M12") m12(); else pg7(); }
  for (i = [0 : len(g8_x) - 1]) translate([g8_x[i], 0, g8_z]) rotate([90, 0, 0]) { if (g8_type[i] == "M12") m12(w = bw_y); else pg7(w = bw_y); }
  color(C_BTN) for (p = bs_scr) translate([p[0], p[1], bp_ring_z]) cylinder(d = 5.5, h = 3, $fn = 16);   // plate screw heads
  box_screws();
  if (lid) box_lid();
}

// ---- collision check in the box (axis-aligned envelopes in box coordinates, gap = shortest distance, 0 = touch / overlap)
// item = [name, group, type (0 = part, 1 = inner cable gland nut, 2 = part outside the wall), box [x0, y0, z0, x1, y1, z1]]
ko_ant     = [mp_x0 + 70, mp_y0 + 64, mp_zp + 1.4, mp_x0 + 77, mp_y0 + 92, mp_zp + 8.4];   // ESP32 antenna (overhangs the right edge of the board)
mp_esp_z0  = mp_zb;
mp_esp_top = mp_zb + pcb_t + 3.2;                      // ESP32 top (WROOM shield can)
wz_items = [   // [name, group, box]
  ["wire zone: MD13S terminal block", "md", [md_x0, md_y0 + md_l, bp_top, md_x0 + md_w, md_y0 + md_l + md_tz, bp_top + md_so + pcb_t + 12]],
  ["wire zone: MD13S connector", "md", [md_x0 + md_jst_x[0] - 2, md_y0 - md_jz, bp_top + md_so + pcb_t, md_x0 + md_jst_x[1] + 2, md_y0, bp_top + md_so + pcb_t + 8]],
  ["wire zone: LM2596 IN", "lm", [lm_pcb_x0 - 10, lm_y0 - lm_tz, lm_term_z - 5, lm_pcb_x0, lm_y0, lm_term_z + 5]],
  ["wire zone: LM2596 OUT", "lm", [lm_pcb_x0 - 10, lm_y0 + lm_l, lm_term_z - 5, lm_pcb_x0, lm_y0 + lm_l + lm_tz, lm_term_z + 5]],
  ["wire zone: in front of WAGO GND", "w1", [wg_x0 + 2.9, wg_y[0] - 8, bp_top, wg_x0 + wg_l, wg_y[0], bp_top + 12]],
  ["wire zone: WAGO channel", "w1", [wg_x0, wg_y[0] + wg_d, bp_top, wg_x0 + wg_l, wg_y[1], bp_top + 12]],
  ["wire zone: WAGO channel exit", "w1", [wg_x0 + wg_l + 0.3, wg_y[0] + wg_d - 2, bp_top, lm_pcb_x0 - lm_comp, wg_y[1] + 2, bp_top + 12]]];
lm_box     = [lm_pcb_x0 - lm_comp, lm_y0 - 0.5, lm_z0, lm_sx1, lm_y0 + lm_l + 0.5, lm_z0 + lm_wd];   // LM2596 + components + riser
function pg_in(i)  = let(r = gl_r(i)) [box_w - bw_x - 3, gl_y[i] - r, gl_zl - r, box_w - bw_x, gl_y[i] + r, gl_zl + r];
function pg_out(i) = let(r = gl_r(i)) [box_w, gl_y[i] - r, gl_zl - r, box_w + 5, gl_y[i] + r, gl_zl + r];
function pgl_in(y, z, r = pg7_h)  = [bw_x, y - r, z - r, bw_x + 3, y + r, z + r];
function pgl_out(y, z, r = pg7_h) = [-5, y - r, z - r, 0, y + r, z + r];
function pgf_in(i)  = let(r = g8_r(i)) [g8_x[i] - r, bw_y, g8_z - r, g8_x[i] + r, bw_y + 3, g8_z + r];
function pgf_out(i) = let(r = g8_r(i)) [g8_x[i] - r, -5, g8_z - r, g8_x[i] + r, 0, g8_z + r];
gl_names = ["PG7 encoder", "M12 motor", "PG7 bottom limit switch"];
g8_names = ["PG7 J8B", "M12 J8A"];
function post_box(p, d, z0, z1) = [p[0] - d / 2, p[1] - d / 2, z0, p[0] + d / 2, p[1] + d / 2, z1];
bx_items = concat(
  [for (t = bp_ties) ["cable tie loop", "tie", 0, bp_tie_box(t)]],
  [["main board", "mp", 0, [mp_x0, mp_y0, mp_zp - pcb_t, mp_x0 + mp_w, mp_y0 + mp_d, mp_zp]]],
  [for (p = bp_mp_posts) ["main board post", "mp", 0, post_box(p, bp_ins_post_d, bp_top, mp_zp - pcb_t)]],
  [for (c = mp_conn) [str("envelope ", c[0]), "mp", 0, mp_env(c)]],
  [["U1 74HCT153", "mp", 0, mpbox(22.7, 43.38 - 1.4, 43.1, 51 + 1.4, mp_zp, mp_zp + 8.3)]],
  [["ESP32 board", "mp", 0, mpbox(esp_x0, esp_y0, esp_x0 + esp_len, esp_y0 + esp_wid, mp_esp_z0, mp_esp_top)],
   ["ESP32 USB", "mp", 0, mpbox(esp_x0 - 1.5, esp_y0 + esp_wid / 2 - 4, esp_x0 + 5, esp_y0 + esp_wid / 2 + 4, mp_esp_z0, mp_esp_top)],
   ["ESP32 headers", "mp", 0, mpbox(esp_x0, 9.5 - 1.27, esp_x0 + 48.26, 9.5 + 22.86 + 1.27, mp_zp, mp_zb)]],
  [["MD13S", "md", 0, [md_x0, md_y0, bp_top + md_so, md_x0 + md_w, md_y0 + md_l, bp_top + md_so + pcb_t + 11]]],
  [for (p = bp_md_posts) ["MD13S post", "md", 0, post_box(p, bp_ins_post_d, bp_top, bp_top + md_so)]],
  [for (p = bp_ina_posts) ["INA226 post", "ina", 0, post_box(p, 5, bp_top, bp_top + ina_so)]],
  [["INA226", "ina", 0, [ina_x0, ina_y0, bp_top + ina_so, ina_x0 + ina_w, ina_y0 + ina_l, bp_top + ina_so + pcb_t + 2.5]],
   ["INA226 Dupont on header", "ina", 0, [ina_x0, ina_y0 + 1.5, bp_top + ina_so + pcb_t, ina_x0 + 2.6, ina_y0 + ina_l - 1.5, bp_top + ina_so + pcb_t + 14]],
   ["INA226 rest", "ina", 0, [bp_ina_rest[0], bp_ina_rest[1], bp_top, bp_ina_rest[2], bp_ina_rest[3], bp_top + ina_so]],
   ["shunt (body + cradles)", "sh", 0, [shu_x - shu_d / 2 - shu_cr_wall, shu_y0, bp_top, shu_x + shu_d / 2 + shu_cr_wall, shu_y0 + shu_l, shu_z + shu_d / 2]],
   ["shunt (leads)", "sh", 0, shu_lead_box],
   ["LM2596 (standing on edge)", "lm", 0, lm_box],
   ["WAGO GND", "w1", 0, [wg_x0 - 1.5, wg_y[0] - 1.5, bp_top, wg_x0 + wg_l + 1.5, wg_y[0] + wg_d + 1.5, bp_wg_lip_z + bp_wg_lip_h]],
   ["WAGO +VIN", "w2", 0, [wg_x0 - 1.5, wg_y[1] - 1.5, bp_top, wg_x0 + wg_l + 1.5, wg_y[1] + wg_d + 1.5, bp_wg_lip_z + bp_wg_lip_h]],
   ["fuse (nut)", "fu", 1, [bw_x, fuse_y - fu_nut_af / cos(30) / 2, fuse_z - fu_nut_af / cos(30) / 2, bw_x + fu_nut_t, fuse_y + fu_nut_af / cos(30) / 2, fuse_z + fu_nut_af / cos(30) / 2]],
   ["fuse (body + tabs)", "fu", 0, [bw_x + fu_nut_t, fuse_y - fu_env_r, fuse_z - fu_env_r, bw_x + fu_in, fuse_y + fu_env_r, fuse_z + fu_env_r]]],
  [for (i = [0 : 3]) [str("corner post ", i + 1), str("col", i), 0, col_boxes[i]]],
  [for (p = bs_scr) ["plate screw + ring", "scr", 0, [p[0] - bp_ring_d / 2, p[1] - bp_ring_d / 2, bp_top, p[0] + bp_ring_d / 2, p[1] + bp_ring_d / 2, bp_ring_z + 3]]],
  [for (i = [0 : len(gl_y) - 1]) [str(gl_names[i], " (nut)"), gl_names[i], 1, pg_in(i)]],
  [for (i = [0 : len(gl_y) - 1]) [str(gl_names[i], " (outside)"), gl_names[i], 2, pg_out(i)]],
  [for (i = [0 : len(g8_x) - 1]) [str(g8_names[i], " (nut)"), g8_names[i], 1, pgf_in(i)]],
  [for (i = [0 : len(g8_x) - 1]) [str(g8_names[i], " (outside)"), g8_names[i], 2, pgf_out(i)]],
  [["M12 DC PSU (nut)", "jack", 1, pgl_in(jack_y, jack_z, m12_h)], ["M12 DC PSU (outside)", "jack", 2, pgl_out(jack_y, jack_z, m12_h)],
   ["M12 J9 (nut)", "j9", 1, pgl_in(gl9_y, gl9_z, m12_h)], ["M12 J9 (outside)", "j9", 2, pgl_out(gl9_y, gl9_z, m12_h)]]);
// thresholds: nuts of neighboring cable glands 1 mm, plate screw under a module board 0.5 mm (installed first), otherwise 2 mm
function bx_thr(a, b) = (a[1] == "scr" || b[1] == "scr") ? 0.5 : (a[2] >= 1 && b[2] >= 1 && a[1] != b[1]) ? 1 : box_min_gap;
bx_pairs = [for (i = [0 : len(bx_items) - 2], j = [i + 1 : len(bx_items) - 1])
  if (bx_items[i][1] != bx_items[j][1] && !(bx_items[i][2] == 2 && bx_items[j][2] == 2 && false))
    let(g = box_gap(bx_items[i][3], bx_items[j][3]), t = bx_thr(bx_items[i], bx_items[j]))
    [bx_items[i][0], bx_items[j][0], g, t]];
bx_bad    = [for (q = bx_pairs) if (q[2] < q[3] - 1e-6) q];
bx_close  = [for (q = bx_pairs) if (q[2] < 4 && q[3] == box_min_gap) [q[0], q[1], q[2]]];
bx_gl_gap = min([for (q = bx_pairs) if (q[3] == 1) q[2]]);
function overlaps(a, b) = min(a[3], b[3]) - max(a[0], b[0]) > 1e-6 && min(a[4], b[4]) - max(a[1], b[1]) > 1e-6 && min(a[5], b[5]) - max(a[2], b[2]) > 1e-6;
ko_usb_b  = [ko_usb[0], ko_usb[1], mp_zp, ko_usb[3], ko_usb[4], box_h];   // above the main board (the USB keep-out on the board has no components)
bx_ko_bad = [for (it = bx_items) if (it[2] != 2 && !(it[1] == "mp" && (it[0] == "ESP32 board" || it[0] == "ESP32 USB" || it[0] == "ESP32 headers")))
              if (overlaps(it[3], ko_usb_b) || overlaps(it[3], ko_ant)) it[0]];
// height: near the walls (band box_lip_band) only up to the base rim − 2, elsewhere up to the lid ceiling − 2
function near_wall(b) = b[0] < bw_x + box_lip_band || b[1] < bw_y + box_lip_band || b[3] > box_w - bw_x - box_lip_band || b[4] > box_d - bw_y - box_lip_band;
function top_lim(b) = near_wall(b) ? box_base_h - 2 : box_h - box_lid_top - 2;
bx_out    = [for (it = bx_items) if (it[2] != 2 && (it[3][0] < bw_x - 1e-6 || it[3][1] < bw_y - 1e-6 || it[3][2] < box_floor - 1e-6 ||
              it[3][3] > box_w - bw_x + 1e-6 || it[3][4] > box_d - bw_y + 1e-6 || (!is_col(it[1]) && it[3][5] > top_lim(it[3]) + 1e-6))) [it[0], it[3][5], top_lim(it[3])]];
function is_col(g) = g == "col0" || g == "col1" || g == "col2" || g == "col3";
bx_top    = max([for (it = bx_items) if (it[2] == 0 && !is_col(it[1])) it[3][5]]);
function bx_box(name) = [for (it = bx_items) if (it[0] == name) it[3]][0];
bx_shunt_ina = box_gap(bx_box("shunt (body + cradles)"), bx_box("INA226"));
assert(len(bx_bad) == 0, str("box: gap between parts below the limit: ", bx_bad));
// wire zones: no part of another group may enter them (except the shunt leads, which are wires themselves)
wz_bad = [for (z = wz_items, it = bx_items) if (it[2] != 2 && it[1] != z[1] && !(z[1] == "w1" && it[1] == "w2") && it[0] != "shunt (leads)" && overlaps(z[2], it[3])) [z[0], it[0]]];
assert(len(wz_bad) == 0, str("box: part intrudes into a wire zone: ", wz_bad));
assert(box_d - bw_y - (ina_y0 + ina_l) >= 5, str("behind the INA226 only ", box_d - bw_y - (ina_y0 + ina_l), " mm left for wire W1 (min 5)"));
assert(lm_pcb_x0 - lm_comp - (wg_x0 + wg_l + 0.3) >= 3.5, "WAGO channel exit (between the WAGO and the LM2596 components) is narrower than 3.5 mm");
assert(len(bx_ko_bad) == 0, str("box: part intrudes into a keep-out volume (USB clearance / antenna): ", bx_ko_bad));
assert(len(bx_out) == 0, str("box: part outside the interior or too high (near walls up to ", box_base_h - 2, ", elsewhere up to ", box_h - box_lid_top - 2, "): ", bx_out));
assert(bx_shunt_ina <= 50, str("shunt is more than 5 cm from the INA226 (", bx_shunt_ina, " mm) - Kelvin wires"));
bp_nut_min_z = min(concat([for (i = [0 : len(gl_y) - 1]) gl_zl - gl_r(i)], [for (i = [0 : len(g8_x) - 1]) g8_z - g8_r(i)], [gl9_z - m12_h, jack_z - m12_h]));
bp_nut_max_z = max(concat([for (i = [0 : len(gl_y) - 1]) gl_zl + gl_r(i)], [for (i = [0 : len(g8_x) - 1]) g8_z + g8_r(i)], [gl9_z + m12_h, jack_z + m12_h, fuse_z + fu_nut_af / cos(30) / 2]));
assert(bp_nut_min_z >= bp_top + 1.5, str("cable gland nuts are only ", bp_nut_min_z - bp_top, " mm above the mounting plate (min 1.5)"));
assert(bp_nut_max_z <= box_base_h - 2, str("cable gland / fuse nuts reach up to ", bp_nut_max_z, " (base rim ", box_base_h, " − 2)"));
assert(min([for (i = [0 : len(gl_y) - 1]) gl_y[i] - gl_r(i)]) >= bw_y + col_y + 1 && max([for (i = [0 : len(gl_y) - 1]) gl_y[i] + gl_r(i)]) <= box_d - bw_y - col_y - 1, "right wall: cable gland nut hits a corner post");
assert(min(jack_y, gl9_y, fuse_y) - m12_h >= bw_y + col_y + 1 && max(jack_y, gl9_y, fuse_y) + m12_h <= box_d - bw_y - col_y - 1, "left wall: nut hits a corner post");
assert(wg_y[0] + wg_d + 12 <= wg_y[1], str("channel between the WAGOs is ", wg_y[1] - wg_y[0] - wg_d, " mm < 12 mm (11 mm of stripped wire goes straight into the WAGO)"));
echo(str("2026-11-13 box: main board X ", mp_x0, "..", mp_x0 + mp_w, " Y ", mp_y0, "..", mp_y0 + mp_d, " (bottom z ", mp_zp - pcb_t, ", ESP32 top ", mp_esp_top,
         "). MD13S X ", md_x0, "..", md_x0 + md_w, " Y ", md_y0, "..", md_y0 + md_l, " z ", bp_top + md_so, ". INA226 X ", ina_x0, "..", ina_x0 + ina_w, " Y ", ina_y0, "..", ina_y0 + ina_l,
         ". Shunt ", bx_shunt_ina, " mm from the INA226. Highest part ", bx_top, " (base rim ", box_base_h, ", lid ceiling ", box_h - box_lid_top, ")"));
echo(str("2026-11-13 cable glands: right Y ", gl_y, " z ", gl_zl, " ", gl_type, " [encoder, motor, bottom limit switch]. Wall P X ", g8_x, " z ", g8_z, " ", g8_type,
         " [J8B, J8A]. Left M12 DC Y ", jack_y, ", fuse Y ", fuse_y, " z ", fuse_z, ", M12 J9 Y ", gl9_y, ". Nuts z ", bp_nut_min_z, "..", bp_nut_max_z,
         ". Smallest gap between neighboring gland nuts ", bx_gl_gap, " mm"));
echo(str("2026-11-13 box: smallest gaps (< 4 mm): ", bx_close));

// ============================================================ POWER STRIP + PSU (under the desktop)
// Rev E: 20 V laptop adapter - a "brick" with the plug right on the body (PLACEHOLDER shape and dimensions ~105 × 46 × 30,
// plug position not verified). Local X 0..psu_l (0 = DC cable end), Z 0..psu_h, plug on face Z = psu_h.
module psu() {
  color(C_PSU) hull() for (x = [4, psu_l - 4], y = [4, psu_w - 4]) translate([x, y, 0]) cylinder(r = 4, h = psu_h, $fn = 20);
  color(C_LABEL) translate([psu_l * 0.18, 6, -0.3]) cube([psu_l * 0.6, psu_w - 12, 0.3]);   // label at the bottom (visible from below)
  // molded-in DC cable (strain relief boot), cable end cut off -> M12 cable gland of the box
  color(C_PSU) translate([0, psu_w / 2, psu_h / 2]) rotate([0, -90, 0]) cylinder(d1 = 8, d2 = 5, h = 12, $fn = 20);
  // plug (round body inserted in the power strip socket)
  color(C_PSU) translate([psu_plug_u, psu_w / 2, psu_h - 0.01]) cylinder(d = 34, h = 3.5, $fn = 40);
}
// 5× power strip: local X 0..ps_l (0 = end with the cord and switch), Z = 0 socket face
// (on the desk facing down, screwed to the desktop underside through keyhole slots)
module power_strip() {
  color(C_STRIP) difference() {
    hull() for (x = [6, ps_l - 6], y = [6, ps_w - 6]) translate([x, y, 0]) cylinder(r = 6, h = ps_h, $fn = 20);
    for (x = ps_sock_x) translate([x, ps_w / 2, -1]) cylinder(d = 37, h = 5, $fn = 40);
  }
  for (x = ps_sock_x) {
    color(C_HDR) for (dx = [-9.5, 9.5]) translate([x + dx, ps_w / 2, 3.8]) cylinder(d = 4.8, h = 0.3, $fn = 12);
    color(C_LEVER) translate([x, ps_w / 2 + 14, 0.6]) cylinder(d = 4.8, h = 3.5, $fn = 12);   // earth pin (type E)
  }
  color(C_BTN_STOP) translate([12, ps_w / 2 - 8, -2]) cube([22, 16, 2]);                     // switch
}
ps_z0     = -ps_h;                                         // socket face (down)
psu_px    = ps_x0 + ps_sock_x[plug_sock];                  // PSU plug axis = power strip socket axis
psu_xe    = psu_px + psu_plug_u;                           // PSU end with the DC cable (right, toward the box)
psu_zc    = ps_z0 - psu_h / 2;                             // DC cable axis
// ---- Rev I: under-desk layout check - new drive (bracket, guard, M8 screws, motor + connector) against the IP67 box (ears, hangers,
// cable glands), power strip, PSU and controller. box_gap = shortest distance between envelopes (0 = touch / overlap). Nothing moves, check only.
dr_env  = [["motor bracket", [brk_x_out, rail_ry, brk_zb, brk_x_r, mface_y, brk_top]],
           ["coupling guard", [gu_lug_x[0], gu_y0, gu_lug_z0 - 3, gu_lug_x[1], gu_y1, gu_top]],
           ["M8 screws from behind", [rs_x[1] - m8_w_d / 2, rail_ry + brk_tc, rs_z - m8_w_d / 2, rs_x[0] + m8_w_d / 2, rail_ry + sl_stack + m8_w_t + m8_hh, rs_z + m8_w_d / 2]],
           ["motor + connector (also with gearbox 29)", [-gm_gb_d / 2, mface_y, gm_z - gm_gb_d / 2, max(gm_gb_d / 2, gm_conn_r + gm_conn[0] / 2), max(gm_y1_max, gm_cab_y_max + 8), gm_z + gm_gb_d / 2]]];
lo_env  = [["IP67 box (lid down)", [box_x0 - gl_out, box_y0, -box_h, box_x0 + box_w + gl_out, box_y0 + box_d + gl_out, 0]],
           ["power strip 5×", [ps_x0, ps_y0, ps_z0, ps_x0 + ps_l, ps_y0 + ps_w, 0]],
           ["PSU", [psu_xe - psu_l, ps_y0 + (ps_w - psu_w) / 2, ps_z0 - psu_h, psu_xe, ps_y0 + (ps_w + psu_w) / 2, ps_z0]],
           ["controller", [pn_x0, pn_y0 - 15, -pn_h, pn_x0 + pn_w, pn_y0 + pn_d, 0]]];
lo_gaps = [for (a = dr_env, b = lo_env) [a[0], b[0], box_gap(a[1], b[1])]];
lo_min  = min([for (g = lo_gaps) g[2]]);
// motor with gearbox 26.5 or 29: encoder and motor cables run behind the motor end, the desktop back edge is far away
assert(gl_wy(0) - d_enc / 2 >= max(gm_y1_max, gm_cab_y_max + 2) + 1 && gl_wy(1) - 7 / 2 >= gm_y1_max + 1,
       str("motor (gearbox ", gm_gb_l, " / ", gm_gb_l_alt, ") would hit the encoder / motor cables routed behind it (end Y ", gm_y1_max, ")"));
assert(desk_back_y - gm_y1_max >= 50, "motor with the longer gearbox would be closer than 5 cm to the desktop back edge");
assert(lo_min > 5, str("Rev I layout: drive collides / is closer than 5 mm: ", [for (g = lo_gaps) if (g[2] <= 5) g]));
echo(str("Rev I under-desk layout (smallest drive gaps): ", [for (b = lo_env) [b[0], round(10 * min([for (a = dr_env) box_gap(a[1], b[1])])) / 10]],
         " mm -> no collision. Motor + connector reaches Y ", max(gm_y1_max, gm_cab_y_max + 8), " (gearbox ", gm_gb_l, " / ", gm_gb_l_alt, ")", ", i.e. ", desk_back_y - max(gm_y1_max, gm_cab_y_max + 8), " mm in front of the desktop back edge (desk_back_y ",
         desk_back_y, "), drive right edge X ", max(brk_x_r, gu_ro), " (leg side plate ", side_pl_x, ", desktop up to X ", desk_x1, ")"));
// Rev I: the parallel cables to the controller (J8, J9) run back to front along the desktop underside (z_run) -> do they clear the bracket block behind the rear rail?
// (report only, the routes do not move. They also cross the front and rear rails, which are in the model since Rev I and reach 48 mm below the desktop)
lo_cab  = [["J8 under the bracket block (gap to the block underside)", brk_zb - (-rail_h - 6 + d_link / 2)],
           ["J8 / J9 under the rails (gap to the rail underside)", -rail_h - (-rail_h - 6 + max(d_link, d_pwr) / 2)],
           ["J9 beside the bracket block (gap in X)", brk_x_out - (ln_pwr + d_pwr / 2)]];
assert(min([for (c = lo_cab) c[1]]) >= 2, str("Rev I: controller cables closer than 2 mm to a rail / the bracket: ", lo_cab));
echo(str("Rev I controller cables (J8 X ", ln_sig, ", J9 X ", ln_pwr, ") pass under both rails at Z ", -rail_h - 6, " (Y 128 / 92 .. -16): ", lo_cab, " mm"));
module under_desk_power() {
  translate([ps_x0, ps_y0, ps_z0]) power_strip();
  // PSU plugged straight into the power strip socket (hangs below it), DC cable to the right (+X, toward the box)
  translate([psu_xe, ps_y0 + (ps_w - psu_w) / 2, ps_z0 - psu_h]) mirror([1, 0, 0]) psu();
  // retention against falling out: hook-and-loop strap around the PSU, anchored to the desktop underside on both sides of the power strip
  color([0.15, 0.15, 0.17]) translate([psu_px - strap_w / 2, 0, 0]) {
    for (y = [ps_y0 - 2, ps_y0 + ps_w + 0.5]) translate([0, y, ps_z0 - psu_h - 1.5]) cube([strap_w, 1.5, psu_h - ps_z0 + 1.5]);
    translate([0, ps_y0 - 2, ps_z0 - psu_h - 1.5]) cube([strap_w, ps_w + 4, 1.5]);
  }
  color(C_TIE) for (y = [ps_y0 - 12, ps_y0 + ps_w + 2]) translate([psu_px - strap_w / 2 - 2, y, -4]) cube([strap_w + 4, 10, 4]);
}

// ============================================================ CABLES (routes in desk coordinates)
// Rev C: box at the BACK. From the row of cable glands (Rev H: PG9 + 3× PG7 + M12) in the right wall the cables first go a bit right (+X), then
// each in its own lane (ln_*) straight forward (−Y) along the desktop underside in adhesive cable clips.
// Front cable gland = leftmost lane -> nested "L" shapes, nothing crosses. The motor keeps its distance from the signals.
// Rev I (2026-10-14): the motor is at the BACK behind the leg -> motor and encoder go from the cable glands straight right (+X) behind the motor to the XH connector on the
// encoder board (M+/M− to the board solder pads). The bottom limit switch goes further right, around the motor on its +X side forward to the leg,
// the bottom limit switch passes under the bracket and guard behind the leg (Z -58, Y 88: between the guard access holes) to the −X side of the tube. Nothing crosses.
term_y   = gm_pcb_y;                                       // Rev I: M+/M− on the encoder board (XH 6-pin connector)
term_z   = gm_conn_c[1];
ln_swb   = -33;                                            // 2026-11-23: bottom limit switch lane along the −X side of the motor (X), 14 mm from the motor
gl_tip_x = box_x0 + box_w + gl_out - 2;                    // cable end in the cable gland (right wall)
gl_z     = -gl_zl;                                       // box lid down: cable gland axis gl_zl below the desktop
function gl_wy(i) = box_y0 + box_d - gl_y[i];
// exit from cable gland i: briefly right, up under the desktop, into lane "lane", turn forward (radius ~8)
function lead(i, lane) = let(y = gl_wy(i))
  [[gl_tip_x, y, gl_z], [gl_tip_x + 8, y, gl_z + 2], [gl_tip_x + 13, y, -17], [gl_tip_x + 17, y, z_run],
   [lane - 8, y, z_run], [lane, y - 8, z_run]];
module motor_terminals() {                                 // Rev I: 100 nF/100 V across M+/M− on the encoder board (at the connector)
  color([0.95, 0.75, 0.10]) translate([gm_conn_c[0] + gm_conn[0] / 2 + 2.5, term_y + 3, term_z + gm_conn[1] / 2 + 2]) rotate([90, 0, 0])
    cylinder(d = 5, h = 2, center = true, $fn = 16);
}
// exit from cable gland i to the right under the desktop (no turn forward)
function lead_r(i) = let(y = gl_wy(i)) [[gl_tip_x, y, gl_z], [gl_tip_x + 8, y, gl_z + 2], [gl_tip_x + 13, y, -17], [gl_tip_x + 17, y, z_run]];
// motor M+/M− (twisted pair): M12 -> straight right behind the motor -> down to the encoder connector (upper half)
r_motor = concat(lead_r(1), [[-20, gl_wy(1), z_run], [6, gl_wy(1) - 4, z_run], [17, gm_cab_y + 18, -10],
                             [gm_conn_c[0] + 1, gm_cab_y + 6, gm_conn_c[1] + 4], [gm_conn_c[0], gm_cab_y, gm_conn_c[1] + 4]]);
// encoder (shielded): PG7 -> straight right just behind the motor -> to the connector (lower half)
r_enc   = concat(lead_r(0), [[-24, gl_wy(0), z_run], [4, gl_wy(0), z_run], [14, gm_cab_y + 8, -14],
                             [gm_conn_c[0] + 1, gm_cab_y + 4, gm_conn_c[1] - 4], [gm_conn_c[0], gm_cab_y, gm_conn_c[1] - 4]]);
// The bottom limit switch and the box both move with the desk -> no service loop, just a clip + a short arc at the switch.
// bottom limit switch (2026-11-23): from G4 to the right -> lane ln_swb forward along the LEFT (−X) side of the motor, passes under K4 (z_run − 10)
// -> down in front of the bracket and under the bracket and coupling guard (Z -58 to -60) -> onto the back wall of the tube -> clip -> arc.
// Before (Rev I) it ran along the +X side of the motor (X 42), but the leg head side plate is there (X 25, tapered 41 -> 16 mm) and between the motor
// (up to X 21) and the plate only 4 mm remain.
r_sw_bot = concat(lead_r(2), [[-60, gl_wy(2), z_run], [ln_swb - 8, gl_wy(2), z_run], [ln_swb, gl_wy(2) - 8, z_run],
   [ln_swb, gl_wy(1) + 12, z_run], [ln_swb, gl_wy(1) + 5, z_run - 10], [ln_swb, gl_wy(1) - 5, z_run - 10], [ln_swb, gl_wy(1) - 12, z_run]],   // under K4
  [[ln_swb, 126, z_run], [ln_swb, 120, -30], [ln_swb, 118, -50], [ln_swb, 108, -58], [ln_swb, 92, -60],                                     // under the bracket and guard
   [sr_x - 6, 80, -66], [sr_x, sr_yt + 3, -76],                                                    // onto the back wall of the tube
   [sr_x, sr_yt, -96], [sr_x, sr_yt, tube_bot_z + clip_h + 25], [sr_x, sr_y, tube_bot_z + clip_h + 2],   // along the back wall
   [sr_x, sr_y, tube_bot_z + sr_z0 - 1],                                                         // clip
   [sw_bot_x - 5, sw_bot_face_y - sw_h / 2, z_rb + sw_l + 1.5], [sw_bot_x - 1, sw_bot_face_y - sw_h / 2, z_rb + sw_l]]);
// 2026-11-23: K7 keeps clear of the drive envelopes (bracket, guard, M8 screws, motor) and must not pass through the leg side plate
function pt_box(p, b) = norm([for (i = [0 : 2]) max(0, b[i] - p[i], p[i] - b[i + 3])]);
function side_pl_depth(y) = y >= side_pl_full[0] && y <= side_pl_full[1] ? side_pl_h
  : y > side_pl_full[1] ? side_pl_h - (side_pl_h - side_pl_h_end) * (y - side_pl_full[1]) / (desk_back_y - side_pl_full[1])
  : side_pl_h - (side_pl_h - side_pl_h_end) * (side_pl_full[0] - y) / (side_pl_full[0] - desk_front_y);
sw_pts   = resample(r_sw_bot, 2);
sw_gap   = [for (e = dr_env) [e[0], round(10 * (min([for (p = sw_pts) pt_box(p, e[1])]) - d_sw / 2)) / 10]];
sw_plate = [for (p = sw_pts) if (p[0] > side_pl_x - d_sw / 2 && p[0] < side_pl_x + 3 + d_sw / 2 && p[2] > -side_pl_depth(p[1]) - d_sw / 2) p];
assert(min([for (g = sw_gap) g[1]]) >= 2, str("bottom limit switch K7: route closer than 2 mm to the drive: ", sw_gap));
assert(len(sw_plate) == 0, str("bottom limit switch K7: route passes through the leg side plate at ", sw_plate[0]));
echo(str("K7 route (along the left side of the motor, X ", ln_swb, "): gaps to the drive ", sw_gap, " mm, does not cross the side plate"));
// link cables box -> controller: straight forward, entering the controller lid on axis z_run (no bend)
pn_back_y = pn_y0 + pn_d;
// Rev I: the front and rear rails reach 48 mm below the desktop -> J8 and J9 pass under both rails (axis rail_dip_z), J8 also under the motor bracket block
rail_dip_z = -rail_h - 6;                                  // cable axis under the rails (rail underside -48)
// 2026-11-13: J8A + J8B leave from wall P (box lid down -> wall P faces the back edge of the desk): out to the back, right behind the box,
//   past the right end of the box into lane ln_sig and forward. They pass under the motor, encoder and limit switch cables at right angles (z_run − 9), then as before.
r_link  = [box_pt([g8_x[0], -(gl_out - 2), g8_z]), box_pt([g8_x[0] + 3, -(gl_out + 6), g8_z - 6]), box_pt([g8_x[0] + 14, -(gl_out + 10), -z_run]),
           [box_x0 + box_w + gl_out + 10, box_y0 + box_d + gl_out + 10, z_run], [ln_sig, box_y0 + box_d + gl_out + 2, z_run - 9],
           [ln_sig, 200, z_run - 9], [ln_sig, 150, z_run], [ln_sig, 128, rail_dip_z], [ln_sig, -16, rail_dip_z], [ln_sig, -40, z_run],
           [ln_sig, pn_back_y + 40, z_run], [ln_sig, pn_back_y - 8, z_run]];
// 2026-11-20: r_link is the bundle from G1B (J8B). J8A leaves from the adjacent G1A and joins the bundle right behind the box
// (3D web only, the render draws the r_link bundle as one Ø d_link envelope).
r_link_a = concat([box_pt([g8_x[1], -(gl_out - 2), g8_z]), box_pt([g8_x[1] + 3, -(gl_out + 6), g8_z - 6]), box_pt([g8_x[1] + 14, -(gl_out + 10), -z_run])],
                  [for (i = [3 : len(r_link) - 1]) r_link[i]]);
// Rev F: the controller power cable (J9) leaves the M12 cable gland (Rev H) in the LEFT box wall: out to the left, forward around the box front wall and under the
// desktop to the right into the leftmost lane ln_pwr (the PG11 signal on the right stays further right -> no crossing), then straight forward into the lid
r_lpwr  = [box_pt([-(gl_out - 2), gl9_y, gl9_z]), box_pt([-(gl_out + 8), gl9_y + 2, gl9_z - 4]),
           box_pt([-(gl_out + 14), gl9_y + 14, -z_run]), [box_x0 - 30, box_y0 - 14, z_run],
           [box_x0 - 22, box_y0 - 30, z_run], [ln_pwr - 12, box_y0 - 30, z_run], [ln_pwr, box_y0 - 40, z_run],   // 2026-11-13: no hangers, just in front of the box face
           [ln_pwr, 92, rail_dip_z], [ln_pwr, -16, rail_dip_z], [ln_pwr, -40, z_run],                                 // Rev I: under both rails
           [ln_pwr, pn_back_y + 40, z_run], [ln_pwr, pn_back_y - 8, z_run]];
// Rev E: PSU DC cable (20 V): from the PSU in the power strip, under the strip end forward to the left box wall and straight
// into the M12 cable gland (plug cut off, no pigtail, coil the extra cable at the PSU)
r_dc = [[psu_xe + 12, ps_y0 + ps_w / 2, psu_zc], [psu_xe + 26, ps_y0 + ps_w / 2 - 7, psu_zc + 1],
        [box_x0 - 22, ps_y0 - 10, psu_zc + 6], [box_x0 - 28, box_y0 + box_d - jack_y + 14, -jack_z + 4],
        box_pt([-(gl_out + 6), jack_y - 4, jack_z - 2]), box_pt([-(gl_out + 4), jack_y, jack_z]),
        box_pt([-(gl_out - 2), jack_y, jack_z])];
// power strip cord over the back edge to the wall outlet (the only cable to the floor, PLACEHOLDER slack for 50 cm of travel)
r_mains = [[ps_x0, ps_y0 + ps_w / 2, ps_z0 / 2], [ps_x0 - 20, ps_y0 + ps_w / 2 + 5, ps_z0 / 2], [ps_x0 - 30, desk_back_y - 10, z_run],
           [ps_x0 - 34, desk_back_y + 20, -30], [ps_x0 - 40, desk_back_y + 30, -250], [ps_x0 - 50, desk_back_y + 38, floor_z + 60],
           [ps_x0 - 60, desk_back_y + 45, floor_z + 3], [ps_x0 - 120, desk_back_y + 60, floor_z + 3]];
echo(str("cable lengths [mm]: PSU DC cable -> M12 ≈ ", round(cum_len(r_dc)[len(r_dc) - 1]),
         ", box -> controller ≈ ", round(cum_len(r_link)[len(r_link) - 1]),
         ", motor ≈ ", round(cum_len(r_motor)[len(r_motor) - 1]), ", encoder ≈ ", round(cum_len(r_enc)[len(r_enc) - 1])));

// cable clips on the desktop underside: [x, y, rotation, width, height, cables] (single source, used by the render and the 3D web)
ties_link  = [for (y = [165, -60, -150, -230]) [(ln_sig + ln_pwr) / 2, y, 90, abs(ln_pwr - ln_sig) + d_link + 1, d_link, "K2+K3"]];   // Rev I: no clip on the rails
ties_drive = concat([for (x = [-110, -50]) [x, gl_wy(1), 0, 7, 7, "K4"]],                 // motor pair
                    [for (x = [-110, -50]) [x, gl_wy(0), 0, d_enc, d_enc, "K5"]],         // encoder
                    [for (x = [-110, -75]) [x, gl_wy(2), 0, d_sw, d_sw, "K7"]],           // bottom limit switch
                    [for (y = [190, 145]) [ln_swb, y, 90, d_sw, d_sw, "K7"]]);            // bottom limit switch left of the motor
tube_tie_z = [-120, -380];                                 // cable ties around the outer tube (limit switch cable)
module ties_at(l) { for (t = l) tie_mount(t[0], t[1], t[2], t[3], t[4]); }
module switch_cables() {
  cable(r_sw_bot, d_sw, C_WIRE_SW, 2);
  for (z = tube_tie_z) tube_tie(z);
}
// link cables to the controller (J8 = 2 shielded cables, one gray in the render, J9 = H05VV-F 2×0.75) + their clips
module link_cables() {
  cable(r_link, d_link, C_WIRE_ENC, 2);
  cable(r_lpwr, d_pwr, C_WIRE_BLK, 2);          // Rev G: H03VV-F 2×0.75 as one round Ø 6.6 cable
  ties_at(ties_link);
}
module cables_all() {
  motor_terminals();
  twisted_pair(r_motor, d_mot, C_WIRE_RED, C_WIRE_BLK);
  cable(r_enc, d_enc, C_WIRE_ENC);
  switch_cables();
  link_cables();
  cable(r_dc, d_dc, C_WIRE_DC, 2);
  cable(r_mains, 6, C_WIRE_AC, 2);
  ties_at(ties_drive);                                      // Rev J: clips on the motor, encoder and bottom limit switch routes
}

// ============================================================ CONTROLLER (printed, PETG)
// Case = hull of spheres (all edges R pn_r, only the top edge at the desktop is straight),
// front face tilted 15° toward the user, the top plate turns into a flange at the back with 2 countersunk wood screws
// (screwed from below, heads flush with the flange). A lid closes the back (2× M3 × 8 DIN 912 into posts with 2.5 pilot holes).
// PRINT (front_panel.stl): FACE DOWN on the bed (PART panel_print is already oriented that way) -> smooth
//   face from the bed, engraved labels without supports, OLED pins vertical, walls max. 15° overhang,
//   flange and switch cutout are in vertical walls -> NO SUPPORTS. PETG 0.2 mm, 3 perimeters.
// PRINT (front_panel_back.stl): outer side down, no supports.
// LABELS: engraved 0.6 mm. Contrast: (a) AMS/MMU - front_panel_inlay.stl as a 2nd body
//   (white), or (b) rub in white acrylic paint / wax and wipe off the excess.
C_PNL     = night ? [0.13, 0.13, 0.15] : [0.30, 0.31, 0.34];      // dark gray PETG
C_INLAY   = night ? [0.42, 0.44, 0.48] : [1.00, 1.00, 1.00];      // white labels (unlit at night)
C_WOOD    = night ? [0.20, 0.16, 0.12] : [0.90, 0.83, 0.70];      // light wood desktop (beauty shot)
C_EDGE    = night ? [0.26, 0.22, 0.18] : [1.00, 0.97, 0.90];      // desktop edge (lighter - the front face is in shadow in the render)
// 16 mm buttons: black anodized (CHYAM "Black Shell"), backlit symbol + LED ring
C_BT_SHELL = night ? [0.07, 0.07, 0.08] : [0.13, 0.13, 0.14];
C_BT_CAP   = night ? [0.04, 0.04, 0.05] : [0.08, 0.08, 0.09];
C_GLOW     = night ? [0.97, 1.00, 1.00] : [0.72, 0.94, 1.00];     // glowing symbol and ring (OpenSCAD has no emission)
C_HALO     = [0.45, 0.85, 1.00];                                   // translucent glow around (night only)
C_NUT      = [0.62, 0.63, 0.66];
C_FASTON   = [0.85, 0.70, 0.35];
C_GLASS   = [0.03, 0.03, 0.05];
C_PIX     = night ? [0.80, 0.97, 1.00] : [0.55, 0.88, 1.00];      // glowing OLED pixels
C_EMB     = [0.62, 0.63, 0.66];      // embossed text by the switch (lightened in the render)
C_SCREW   = [0.55, 0.56, 0.58];
pn_sa = sin(pn_tilt);  pn_ca = cos(pn_tilt);
pn_ri = pn_r - pn_wall;
function pn_fy(z, r) = (r + z * pn_sa) / pn_ca;     // Y of the sphere center at the front face at height z (sphere r from the face)
// 2D [u, -v] -> front face plane (local Z = out of the face, Y = up along the face)
module on_face() { rotate([90 - pn_tilt, 0, 0]) children(); }
module pn_hull(r, yb, zb = -pn_h + pn_r) {   // Rev K: zb = height of the lower spheres (the cavity continues below the bottom)
  zc = zb;
  hull() for (x = [pn_r, pn_w - pn_r]) {
    translate([x, pn_fy(0, pn_r), 0])   sphere(r = r, $fn = 40);
    translate([x, pn_fy(zc, pn_r), zc]) sphere(r = r, $fn = 40);
    translate([x, yb, 0])  sphere(r = r, $fn = 40);
    translate([x, yb, zc]) sphere(r = r, $fn = 40);
  }
}
module pn_below(z) { translate([-5, -60, -pn_h - 10]) cube([pn_w + 10, pn_d + 120, pn_h + 10 + z]); }
module pn_outer()  { intersection() { pn_hull(pn_r, pn_d - pn_r); pn_below(0); } }
module pn_cavity() { intersection() { pn_hull(pn_ri, pn_d + 5); pn_below(-pn_top_t); } }
pn_csk_m3 = 6.9;   // lid countersink for a flat-head M3 (ISO 10642 dk max 6.72), depth 1.75 of the 2.5 mm lid
// ---- Rev K: seam, cavity, display holder
pn_seam_z = -pn_h + pn_lid_t;                       // case / lid seam (top of the lid)
pn_lip_z1 = pn_seam_z + pn_lip_h;                   // top of the lid guide lip
function pn_yfi(z) = (pn_wall + z * pn_sa) / pn_ca; // inner front face (Y) at height z
module pn_above(z) { translate([-5, -60, z]) cube([pn_w + 10, pn_d + 120, 10 - z]); }
module pn_cavity_k() { intersection() { pn_hull(pn_ri, pn_d - pn_r, -pn_h - 10); pn_below(-pn_top_t); } }
// display holder (printed plate with pins like the test coupon, the module is heat-staked onto it) in grooves on the inside of the front face,
// face coordinates [u, v], d = depth from the outer face. Slides in FROM BELOW, end stop at the top, supported at the bottom by the lid lip
oh_t      = 1.6;    // holder plate thickness
// 2026-11-18 after review: 0.2 clearance was too tight for grooves printed in a vertical wall
oh_clr    = 0.3;    // sideways groove clearance (per side), was 0.2
oh_clr_t  = 0.4;    // thickness clearance: 2.0 mm channel for the 1.6 plate (was 0.2 total)
oh_pad_t  = 0.6;    // pads under the module board: the glass sits 0.2 mm behind the plate face and does not rub the front face when sliding in (2026-11-18: 0.5 -> 0.6 = 3 layers, the slicer rounded 0.5 randomly to 0.4 or 0.6)
oh_lead   = 4;      // lead-in ramp at the lower (entry) end of the grooves: length
oh_lead_e = 0.8;    // lead-in ramp: widening sideways and in depth
oh_ch     = 0.4;    // chamfer on the plate front edge (bed side, elephant foot)
oh_ch_c   = 2;      // chamfer on the plate top corners (eases entry into the grooves)
oh_ch_b   = 0.5;    // chamfer on the plate top back edge
oh_bump_h = 0.4;    // 2 bumps under the rails at the bottom of the plate: a light friction fit, the holder does not fall out before the lid is closed
oh_rib_h  = 3;      // pull rib at the bottom of the plate back
oh_rib_w  = ex_n(4);   // rib thickness (4 lines, was 1.5)
oh_rib_e  = 0.4;    // rib offset from the plate bottom edge (was 0.5, a thicker rib would reach into the flex cutout)
oh_bump_w = ex_n(3);   // bump width (3 lines, was 1.2)
oh_fpc_w  = 16;     // cutout for the glass flex cable bend at the module board edge opposite the pins
oh_pcb_d  = pn_wall + oh_t + oh_pad_t;              // depth of the module board front face from the outer face
oh_w      = oled_pcb + 6;   // width (module 28 + 2 × (rail 2 + gap 1))
oh_lip    = 2;      // groove rail overlaps the plate edge
oh_lip_t  = 1.2;    // rail thickness
oh_rail_w = ex_n(4);   // groove width outside the plate (4 lines, 1.67, was 1.5). The oh_lip_t 1.2 rail slices to 1.24 = 3 lines
oh_v0     = pn_v - oled_pcb / 2 - 2;                // plate top edge (v)
oh_vb     = (-(pn_lip_z1 + 0.3) - (pn_wall + oh_t) * pn_sa) / pn_ca;   // bottom edge: just above the lid lip
// ---- labels (2D in face coordinates [u, -v])
module pn_tri(up) {
  offset(r = 0.35, $fn = 12) offset(delta = -0.35)
    polygon(up ? [[-2.7, -2.1], [2.7, -2.1], [0, 2.4]] : [[-2.7, 2.1], [2.7, 2.1], [0, -2.4]]);
}
// Rev C.2: the ▲ ▼ 1 2 3 symbols are lasered right on the buttons -> only a divider line on the face
// 2026-11-18: hint "▲+▼ 3 s" removed from the face (it does not print well on the tilted face and is not visible under the desk)
module pn_labels_white() {
  for (u = pn_div_u) translate([u - 0.4, -(pn_v + bt_bezel_d / 2)]) square([0.8, bt_bezel_d]);
}
// hint below the arrows: "▲+▼ 3 s" (press both for 3 s = reset), triangles drawn (the font lacks them)
module pn_hint() {
  k = 3.2 / 4.5;                                   // triangles a touch smaller than the text
  translate([(pn_btn_u[0] + pn_btn_u[1]) / 2, -pn_hint_v]) {
    translate([-7.6, 0]) scale(k) pn_tri(true);
    translate([-3.8, 0]) text("+", size = pn_hint_s, font = pn_font, halign = "center", valign = "center");
    translate([0.0, 0]) scale(k) pn_tri(false);
    translate([3.2, 0]) text("3 s", size = pn_hint_s, font = pn_font, halign = "left", valign = "center");
  }
}
// ---- case (printable part, local coordinates). Rev K: bottom open (lid from below), back closed.
module pn_face_box(u0, u1, v0, v1, z0, z1) { on_face() translate([u0, -v1, z0]) cube([u1 - u0, v1 - v0, z1 - z0]); }
// 2026-11-18: lid post merged with the wall (no gap at the wall, corner filled, only an arc toward the cavity).
// Circle + its copy beyond the side wall, for the rear posts also beyond the back wall. pn_outer trims what sticks out. g = clearance (lid lip).
function pn_pil_xw(q) = q[0] < pn_w / 2 ? -1 : pn_w + 1;
function pn_pil_back(q) = q[1] > pn_d / 2;
module pn_pil_2d(q, g = 0) {
  hull() for (x = [q[0], pn_pil_xw(q)], y = pn_pil_back(q) ? [q[1], pn_d + 1] : [q[1]]) translate([x, y]) circle(d = pn_pil_d + 2 * g, $fn = 28);
}
function pn_pil_box(q) = let(r = pn_pil_d / 2)   // post envelope including the fill to the walls (for collision checks)
  [q[0] < pn_w / 2 ? 0 : q[0] - r, q[1] - r, pn_seam_z, q[0] < pn_w / 2 ? q[0] + r : pn_w, pn_pil_back(q) ? pn_d : q[1] + r, -pn_top_t];
// 2026-11-18: connector board posts printable without supports. Printed top plate down -> "below" the post is +z.
// Section: teardrop with its tip toward +z and a 45° gusset under it from the back wall (cp_gus_l). The last 2.5 mm at the board have no gusset (THT leads).
cp_td_a  = cp_boss_d / 2 * (sqrt(2) - 1);   // post teardrop up to the tip (not truncated)
cp_gus_l = cp_so - 2.5;
module cp_boss(p) {
  translate([p[0], cp_yi + 0.01, p[1]]) rotate([90, 0, 0]) linear_extrude(cp_so + 0.01) teardrop_2d(cp_boss_d, cp_td_a);
  hull() {   // gusset: offset by cp_gus_l at the wall, ends cp_gus_l from the wall -> exactly 45°
    translate([p[0], cp_yi + 0.01, p[1] + cp_gus_l]) rotate([90, 0, 0]) linear_extrude(0.02) teardrop_2d(cp_boss_d, cp_td_a);
    translate([p[0], cp_yi + 0.01, p[1]]) rotate([90, 0, 0]) linear_extrude(cp_gus_l + 0.01) teardrop_2d(cp_boss_d, cp_td_a);
  }
}
module pn_shell(emb = true) {                // emb: no effect since Rev K (embossed text by the switch dropped)
  difference() {
    union() {
      difference() { intersection() { pn_outer(); pn_above(pn_seam_z); } pn_cavity_k(); }
      intersection() {
        intersection() { pn_outer(); pn_above(pn_seam_z); }
        union() {
          // 4 posts for the lid screws (vertical, printed top plate down -> they grow from the bed)
          for (p = pn_pil_xy) translate([0, 0, pn_seam_z]) linear_extrude(-pn_top_t - pn_seam_z + 0.01) pn_pil_2d(p);
          // 4 connector board posts on the back wall (horizontal, teardrop + 45° gusset, no supports)
          for (p = cp_holes_uz) cp_boss(p);
          // cable tie anchors below the cable entries (45° wedge to the rear wall above them: prints without supports)
          // 2026-11-18: anchor legs 5 lines wide (2.08), crossbar 6 lines (2.49), tie tunnel 4 × 2.2 unchanged
          for (u = pn_ent_u) let(hw = 2 + ex_n(5), dd = 2.2 + ex_n(6)) difference() {
            hull() { translate([u - hw, cp_yi - dd, -19]) cube([2 * hw, dd + 0.01, 5]); translate([u - hw, cp_yi - 0.01, -14]) cube([2 * hw, 0.02, 5]); }
            translate([u - 2, cp_yi - 2.2, -20]) cube([4, 2.21, 7]);
          }
          // display holder slots (2 L-shaped rails along v + top end stop)
          for (s = [-1, 1]) {
            ue = pn_oled_u + s * oh_w / 2;
            dc = oh_t + oh_clr_t;                     // channel depth
            difference() {
              union() {
                pn_face_box(min(ue + s * oh_clr, ue + s * (oh_clr + oh_rail_w)), max(ue + s * oh_clr, ue + s * (oh_clr + oh_rail_w)),
                            oh_v0 - oh_clr - 1.5, oh_vb, -pn_wall - dc, -pn_wall + 0.01);
                pn_face_box(min(ue - s * oh_lip, ue + s * (oh_clr + oh_rail_w)), max(ue - s * oh_lip, ue + s * (oh_clr + oh_rail_w)),
                            oh_v0 - oh_clr - 1.5, oh_vb, -pn_wall - dc - oh_lip_t, -pn_wall - dc + 0.01);
              }
              // lead-in ramp at the bottom entry: over the last oh_lead mm the channel widens by oh_lead_e sideways and in depth
              hull() {
                pn_face_box(min(ue - s * (oh_lip + 1), ue + s * oh_clr), max(ue - s * (oh_lip + 1), ue + s * oh_clr),
                            oh_vb - oh_lead, oh_vb - oh_lead + 0.01, -pn_wall - dc, -pn_wall + 0.02);
                pn_face_box(min(ue - s * (oh_lip + 1), ue + s * (oh_clr + oh_lead_e)), max(ue - s * (oh_lip + 1), ue + s * (oh_clr + oh_lead_e)),
                            oh_vb - 0.01, oh_vb + 0.02, -pn_wall - dc - oh_lead_e, -pn_wall + 0.02);
              }
            }
          }
          pn_face_box(pn_oled_u - oh_w / 2 - oh_clr - oh_rail_w, pn_oled_u + oh_w / 2 + oh_clr + oh_rail_w,
                      oh_v0 - oh_clr - 1.5, oh_v0 - oh_clr, -pn_wall - oh_t - oh_clr_t, -pn_wall + 0.01);
        }
      }
      // wall reinforcement behind each button group (3.0 mm wall, seating face for the nuts)
      on_face() for (g = [[0, 1], [2, 4]]) hull() for (i = g)
        translate([pn_btn_u[i], -pn_v, -bt_wall]) rotate(30) cylinder(d = bt_pk_out_ac, h = bt_pad + 0.01, $fn = 6);
      // collars around the hex nut pockets (only when bt_pocket)
      if (bt_pocket) on_face() for (u = pn_btn_u)
        translate([u, -pn_v, -bt_wall - bt_pk_depth]) rotate(30) cylinder(d = bt_pk_out_ac, h = bt_pk_depth + 0.01, $fn = 6);
    }
    // OLED window with 1 mm chamfer
    on_face() translate([pn_oled_u, -(pn_v + oled_win_dv), 0]) hull() {
      translate([0, 0, -pn_wall - 1]) linear_extrude(pn_wall) square(oled_win, center = true);
      linear_extrude(0.6) square(oled_win + [2, 2], center = true);
    }
    // Rev G: optional pocket for 1 mm PMMA (flush with the front face)
    if (oled_pmma) on_face() translate([pn_oled_u, -(pn_v + oled_win_dv), -oled_pmma_t]) linear_extrude(oled_pmma_t + 0.5)
      square(oled_pmma_win + [0.2, 0.2], center = true);
    // 5 holes for 16 mm buttons (M16)
    on_face() for (u = pn_btn_u) translate([u, -pn_v, -bt_wall - bt_pk_depth - 1]) cylinder(d = bt_hole, h = bt_wall + bt_pk_depth + 2, $fn = 64);
    if (bt_pocket) on_face() for (u = pn_btn_u)
      translate([u, -pn_v, -bt_wall - bt_pk_depth - 1]) rotate(30) cylinder(d = bt_pk_af / cos(30), h = bt_pk_depth + 1, $fn = 6);
    // engraved labels
    on_face() translate([0, 0, -pn_lab_d]) linear_extrude(pn_lab_d + 1) pn_labels_white();
    // Rev K: rocker switch cutout in the LEFT side wall
    translate([-1, rk_sy - rk_cut[0] / 2, rk_sz - rk_cut[1] / 2]) cube([pn_wall + 2, rk_cut[0], rk_cut[1]]);
    // Rev K: cable entries = U-notches in the rear wall, open UPWARD and through the top plate (the cable drops in from above, the desk
    // closes the notch). Without the cutout in the top plate the hole would be closed and K2 with its soldered switch could not be threaded through.
    for (i = [0 : 1]) hull() {
      translate([pn_ent_u[i], pn_d - pn_wall - 1, z_run]) rotate([-90, 0, 0]) cylinder(d = pn_ent_d[i], h = pn_wall + 2, $fn = 24);
      translate([pn_ent_u[i] - pn_ent_d[i] / 2, pn_d - pn_wall - 1, z_run]) cube([pn_ent_d[i], pn_wall + 2, -z_run + 1]);
    }
    // Rev K: 3 wood screws into the desk from inside through the top plate, countersunk head on the lower (inner) side of the top plate
    for (p = pn_mnt_xy) translate([p[0], p[1], 0]) {
      translate([0, 0, -pn_top_t - 1]) cylinder(d = pn_screw_d, h = pn_top_t + 2, $fn = 24);
      translate([0, 0, -pn_top_t - 0.01]) cylinder(d1 = pn_csk_d, d2 = pn_screw_d, h = (pn_csk_d - pn_screw_d) / 2, $fn = 32);
    }
    // 2026-11-18: M3 × 5.7 heat-set inserts in the lid posts (previously just a Ø 2.5 pilot hole in the plastic), pressed in from below
    for (p = pn_pil_xy) translate([p[0], p[1], pn_seam_z - 1]) cylinder(d = ins_m3_d, h = 1 + ins_m3_l + ins_m3_xtra, $fn = 24);
    // connector board posts: 2026-11-18 the M3 × 5.7 heat-set insert is pressed in from OUTSIDE through the rear wall (from inside
    // a soldering iron cannot reach it straight on, the cavity is 57–66 mm deep), the M3 × 8 screw from the board passes through the post into the insert.
    // Horizontal holes as a teardrop with the tip toward -z (= up when printing, ceiling without overhang).
    for (p = cp_holes_uz) {
      translate([p[0], pn_d + 0.01, p[1]]) rotate([90, 0, 0]) linear_extrude(ins_m3_l + ins_m3_xtra + 0.01) rotate(180) teardrop_2d(ins_m3_d, fn = 24);
      translate([p[0], cp_yb - 0.01, p[1]]) rotate([-90, 0, 0]) linear_extrude(cp_so + pn_wall + 0.02) teardrop_2d(m3_d, fn = 20);
    }
  }
}
// ---- Rev K: bottom lid (bottom slice of the outline) with a guide lip, 4 M3 × 8 countersunk screws from below into the posts
module pn_lip_2d(z, ins) {                    // inner cross-section of the case at height z, shrunk by ins
  yf = pn_yfi(z) + ins;  yb = pn_d - pn_wall - ins;  x0 = pn_wall + ins;  x1 = pn_w - pn_wall - ins;
  offset(r = 1.5, $fn = 16) offset(delta = -1.5) translate([x0, yf]) square([x1 - x0, yb - yf]);
}
// 2026-11-18 (test coupon 7y): the lid had its bottom edge rounded with r 3.5 like the rest of the case. It prints face down,
// so the first layers were 3.5 mm smaller and the (spherical) corners had a large overhang, the lid warped at the corners.
// Now: lid side wall vertical along the case outline at the seam with a 45° chamfer at the bottom, first layer almost entirely on the bed.
pn_lid_ch = 0.8;   // chamfer on the lid bottom edge (4 layers), the screw countersinks then cut into the chamfer by at most 0.03 mm
module pn_seam_sec() { projection(cut = true) translate([0, 0, -pn_seam_z]) pn_outer(); }   // case outline at the seam
module pn_lid_body() {
  hull() {
    translate([0, 0, -pn_h]) linear_extrude(0.01) offset(delta = -pn_lid_ch) pn_seam_sec();
    translate([0, 0, -pn_h + pn_lid_ch]) linear_extrude(pn_lid_t - pn_lid_ch) pn_seam_sec();
  }
}
module pn_lid() {
  difference() {
    union() {
      pn_lid_body();
      difference() {
        hull() {   // 2026-11-18: top outer edge of the lip chamfered by pn_lip_ch (the lid slides on more easily when closing)
          translate([0, 0, pn_seam_z - 0.01]) linear_extrude(0.01) pn_lip_2d(pn_seam_z, pn_lip_clr);
          translate([0, 0, pn_lip_z1 - pn_lip_ch - 0.01]) linear_extrude(0.01) pn_lip_2d(pn_lip_z1 - pn_lip_ch, pn_lip_clr);
          translate([0, 0, pn_lip_z1 - 0.01]) linear_extrude(0.01) pn_lip_2d(pn_lip_z1, pn_lip_clr + pn_lip_ch);
        }
        hull() {
          translate([0, 0, pn_seam_z - 1]) linear_extrude(0.01) pn_lip_2d(pn_seam_z - 1, pn_lip_clr + pn_lip_t);
          translate([0, 0, pn_lip_z1 + 1]) linear_extrude(0.01) pn_lip_2d(pn_lip_z1 + 1, pn_lip_clr + pn_lip_t);
        }
        for (p = pn_pil_xy) translate([0, 0, pn_seam_z - 1]) linear_extrude(pn_lip_h + 2) pn_pil_2d(p, pn_lip_clr);
      }
    }
    for (p = pn_pil_xy) translate([p[0], p[1], -pn_h - 0.01]) {
      cylinder(d = 3.4, h = pn_lid_t + 1, $fn = 20);
      cylinder(d1 = pn_csk_m3, d2 = 3.4, h = (pn_csk_m3 - 3.4) / 2, $fn = 24);   // countersunk M3 × 8 ISO 10642
    }
  }
}
// ---- Rev K: display holder (plate + 4 pads + 4 pegs as on the test coupon), in front-face coordinates
// 2026-11-18: the glass passes through the cutout in the plate and rests directly on the front face (same depth as on coupon 7z, not 1.6 mm
// deeper), so the pads under the module board are only oh_pad_t = 0.6 mm (the 2 mm glass ends 0.2 mm beyond the plate face).
oled_glass_h = 15;                                  // MEASURED 2026-11-17: glass 15 mm tall across the full board width
// glass cutout in the plate: full width and in height up to 0.75 mm from the pegs, centered on the module board. It passes
// the measured 15 mm glass (4.25 from the pin side) and also a standard 0.96" 26.7 × 19.3 mm glass, in case 15 mm was only the active area.
oh_gl        = [oled_pcb + 0.6, oled_hole_p[1] - oled_peg_d - 1.5];
module oh_outline() {   // plate outline in front-face coordinates [u, -v], top corners chamfered by oh_ch_c
  u0 = pn_oled_u - oh_w / 2;  u1 = pn_oled_u + oh_w / 2;  c = oh_ch_c;
  polygon([[u0, -oh_vb], [u1, -oh_vb], [u1, -oh_v0 - c], [u1 - c, -oh_v0], [u0 + c, -oh_v0], [u0, -oh_v0 - c]]);
}
module oled_holder_face() {
  on_face() difference() {
    union() {
      hull() {   // plate with chamfered front edge (oh_ch) and top rear edge (oh_ch_b)
        translate([0, 0, -pn_wall - oh_t]) linear_extrude(0.01)
          intersection() { oh_outline(); translate([pn_oled_u - 50, -oh_vb - 1]) square([100, oh_vb - oh_v0 - oh_ch_b + 1]); }
        translate([0, 0, -pn_wall - oh_t + oh_ch_b]) linear_extrude(oh_t - oh_ch_b - oh_ch) oh_outline();
        translate([0, 0, -pn_wall - 0.01]) linear_extrude(0.01) offset(delta = -oh_ch) oh_outline();
      }
      for (sx = [-1, 1], sv = [-1, 1])
        translate([pn_oled_u + sx * oled_hole_p[0] / 2, -(pn_v + sv * oled_hole_p[1] / 2), 0]) {
          translate([0, 0, -oh_pcb_d]) cylinder(d = 4.5, h = oh_pad_t + 0.01, $fn = 20);
          translate([0, 0, -oh_pcb_d - pcb_t - 1.2]) cylinder(d = oled_peg_d, h = pcb_t + 1.2 + 0.01, $fn = 16);
        }
      // bumps under the rails (at the bottom, ramped upward) and a pull-out rib
      for (s = [-1, 1]) hull() {
        translate([pn_oled_u + s * (oh_w / 2 - oh_lip / 2) - oh_bump_w / 2, -(oh_vb - 1), -pn_wall - oh_t - oh_bump_h]) cube([oh_bump_w, 2, oh_bump_h + 0.01]);
        translate([pn_oled_u + s * (oh_w / 2 - oh_lip / 2) - oh_bump_w / 2, -(oh_vb - 6), -pn_wall - oh_t - 0.01]) cube([oh_bump_w, 0.01, 0.02]);
      }
      translate([pn_oled_u - 12, -(oh_vb - oh_rib_e), -pn_wall - oh_t - oh_rib_h]) cube([24, oh_rib_w, oh_rib_h + 0.01]);
    }
    translate([pn_oled_u, -pn_v, -oh_pcb_d - 0.01]) linear_extrude(oh_t + oh_pad_t + 0.02) square(oh_gl, center = true);
    // cutout for the glass flex bend at the board edge opposite the pins (up to 1.5 mm past the board edge)
    translate([pn_oled_u - oh_fpc_w / 2, -(pn_v + oled_pcb / 2 + 1.5), -oh_pcb_d - 0.01])
      cube([oh_fpc_w, oled_pcb / 2 + 1.5 - oh_gl[1] / 2 + 0.1, oh_t + oh_pad_t + 0.02]);
    // 2026-11-18 (test coupon 7y): the soldered ends of the 4 pins stick out on the glass side to about the glass plane and the plate
    // got in their way -> cutout from the glass cutout to 0.5 mm past the top edge of the module board, 2.2 mm pin clearance up to the front face
    translate([pn_oled_u - oh_pin_w / 2, -pn_v + oh_gl[1] / 2 - 0.1, -oh_pcb_d - 0.01])
      cube([oh_pin_w, oled_pcb / 2 + 0.5 - oh_gl[1] / 2 + 0.1, oh_t + oh_pad_t + 0.02]);
  }
}
oh_pin_w = 14;   // pin cutout width (4 pins at 2.54 = 7.6 between the outer ones + solder joints and header offset on a cheap module)
assert(oh_pin_w / 2 + 0.5 <= oled_hole_p[0] / 2 - 4.5 / 2, "display holder: pin cutout cuts into the pads");
assert(oh_v0 < pn_v - oled_pcb / 2 - 0.5 - 1, "display holder: no strip of the plate left above the pin cutout");
assert(oh_vb - oh_rib_e - oh_rib_w >= pn_v + oled_pcb / 2 + 1.5, "display holder: pull-out rib cuts into the flex cutout");
assert(oh_fpc_w / 2 + 0.5 <= oled_hole_p[0] / 2 - 4.5 / 2, "display holder: flex cutout cuts into the pads");
oh_peg_gl = oled_hole_p[1] / 2 - oled_peg_d / 2 - oh_gl[1] / 2;   // peg distance from the glass cutout
assert(oh_gl[1] / 2 >= max(-oled_win_dv + oled_glass_h / 2, oled_pcb / 2 - 4.25) + 0.3, "display holder: glass does not fit through the cutout");
assert(oh_peg_gl >= 0.5, str("display holder: peg is only ", oh_peg_gl, " mm from the glass cutout"));
assert(oh_gl[0] / 2 + 0.5 <= oh_w / 2 - oh_lip, "display holder: glass cutout reaches under the slot rail");
// Rev G: U-notches sized to the actual cables: J9 H05VV-F 2×0.75 Ø 5.8 -> notch 6.8
// 2026-10-15: J8 = 2 cables side by side Ø4.8 + Ø4 (8.8 mm) -> notch 9.4 (previously 7.2 for LiYCY 12×0.14)
pn_ent_d = [9.4, 6.8];
// ---- Rev E: the button envelope (body + faston terminals + mated connectors, cylinder Ø bt_env_d on the button axis,
// depth bt_depth_max behind the inner wall face) must fit in a case of depth pn_d: in front of the parts on the lid
// (pin header, JST, cable anchors), above the floor, clear of the lid screw posts and away from the OLED (module board) and the switch
// body. The envelope end is both the deepest and the lowest point (the axis points back and down) -> sampling the end disc is enough.
pn_n_in   = [0, cos(pn_tilt), -sin(pn_tilt)];        // button axis into the case
pn_n_up   = [0, sin(pn_tilt),  cos(pn_tilt)];        // direction "up along the front face"
function pn_face_pt(u, v) = [u, -v * sin(pn_tilt), -v * cos(pn_tilt)];
bt_env_pts = [for (u = pn_btn_u, r = [0 : 2.5 : bt_env_d / 2], a = [0 : 15 : 345])
  pn_face_pt(u, pn_v) + (bt_wall + bt_depth_max) * pn_n_in + r * (cos(a) * [1, 0, 0] + sin(a) * pn_n_up)];
pn_rear_free = pn_d - pn_wall - 5;                  // Rev K: cable anchors (5 mm) on the rear wall
pn_floor_in  = pn_seam_z;                           // Rev K: floor = top of the lid
function pn_pil_in(p, m = 1) = len([for (q = pn_pil_xy) if (norm([p[0] - q[0], p[1] - q[1]]) < pn_pil_d / 2 + m && p[2] > pn_seam_z - 0.1) 1]) > 0;
// Rev K: switch body on the left side wall (with soldered wires): [x0, y0, z0, x1, y1, z1]
pn_rk_box = [0, rk_sy - rk_body[0] / 2, rk_sz - rk_body[1] / 2, rk_body[2], rk_sy + rk_body[0] / 2, rk_sz + rk_body[1] / 2];
bt_env_rear  = max([for (p = bt_env_pts) p[1]]);
bt_env_low   = min([for (p = bt_env_pts) p[2]]);
bt_env_boss  = [for (p = bt_env_pts) if (pn_pil_in(p)) p];   // Rev K: lid posts
bt_env_gap_oled = min([for (u = pn_btn_u) abs(u - pn_oled_u)]) - oled_pcb / 2 - bt_env_d / 2;
bt_env_gap_rk   = min([for (u = pn_btn_u, k = [1 : 6], r = [0 : 2.5 : bt_env_d / 2], a = [0 : 30 : 330])
  pt_gap(pn_face_pt(u, pn_v) + (bt_wall + bt_depth_max * k / 6) * pn_n_in + r * (cos(a) * [1, 0, 0] + sin(a) * pn_n_up), pn_rk_box)]);
bt_env_msg = str(" (bt_depth_max = ", bt_depth_max, " mm is a PLACEHOLDER: depth of the CHYAM 16 mm button ~40–45 mm",
                 " not yet confirmed by the seller, update bt_depth_max once confirmed)");
assert(bt_env_rear <= pn_rear_free, str("button envelope (connector ends) reaches the rear wall: Y ",
       bt_env_rear, " > ", pn_rear_free, " -> make the controller deeper (pn_d)", bt_env_msg));
assert(bt_env_low >= pn_floor_in, str("button envelope cuts into the controller floor: Z ", bt_env_low, " < ", pn_floor_in,
       " -> increase pn_h / move pn_v", bt_env_msg));
assert(len(bt_env_boss) == 0, str("button envelope cuts into a lid screw post", bt_env_msg));
assert(bt_env_gap_oled >= 1, str("button envelope collides with the OLED board (gap ", bt_env_gap_oled, " mm)", bt_env_msg));
assert(bt_env_gap_rk >= 1, str("button envelope collides with the switch body on the side wall (gap ", bt_env_gap_rk, " mm)", bt_env_msg));
echo(str("Rev E buttons: envelope Ø", bt_env_d, " × ", bt_depth_max, " mm (PLACEHOLDER), margin to lid ",
         pn_rear_free - bt_env_rear, " mm, to floor ", bt_env_low - pn_floor_in, " mm, to OLED ", bt_env_gap_oled,
         " mm, to switch ", bt_env_gap_rk, " mm, switch cutout ", rk_cut[0], " × ", rk_cut[1], " mm"));
// Rev H: longest overhang of the button plug past the faston tips that still leaves a ≥ 1 mm gap to the floor (the floor is the first
// limit: the envelope end drops by sin(pn_tilt) = 0.26 mm per 1 mm of depth, the gap to the connector board shrinks more slowly, see report).
bt_plug_max_floor = bt_plug_l + (bt_env_low - pn_floor_in - 1) / sin(pn_tilt);
echo(str("Rev H buttons: connector overhang past the fastons at most ", bt_plug_max_floor, " mm (gap to floor ≥ 1 mm, now bt_plug_l = ", bt_plug_l,
         " -> bt_depth_max ", bt_depth_max, ")"));
// Rev H: Bulgin H8650VB switch, 4.8 mm tabs (code H), room above them for 4.8 mm receptacles with 0.75 mm² wire
// Rev K: checks for the switch on the left side wall, desk mounting, lid posts, display holder
assert(rk_sz - rk_cut[1] / 2 >= pn_lip_z1 + 2 && rk_sz + rk_cut[1] / 2 <= -pn_top_t - 2 && rk_sy - rk_cut[0] / 2 >= 10 && rk_sy + rk_cut[0] / 2 <= pn_d - 10,
       "side switch cutout is too close to the top plate, lid, front face or back");
pn_pil_gap_rk = min([for (q = pn_pil_xy) box_gap(pn_pil_box(q), pn_rk_box)]);
assert(pn_pil_gap_rk >= 2, str("lid post is ", pn_pil_gap_rk, " mm from the switch body"));
pn_mnt_gap = min([for (a = pn_mnt_xy, q = pn_pil_xy) norm([a[0] - q[0], a[1] - q[1]]) - pn_csk_d / 2 - pn_pil_d / 2]);
assert(pn_mnt_gap >= 1, str("desk wood screw is ", pn_mnt_gap, " mm from a lid post"));
assert((pn_pil_d - ins_m3_d) / 2 >= 2, "lid post: wall around the M3 insert < 2 mm");
assert(8 - pn_lid_t <= ins_m3_l + ins_m3_xtra, "M3 × 8 lid screw is longer than the insert hole");
assert(min([for (a = pn_mnt_xy) min(a[0] - pn_wall, pn_w - pn_wall - a[0], pn_d - pn_wall - a[1], a[1] - pn_yfi(-pn_top_t))]) >= pn_csk_d / 2 + 0.5,
       "desk wood screw is too close to a wall");
// the wood screws are driven vertically from below: nothing may sit on their axis (buttons, switch, connector board)
pn_mnt_clear = min([for (a = pn_mnt_xy) min(
  min([for (u = pn_btn_u, k = [1 : 6], r = [0 : 2.5 : bt_env_d / 2], ang = [0 : 30 : 330])
    let(p = pn_face_pt(u, pn_v) + (bt_wall + bt_depth_max * k / 6) * pn_n_in + r * (cos(ang) * [1, 0, 0] + sin(ang) * pn_n_up))
    norm([p[0] - a[0], p[1] - a[1]])]),
  gap1(a[0], a[0], pn_rk_box[0], pn_rk_box[3]) + gap1(a[1], a[1], pn_rk_box[1], pn_rk_box[4]))]);
assert(pn_mnt_clear >= 3, str("a button body or the switch sits on the axis of a desk wood screw (", pn_mnt_clear, " mm)"));
// display holder: slots next to the ▲ nut and above the lid lip
oh_gap_nut = (pn_btn_u[0] - bt_nut_ac / 2) - (pn_oled_u + oh_w / 2 + oh_clr + oh_rail_w);
assert(oh_gap_nut >= 0.8, str("display holder slot is ", oh_gap_nut, " mm from the ▲ button nut"));
assert(pn_oled_u - oh_w / 2 - oh_clr - oh_rail_w >= pn_wall + 0.2, "display holder slot cuts into the left side wall");
assert(oh_lip <= (oh_w - oled_pcb) / 2 - 1, "slot rail would touch the display board");
assert(oh_vb - oh_v0 >= oled_pcb + 2, "display holder is shorter than the module");
echo(str("Rev K controller ", pn_w, " × ", pn_d, " × ", pn_h, " mm: lid ", pn_lid_t, " mm, lip ", pn_lip_h, " mm, seam z ", pn_seam_z,
         ", switch on left side wall Y ", rk_sy, " Z ", rk_sz, ", 3 desk wood screws ", pn_mnt_xy, ", lid posts ", pn_pil_xy,
         ", display holder ", oh_w, " × ", oh_vb - oh_v0, " × ", oh_t, " mm (v ", oh_v0, "..", oh_vb, "), slot to ▲ nut gap ", oh_gap_nut,
         " mm, lid post to switch ", pn_pil_gap_rk, " mm, clear on screw axes ", pn_mnt_clear, " mm"));

// ---- Rev F: SKARSTA-PANEL connector board on the lid: position, envelope and gaps (controller coordinates: u = X, Y, z)
// box = [x0, y0, z0, x1, y1, z1]
function gap1(a0, a1, b0, b1) = max(0, a0 - b1, b0 - a1);
function box_gap(a, b) = norm([gap1(a[0], a[3], b[0], b[3]), gap1(a[1], a[4], b[1], b[4]), gap1(a[2], a[5], b[2], b[5])]);
function pt_gap(p, b) = box_gap([p[0], p[1], p[2], p[0], p[1], p[2]], b);
cp_yi   = pn_d - pn_wall;                            // Rev K: inner face of the rear wall (Y)
cp_yb   = cp_yi - cp_so;                             // board rear face
cp_yf   = cp_yb - cp_t;                              // component side
cp_pcb  = [cp_u0, cp_yf, cp_zt - cp_h, cp_u0 + cp_w, cp_yb, cp_zt];
function cp_env_box(c) = let(n = c[1], x = c[2], y = c[3], hw = cp_xh_w / 2 + 0.3, l0 = -2.45, l1 = (n - 1) * 2.5 + 2.45)
  c[4] == 0 ? [cp_u0 + x + l0, cp_yf - cp_plug_h, cp_zt - (y + hw), cp_u0 + x + l1, cp_yf, cp_zt - (y - hw)]
            : [cp_u0 + x - hw, cp_yf - cp_plug_h, cp_zt - (y + l1), cp_u0 + x + hw, cp_yf, cp_zt - (y + l0)];
cp_envs   = [for (c = cp_conn) cp_env_box(c)];       // envelopes of the mated housings (12 mm in front of the board)
cp_solid  = concat([[cp_u0, cp_yf, cp_zt - cp_h, cp_u0 + cp_w, cp_yi, cp_zt]], cp_envs);   // board + posts + envelopes
cp_bb     = [min([for (b = cp_solid) b[0]]), min([for (b = cp_solid) b[1]]), min([for (b = cp_solid) b[2]]),
             max([for (b = cp_solid) b[3]]), max([for (b = cp_solid) b[4]]), max([for (b = cp_solid) b[5]])];
// button envelopes: cylinder Ø bt_env_d from the inner wall face to bt_depth_max (sampled along the axis, by rings and by angle)
bt_env_pts_all = [for (u = pn_btn_u, k = [1 : 6], r = [0 : 2.5 : bt_env_d / 2], a = [0 : 15 : 345])
  pn_face_pt(u, pn_v) + (bt_wall + bt_depth_max * k / 6) * pn_n_in + r * (cos(a) * [1, 0, 0] + sin(a) * pn_n_up)];
// OLED module board (27 × 27 × pcb_t behind the glass): corners and edge midpoints × 2 depths
cp_oled_pts = [for (sx = [-1, 0, 1], sv = [-1, 0, 1], d = [oh_pcb_d, oh_pcb_d + pcb_t])
  pn_face_pt(pn_oled_u + sx * oled_pcb / 2, pn_v + sv * oled_pcb / 2) + d * pn_n_in];
cp_rk_box = pn_rk_box;                               // Rev K: switch on the left side wall
cp_gap_btn  = min([for (p = bt_env_pts_all, b = cp_solid) pt_gap(p, b)]);
cp_gap_oled = min([for (p = cp_oled_pts, b = cp_solid) pt_gap(p, b)]);
cp_gap_rk   = min([for (b = cp_solid) box_gap(cp_rk_box, b)]);
// obstacles on the lid and in the case (except the button bodies): anchors, U-notches, pin header, screw posts, top end stops
cp_obst = concat(
  [for (u = pn_ent_u) ["cable anchor", [u - 4, cp_yi - 5, -19, u + 4, cp_yi, -9]]],
  [for (i = [0 : 1]) ["entry U-notch", [pn_ent_u[i] - pn_ent_d[i] / 2, cp_yi, z_run - pn_ent_d[i] / 2, pn_ent_u[i] + pn_ent_d[i] / 2, pn_d, 0]]],
  [for (q = pn_pil_xy) ["lid post", pn_pil_box(q)]],
  [for (a = pn_mnt_xy) ["desk wood screw (axis)", [a[0] - 2, a[1] - 2, pn_seam_z, a[0] + 2, a[1] + 2, -pn_top_t]]]);
cp_gap_obst = [for (o = cp_obst) [o[0], min([for (b = cp_solid) box_gap(o[1], b)])]];
cp_gap_obst_min = min([for (g = cp_gap_obst) g[1]]);
assert(cp_u0 >= 0 && cp_u0 + cp_w <= pn_w && cp_zt <= -pn_top_t - pn_clr - 2 && cp_zt - cp_h >= -pn_h + pn_wall,
       "SKARSTA-PANEL connector board does not fit in the lid (sticks out of the outline)");
assert((pn_csk_m3 - 3.4) / 2 <= pn_lid_t - 0.6, "lid: countersink for the M3 countersunk screw is almost deeper than the lid");
// 2026-11-18: insert from outside through the rear wall (outer end flush with the back), M3 × cp_scr_l screw from the board into it
cp_scr_tip = cp_yb + cp_scr_l - cp_t;               // screw tip (Y)
cp_scr_eng = cp_scr_tip - (pn_d - ins_m3_l);        // thread engagement in the insert
assert(cp_scr_eng >= 3.5, str("M3 × ", cp_scr_l, " connector board screw has only ", cp_scr_eng, " mm of thread in the insert"));
assert(cp_scr_tip <= pn_d - 0.3, str("M3 × ", cp_scr_l, " connector board screw protrudes from the back of the case"));
assert(cp_so + pn_wall >= ins_m3_l + ins_m3_xtra + 1, "connector board post is shorter than the insert");
assert((cp_boss_d - ins_m3_d) / 2 >= 2, "connector board post: wall around the insert < 2 mm");
bt_env_boss_all = [for (p = bt_env_pts_all) if (pn_pil_in(p, 0.5)) p];
assert(len(bt_env_boss_all) == 0, str("button envelope cuts into a lid screw post", bt_env_msg));
assert(cp_gap_obst_min >= cp_min_gap - 1e-6, str("connector board / envelope collides with a case part (", cp_gap_obst, ")"));
assert(cp_gap_btn >= cp_min_gap, str("connector board envelope is closer than ", cp_min_gap, " mm to the button bodies (", cp_gap_btn, " mm)", bt_env_msg));
assert(cp_gap_oled >= cp_min_gap, str("connector board envelope is closer than ", cp_min_gap, " mm to the OLED module (", cp_gap_oled, " mm)"));
assert(cp_gap_rk >= cp_min_gap, str("connector board envelope is closer than ", cp_min_gap, " mm to the switch body (", cp_gap_rk, " mm)"));
echo(str("Rev F connector board ", cp_w, "×", cp_h, " mm: origin u = ", cp_u0, ", z = ", cp_zt, " (u ", cp_u0, "..", cp_u0 + cp_w,
         ", z ", cp_zt, "..", cp_zt - cp_h, "), posts [u, z] = ", cp_holes_uz, ", component side Y = ", cp_yf,
         ", envelope Y ", cp_bb[1], "..", cp_bb[4]));
// ---- nut pockets (hex collars on the inside of the front face): wall between neighbors and gaps to the surrounding parts
bt_pk_R     = bt_pk_out_ac / 2;
bt_pk_pitch = min([for (i = [0 : len(pn_btn_u) - 2]) pn_btn_u[i + 1] - pn_btn_u[i]]);
bt_pk_wall_between = bt_pk_pitch - bt_pk_af;                 // horizontally between adjacent pockets (flats facing each other)
// collar samples: 6 vertices + 6 edge midpoints × (inner wall face, pocket bottom)
bt_pk_pts = [for (u = pn_btn_u, d = [bt_wall, bt_wall + bt_pk_depth], a = [30 : 30 : 360])
  pn_face_pt(u, pn_v) + d * pn_n_in + (a % 60 == 30 ? bt_pk_R : bt_pk_out_af / 2) * (cos(a) * [1, 0, 0] + sin(a) * pn_n_up)];
bt_pk_top   = max([for (p = bt_pk_pts) p[2]]);
bt_pk_low   = min([for (p = bt_pk_pts) p[2]]);
bt_pk_gap_top   = -pn_top_t - bt_pk_top;                      // to the inner face of the top plate
bt_pk_gap_floor = bt_pk_low - pn_floor_in;                    // to the floor
bt_pk_gap_side  = min(min(pn_btn_u) - bt_pk_out_af / 2 - pn_wall, pn_w - pn_wall - max(pn_btn_u) - bt_pk_out_af / 2);
bt_pk_gap_oled  = min(pn_btn_u) - bt_pk_out_af / 2 - (pn_oled_u + oled_pcb / 2);
bt_pk_gap_rk    = min([for (p = bt_pk_pts) pt_gap(p, cp_rk_box)]);
bt_pk_gap_pcb   = min([for (p = bt_pk_pts, b = cp_solid) pt_gap(p, b)]);
bt_pk_gap_div   = (pn_div_u[0] - 0.4) - (pn_btn_u[1] + bt_pk_out_af / 2);   // to the divider line (engraved 0.6 mm deep on the outside)
bt_pk_rear      = max([for (p = bt_pk_pts) p[1]]);
assert(bt_pk_wall_between >= 1.2 - 1e-6, str("wall between nut pockets ", bt_pk_wall_between, " mm < 1.2 mm"));
assert(bt_pocket || bt_nut_ac + 0.5 <= bt_pk_pitch, str("without pockets: the nut (", bt_nut_ac, " mm across corners) cannot turn between neighbors (pitch ", bt_pk_pitch, ") -> enable bt_pocket"));
assert(bt_pk_gap_top >= 2, str("nut pocket collars are ", bt_pk_gap_top, " mm from the top plate (< 2)"));
assert(bt_pk_gap_floor >= 2, str("nut pocket collars are ", bt_pk_gap_floor, " mm from the floor (< 2)"));
assert(bt_pk_gap_side >= 2, str("nut pocket collars are ", bt_pk_gap_side, " mm from the side wall (< 2)"));
assert(bt_pk_gap_oled >= 2, str("pocket collar is ", bt_pk_gap_oled, " mm from the OLED board (< 2)"));
assert(bt_pk_gap_rk >= 2, str("pocket collars are ", bt_pk_gap_rk, " mm from the switch body (< 2)"));
assert(bt_pk_gap_pcb >= cp_min_gap, str("pocket collars are ", bt_pk_gap_pcb, " mm from the connector board envelope on the lid"));
assert(bt_pk_gap_div >= 1, str("pocket collar reaches the divider line (", bt_pk_gap_div, " mm)"));
echo(str("Rev H nut pockets: wall between neighbors ", bt_pk_wall_between, " mm (pitch ", bt_pk_pitch, ", pocket af ", bt_pk_af,
         ", depth ", bt_pk_depth, "), collar af ", bt_pk_out_af, ". Gaps: top plate ", bt_pk_gap_top, ", floor ", bt_pk_gap_floor,
         ", side ", bt_pk_gap_side, ", OLED ", bt_pk_gap_oled, " (u), switch ", bt_pk_gap_rk, ", connector board ", bt_pk_gap_pcb,
         ", divider line ", bt_pk_gap_div, " mm (u). Deepest collar point Y ", bt_pk_rear));
echo(str("Rev F board envelope gaps: to button bodies ", cp_gap_btn, " mm, to OLED ", cp_gap_oled, " mm, to switch ", cp_gap_rk,
         " mm (min ", cp_min_gap, "), to lid parts ", cp_gap_obst));
echo(str("Rev K MIRS-201-4 switch on the left side wall: cutout ", rk_cut[0], " × ", rk_cut[1], " mm (Y × Z), body ", rk_body, " mm (X PLACEHOLDER), center Y ", rk_sy, " Z ", rk_sz));
module pn_xz(y0, t) { translate([0, y0, 0]) rotate([90, 0, 0]) linear_extrude(t) children(); }   // XZ 2D -> Y y0-t..y0
// ---- label inlay (same shapes as the engraving, 0.05 lower -> flush with the front face in renders)
module pn_inlay_white(g = 0.05) { on_face() translate([0, 0, -pn_lab_d]) linear_extrude(pn_lab_d - g) pn_labels_white(); }
// ---- purchased parts (visualization only)
// 2026-10-15: Torx drive mark (6 lobes) on wood screw and machine screw heads in renders (previously a cross)
module torx_mark(l, w, z) { for (a = [0, 60, 120]) rotate([0, 0, a]) translate([-l / 2, -w / 2, z]) cube([l, w, 0.1]); }

module pn_hardware() {
  // 16 mm buttons (Rev C.2): bezel + cap with illuminated symbol and LED ring, nut, body, faston terminals
  for (i = [0 : len(pn_btn_u) - 1]) on_face() translate([pn_btn_u[i], -pn_v, 0]) pn_button(i);
  // OLED: glass behind the window, blue module board, "glowing" text
  on_face() translate([pn_oled_u, -pn_v, 0]) {
    color(C_GLASS) translate([-oled_pcb / 2, -oled_win_dv - oled_glass_h / 2, -oh_pcb_d]) cube([oled_pcb, oled_glass_h, oled_glass_t]);   // 0.1 mm behind the front face
    color(C_PCB_BLUE) translate([-oled_pcb / 2, -oled_pcb / 2, -oh_pcb_d - pcb_t]) cube([oled_pcb, oled_pcb, pcb_t]);
    color(C_PIX) translate([0, 1.2, -pn_wall + 0.02]) linear_extrude(0.05)
      text("75.0 cm", size = 3.5, font = pn_font, halign = "center", valign = "center");
    // status bar: desk position between h_min and h_max
    color(C_PIX) translate([0, 0, -pn_wall + 0.02]) linear_extrude(0.05) {
      translate([-9.5, -4.6]) difference() { square([19, 1.8]); translate([0.3, 0.3]) square([18.4, 1.2]); }
      translate([-9.5 + 0.6, -4.6 + 0.6]) square([(19 - 1.2) * (desk_h - h_min) / (h_max - h_min), 0.6]);
    }
  }
  // Rev K: rocker switch on the LEFT side wall (black bezel + rocker outside, body with wires inside)
  translate([0, rk_sy, rk_sz]) {
    color(C_BTN) translate([-1.5, -(rk_cut[0] + 2) / 2, -(rk_cut[1] + 2) / 2]) cube([1.5, rk_cut[0] + 2, rk_cut[1] + 2]);
    color([0.14, 0.14, 0.15]) hull() {
      translate([-2.0, -rk_cut[0] / 2 + 1.5, -rk_cut[1] / 2 + 1.5]) cube([0.5, rk_cut[0] - 3, rk_cut[1] - 3]);
      translate([-4.6, rk_cut[0] / 2 - 4, -rk_cut[1] / 2 + 1.5]) cube([3, 2.5, rk_cut[1] - 3]);
    }
    color(C_HDR) translate([pn_wall, -rk_body[0] / 2, -rk_body[1] / 2]) cube([rk_body[2] - pn_wall, rk_body[0], rk_body[1]]);
  }
  // Rev K: 3 desk wood screws (countersunk from inside, head in the top plate) and 4 lid screws (countersunk from below)
  for (a = pn_mnt_xy) translate([a[0], a[1], -pn_top_t - 0.25]) {
    color(C_SCREW) cylinder(d = pn_csk_d - 0.3, h = 0.3, $fn = 32);
    color(C_HDR) torx_mark(3.6, 0.9, -0.02);
  }
  for (q = pn_pil_xy) translate([q[0], q[1], -pn_h - 0.05]) {
    color(C_SCREW) cylinder(d = 6.7, h = 0.3, $fn = 24);
    color(C_HDR) cylinder(d = 2.3, h = 0.32, $fn = 6);   // 2 mm hex socket
  }
  // Rev F: SKARSTA-PANEL connector board on the lid (J8 plugs directly into it)
  cp_model();
}
// Rev F: SKARSTA-PANEL connector board + housings (visible body) and translucent envelope of the mated housings
module cp_cube(b) { translate([b[0], b[1], b[2]]) cube([b[3] - b[0], b[4] - b[1], b[5] - b[2]]); }
module cp_model() {
  color(C_PCB) difference() {
    cp_cube(cp_pcb);
    for (p = cp_holes_uz) translate([p[0], cp_yf - 1, p[1]]) rotate([-90, 0, 0]) cylinder(d = 3.2, h = cp_t + 2, $fn = 20);
  }
  color(C_SCREW) for (p = cp_holes_uz) translate([p[0], cp_yf - 1.5, p[1]]) rotate([-90, 0, 0]) cylinder(d = 5.5, h = 1.5, $fn = 20);
  for (c = cp_conn) {
    e = cp_env_box(c);
    color(C_JST) cp_cube([e[0], cp_yf - cp_hdr_h, e[2], e[3], cp_yf, e[5]]);
    if (cp_show_env) color([0.95, 0.75, 0.10, 0.18]) cp_cube([e[0], e[1], e[2], e[3], cp_yf - cp_hdr_h, e[5]]);
  }
}
// button symbol (2D, Y axis = up along the front face)
module bt_symbol(i) {
  if (i < 2) scale(1.2) pn_tri(i == 0);
  else text(str(i - 1), size = 6.2, font = pn_font, halign = "center", valign = "center");
}
// one button in front-face coordinates: Z = 0 outer front face, +Z outward
module pn_button(i) {
  zt = bt_bezel_h;
  color(C_BT_SHELL) {
    cylinder(d = bt_bezel_d, h = zt - 0.5, $fn = 64);
    translate([0, 0, zt - 0.5]) cylinder(d1 = bt_bezel_d, d2 = bt_bezel_d - 1.2, h = 0.5, $fn = 64);
  }
  // LED ring in the bezel + dark gap around the cap
  color(C_GLOW) translate([0, 0, zt - 0.02]) difference() { cylinder(d = 15.0, h = 0.06, $fn = 64); cylinder(d = 13.8, h = 1, center = true, $fn = 64); }
  color(C_BT_CAP) translate([0, 0, zt - 0.3]) cylinder(d = 13.0, h = 0.28, $fn = 56);
  // laser-etched symbol (backlit)
  color(C_GLOW) translate([0, 0, zt - 0.03]) linear_extrude(0.06) bt_symbol(i);
  // night render: soft translucent glow above the symbol and ring
  if (night) color(concat(C_HALO, 0.28)) translate([0, 0, zt + 0.08]) linear_extrude(0.02) {
    offset(r = 0.7, $fn = 12) bt_symbol(i);
    difference() { circle(d = 16.2, $fn = 64); circle(d = 12.8, $fn = 64); }
  }
  if (night) color(concat(C_HALO, 0.10)) translate([0, 0, zt + 0.14]) linear_extrude(0.02)
    difference() { circle(d = 18.0, $fn = 64); circle(d = 11.8, $fn = 64); }
  // behind the wall: nut, thread, switch base, 6 faston tabs with mated connectors
  color(C_NUT) translate([0, 0, -bt_wall - bt_nut_h]) rotate(30) cylinder(d = bt_nut_ac, h = bt_nut_h, $fn = 6);
  color(C_NUT) translate([0, 0, -bt_wall - 14]) cylinder(d = 15.8, h = 14, $fn = 48);
  color(C_HDR) translate([0, 0, -bt_wall - bt_body]) cylinder(d = 18, h = bt_body - 14, $fn = 48);
  for (p = [[-4.5, -4.5], [4.5, -4.5], [-4.5, 4.5], [4.5, 4.5], [-4.5, 0], [4.5, 0]])
    translate([p[0], p[1], -bt_wall - bt_body]) {
      color(C_FASTON) translate([-0.25, -1.4, -bt_tab]) cube([0.5, 2.8, bt_tab]);
      color(p[1] == 0 ? [0.85, 0.15, 0.15] : [0.25, 0.35, 0.80]) translate([-1.6, -2.0, -bt_tab - bt_plug_l]) cube([3.2, 4.0, bt_plug_l + bt_tab - 2]);
    }
}
// complete controller in local coordinates (in color)
pn_lid_drop = 0;    // PART panel_view / panel_inside: how far to drop the lid (exploded view)
module pn_assembled() {
  color(C_PNL) pn_shell(emb = false);
  color(C_PNL) translate([0, 0, -pn_lid_drop]) pn_lid();
  color([0.20, 0.45, 0.75]) oled_holder_face();
  color(C_INLAY) pn_inlay_white();
  pn_hardware();
}
module pn_mounted() { translate([pn_x0, pn_y0, 0]) pn_assembled(); }
// print orientation: front face on the bed (90° rotation + tilt), lid outer side down
// Rev K: case with its top plate on the bed (open bottom facing up), lid outer face down, display holder flat
module pn_print_place() { translate([-pn_w / 2, (pn_d - pn_h * tan(pn_tilt)) / 2, 0]) rotate([180, 0, 0]) children(); }
module pn_print_front() { pn_print_place() pn_shell(); }
// 2026-11-18: supports under the ceilings of the OLED window and the switch cutout. Printed upside down -> the ceiling is the edge with larger v
// (window) / the bottom edge of the cutout (switch). The boxes only mark the areas where supports get painted in the slicer.
pn_test_x1 = 62;  pn_test_y1 = 24;                   // test coupon: x 0..62, y from the front face to 24 (full height)
pn_test_dx = pn_w / 2 - pn_test_x1 / 2;              // shift the coupon to the bed center
pn_test_sh = -(oh_w + 6) / 2;                        // shift the whole set (coupon + display holder 6 mm beside it) to the center
module pn_test_region() { translate([-1, -30, -pn_h - 2]) cube([pn_test_x1 + 1, pn_test_y1 + 30, pn_h + 4]); }
// 2026-11-18: separate test coupon for the switch cutout (the side wall is now 2.04 instead of the tested 2.2): piece of the left side wall
// x 0..10 (side wall + strip of the top plate as a foot), y 26..56.4 (between the lid posts), from the top plate to 3 mm below the cutout,
// in the same orientation as the case (side wall vertical, cutout ceiling supported)
pn_test_rk = [10, 26, 56.4];
module pn_test_rk_region() {
  z0 = rk_sz - rk_cut[1] / 2 - 3;
  translate([-1, pn_test_rk[1], z0]) cube([pn_test_rk[0] + 1, pn_test_rk[2] - pn_test_rk[1], -z0 + 1]);
}
module pn_test_rk_place() { pn_print_place() children(); }
assert(pn_test_rk[1] - rk_sy + rk_cut[0] / 2 <= -3 && pn_test_rk[2] - rk_sy - rk_cut[0] / 2 >= 3, "switch test coupon: side wall piece lacks 3 mm around the cutout");
assert(pn_test_rk[1] >= pn_pil_xy[0][1] + pn_pil_d / 2 + 1 && pn_test_rk[2] <= pn_pil_xy[2][1] - pn_pil_d / 2 - 0.5, "switch test coupon: side wall piece cuts into a lid post");
module pn_enf_oled() {
  vb = pn_v + oled_win_dv + oled_win[1] / 2;          // bottom edge of the window (ceiling when printing)
  pn_face_box(pn_oled_u - oled_win[0] / 2 - 2, pn_oled_u + oled_win[0] / 2 + 2, vb - 1, vb + 2, -pn_wall - 1, 1);
}
module pn_enf_switch() {
  zb = rk_sz - rk_cut[1] / 2;                         // bottom edge of the cutout (ceiling when printing)
  translate([-1, rk_sy - rk_cut[0] / 2 - 1, zb - 1]) cube([pn_wall + 2, rk_cut[0] + 2, 2]);
}
module pn_print_inlay() { translate([-pn_w / 2, 0, 0]) rotate([90 + pn_tilt, 0, 0]) pn_inlay_white(0); }
module pn_print_back() { translate([-pn_w / 2, -(pn_d - pn_h * tan(pn_tilt)) / 2, pn_h]) pn_lid(); }
module pn_print_holder() {   // plate outer face down, pegs up
  // 2026-11-18: PINS label removed, the pin cutout now sits in its place (it shows by itself where the pins go)
  translate([0, 0, -pn_wall]) rotate([180, 0, 0]) rotate([-(90 - pn_tilt), 0, 0]) translate([-pn_oled_u, 0, 0]) oled_holder_face();
}

// ============================================================ ASSEMBLIES: full / box / leg
module leg_with_drive() {
  desk_full();
  ikea_leg(outer_l);
  leg_lower();
  drive_unit(show_guard);                                        // Rev I: GM37 motor behind the rear face of the leg + bracket + guard
  limit_switches();
  if (show_floor) floor_patch();
}
module full_build() {
  leg_with_drive();
  place_box() enclosure(lid = true);
  under_desk_power();
  pn_mounted();
  cables_all();
}
// beauty shot: only the desktop (light wood) and the controller under the front edge + link cables
// opaque desktop 0.05 mm higher -> no z-fighting with parts touching the underside of the desktop (Z = 0)
module desk_opaque() {
  color(C_WOOD) translate([desk_x0, desk_front_y, 0.05]) cube([desk_x1 - desk_x0, desk_back_y - desk_front_y, top_t - 0.05]);
}
// rear view into the controller without the lid: SKARSTA-PANEL connector board with envelope, button bodies, OLED, switch
pi_cut_y = -1000;   // PART panel_inside: section cut, removes everything with local Y < pi_cut_y (front view of the board components)
module panel_inside() {
  translate([pn_x0, pn_y0, 0]) intersection() {
    union() { color(C_PNL) pn_shell(emb = false); pn_hardware(); }
    translate([-10, max(pi_cut_y, -500), -200]) cube([pn_w + 20, 1000, 400]);
  }
}
module panel_view() {
  desk_opaque();
  color(C_EDGE) translate([desk_x0, desk_front_y - 0.3, 0.3]) cube([desk_x1 - desk_x0, 0.3, top_t - 0.6]);   // edge band (ABS)
  pn_mounted();
  link_cables();
}
// bottom view of the whole desktop underside with labels (labels in a plane below everything -> nothing hides them)
ul_z    = -outer_l - 200;
ul_font = "Helvetica:style=Bold";
C_UL_TXT = [0.10, 0.10, 0.12];
module ul_text(x, y, lines, s = 17, ha = "left", col = C_UL_TXT) {
  color(col) for (i = [0 : len(lines) - 1]) translate([x, y + i * s * 1.45, ul_z]) rotate([180, 0, 0])
    linear_extrude(1) text(lines[i], size = s, font = ul_font, halign = ha, valign = "center");
}
module ul_arrow(a, b, d = 3, head = 16, col = C_ARROW) {
  L = norm(b - a);  ang = atan2(b[1] - a[1], b[0] - a[0]);
  color(col) translate([a[0], a[1], ul_z - 2]) rotate([0, 0, ang]) rotate([0, 90, 0]) {
    cylinder(d = d, h = L - head, $fn = 12);
    translate([0, 0, L - head]) cylinder(d1 = 3.4 * d, d2 = 0, h = head, $fn = 16);
  }
}
module under_layout() {
  desk_opaque();
  ikea_leg(outer_l);
  drive_unit(show_guard);                                        // Rev I: GM37 motor behind the rear face of the leg + bracket + guard
  limit_bottom();
  place_box() enclosure(lid = true);
  under_desk_power();
  pn_mounted();
  cables_all();
  // labels (bottom view: right = +X, top = front edge)
  ul_text(-330, desk_front_y - 40, ["FRONT EDGE: you sit here"], 18, "center", [0.35, 0.35, 0.38]);
  ul_text(-330, desk_back_y + 40, ["REAR EDGE: against the wall"], 18, "center", [0.35, 0.35, 0.38]);
  ul_text(-735, -298, ["FRONT: controller only"], 20);
  ul_arrow([-425, -298], [pn_x0 - 9, -298]);
  ul_text(-735, 95, ["REAR, hidden:", "electronics box, power supply, power strip"], 20);
  ul_arrow([-280, 150], [-280, 205]);
  ul_arrow([psu_px + 30, 150], [psu_px + 30, ps_y0 + 6]);     // Rev E: power supply plugged into the power strip
  ul_arrow([-665, 150], [-665, 318]);
  ul_text(-175, -60, ["cable to controller"], 16, "right");
  ul_arrow([-170, -60], [-143, -60], 2.5, 12);
  ul_text(-20, 300, ["motor + bracket (behind the leg)"], 16, "center");
  ul_arrow([0, 286], [0, gm_y1 + 6], 2.5, 12);
}
module leg_build() {
  leg_with_drive();
  motor_terminals();
  switch_cables();
}

// ============================================================ EXPLAINER IMAGE (PART leg_explain)
// Right leg twice side by side: left with the desk down (h_min), right with it up (h_max). Scene coordinates:
// Z = 0 floor. What MOVES with the desk = blue outer tube (+ desktop, box, motor, bottom limit switch, cable,
// clips). What STAYS = gray inner tube, foot and orange ramp (cam).
ex_dx     = 1000;                    // spacing of the two copies in X
ex_rx     = 84;                      // camera (gimbal), the labels are rotated the same way -> facing the camera
ex_rz     = 14;
ex_font   = "Helvetica:style=Bold";
ex_ts     = 22;                      // label size [mm]
ex_d_sw   = 6;                       // limit switch cables drawn thicker (readability)
ex_clip_z = [-130, -280, -430];      // cable clips on the outer tube (desk coords), 15 cm pitch
C_MOVE    = [0.27, 0.51, 0.75];      // moves: outer tube (steel blue)
C_FIXED   = [0.62, 0.62, 0.62];      // stays: inner tube
C_EX_DESK = [0.86, 0.76, 0.58];
C_EX_CAB  = [0.55, 0.12, 0.72];      // bottom limit switch cable (purple for emphasis)
C_EX_CLIP = [1.00, 0.84, 0.10];
C_TXT     = [0.12, 0.12, 0.14];
C_ARROW   = [0.12, 0.20, 0.32];      // dark blue-gray (red only for real errors)
// screen axes (for labels in a plane perpendicular to the view)
function ex_rot(v) = let(a = ex_rx, b = ex_rz,
  rx = [v[0], v[1] * cos(a) - v[2] * sin(a), v[1] * sin(a) + v[2] * cos(a)])
  [rx[0] * cos(b) - rx[1] * sin(b), rx[0] * sin(b) + rx[1] * cos(b), rx[2]];
ex_u = ex_rot([1, 0, 0]);  ex_v = ex_rot([0, 1, 0]);  ex_n = ex_rot([0, 0, 1]);
ex_D = 900;                                             // label plane in front of the scene
function scr(u, v) = u * ex_u + v * ex_v + ex_D * ex_n;
function su(p) = p * ex_u;                              // world -> screen
function sv(p) = p * ex_v;
function onplane(p) = scr(su(p), sv(p));

module ex_text(u, v, lines, s = ex_ts, ha = "left", col = C_TXT) {
  color(col) for (i = [0 : len(lines) - 1]) translate(scr(u, v - i * s * 1.45)) rotate([ex_rx, 0, ex_rz])
    linear_extrude(1) text(lines[i], size = s, font = ex_font, halign = ha, valign = "baseline");
}
module ex_swatch(u, v, col, w = 40, h = 24) {
  color(col) translate(scr(u, v)) rotate([ex_rx, 0, ex_rz]) linear_extrude(1) square([w, h]);
}
// arrow in the label plane: from screen point [u, v] to 3D point p (tip exactly above the part)
module ex_arrow(uv, p, d = 4, head = 22) {
  a = scr(uv[0], uv[1]);  b = onplane(p);  L = norm(b - a);  dir = (b - a) / L;
  color(C_ARROW) translate(a) rotate([0, acos(dir[2]), atan2(dir[1], dir[0])]) {
    cylinder(d = d, h = L - head, $fn = 12);
    translate([0, 0, L - head]) cylinder(d1 = 3.2 * d, d2 = 0, h = head, $fn = 16);
  }
}
// clip (P-clip / cable tie) around the outer tube + bottom limit switch cable
module ex_clip(z, h = 9) {
  color(C_EX_CLIP) translate([0, leg_cy, z - h / 2]) linear_extrude(h) difference() {
    hull() { square([leg_w + 4, leg_d + 4], center = true); translate([sr_x, sr_yt - leg_cy]) circle(d = ex_d_sw + 4, $fn = 16); }
    hull() { square([leg_w, leg_d], center = true); translate([sr_x, sr_yt - leg_cy]) circle(d = ex_d_sw, $fn = 16); }
  }
}
// parts that MOVE with the desk (desk coords)
module ex_moving() {
  // desktop section reaching the rear edge: box at the back (Rev C), controller at the front
  color(C_EX_DESK) translate([-420, desk_front_y, 0.05]) cube([desk_x1 + 420, desk_back_y - desk_front_y, top_t - 0.05]);
  pn_mounted();
  ikea_leg(outer_l, C_MOVE);
  drive_unit(false);                                             // Rev I: GM37 motor behind the leg + bracket (guard not drawn here)
  motor_terminals();
  place_box() enclosure(lid = true);
  limit_bottom();
  cable(r_sw_bot, ex_d_sw, C_EX_CAB, 2);
  for (z = ex_clip_z) ex_clip(z);
}
// parts that STAY (modules are relative to floor_z = −(desk_h − top_t))
module ex_fixed() {
  leg_lower(C_FIXED);
  tube_collar(C_CAM);
}
function ex_mv(H) = H - top_t;                          // offset desk coords -> scene at height H
ex_fx = desk_h - top_t;
module ex_copy(x, H) {
  translate([x, 0, ex_mv(H)]) ex_moving();
  translate([x, 0, ex_fx]) ex_fixed();
}
// arrow target points (scene)
function ex_pm(x, H, p) = [x + p[0], p[1], ex_mv(H) + p[2]];
ex_A = 0;  ex_B = ex_dx;
p_sw_bot  = ex_pm(ex_A, h_stop, [sw_bot_x, sw_bot_face_y - sw_h / 2, z_rb + sw_l / 2]);
p_cam_bot = [ex_A + sw_bot_x - 7, y_dwell, foot_h + bot_dwell_h - 3];
p_sw_botB = ex_pm(ex_B, h_max, [sw_bot_x, sw_bot_face_y - sw_h / 2, z_rb + sw_l / 2]);
p_clipB   = [for (z = ex_clip_z) ex_pm(ex_B, h_max, [sr_x, sr_yt + ex_d_sw, z])];
p_outerB  = ex_pm(ex_B, h_max, [-leg_w / 2, leg_cy - leg_d / 2, -360]);
p_cabB    = ex_pm(ex_B, h_max, [sr_x, sr_yt + ex_d_sw / 2, -205]);
p_innerB  = [ex_B - in_w / 2, leg_cy - in_d / 2, 330];
p_boxA    = ex_pm(ex_A, h_stop, [box_x0 + 20, box_y0, -box_h + 10]);

ex_inv = -520;                                           // screen height of the zoom inset centers (below the floor)
ex_ink = 4;                                              // inset magnification
// point p near P -> its image in the inset centered at screen point c
function ex_inq(P, c, p) = c[0] * ex_u + c[1] * ex_v + ex_ink * (p - P);
module ex_frame(c, w, h, t = 3, col = C_TXT) {
  color(col) translate(scr(c[0], c[1])) rotate([ex_rx, 0, ex_rz]) linear_extrude(1) difference() {
    square([w + 2 * t, h + 2 * t], center = true); square([w, h], center = true); }
}
module ex_ring(p, r = 55, t = 3) {
  color(C_TXT) translate(onplane(p)) rotate([ex_rx, 0, ex_rz]) linear_extrude(1) difference() { circle(r); circle(r - t); }
}
module ex_line(a, b, d = 2.5) {                         // thin line in the label plane (a, b = screen points)
  A = scr(a[0], a[1]);  B = scr(b[0], b[1]);  L = norm(B - A);  dir = (B - A) / L;
  color(C_TXT) translate(A) rotate([0, acos(dir[2]), atan2(dir[1], dir[0])]) cylinder(d = d, h = L, $fn = 8);
}
// zoom inset: scene crop around P (bx = [min, max] relative to P), magnified ex_ink×, drawn centered at c
module ex_inset(P, c, bx, title) {
  cs = [for (x = [bx[0][0], bx[1][0]], y = [bx[0][1], bx[1][1]], z = [bx[0][2], bx[1][2]]) ex_ink * [x, y, z]];
  us = [for (q = cs) q * ex_u];  vs = [for (q = cs) q * ex_v];
  m = 20;  mt = 55;                                     // mt = room for the title at the top of the frame
  w = max(us) - min(us) + 2 * m;  h = max(vs) - min(vs) + m + mt;
  fc = [c[0] + (max(us) + min(us)) / 2, c[1] + (max(vs) + min(vs)) / 2 + (mt - m) / 2];
  translate(c[0] * ex_u + c[1] * ex_v) scale(ex_ink) translate(-P) intersection() {
    children();
    color([0.93, 0.93, 0.93]) translate(P + bx[0]) cube(bx[1] - bx[0]);   // cut faces light gray
  }
  ex_frame(fc, w, h);
  ex_ring(P);
  ex_line([su(P), sv(P) - 55], [fc[0], fc[1] + h / 2 + 3]);
  ex_text(fc[0] - w / 2 + 14, fc[1] + h / 2 - 32, [title], ex_ts, "left");
}
module leg_explain() {
  ex_copy(ex_A, h_stop);
  ex_copy(ex_B, h_max);
  color(C_FLOOR) translate([-560, -420, -2]) cube([ex_B + 1000, 840, 2]);
  // titles
  ex_text(su([ex_A - 90, 0, 0]), sv([0, 0, h_stop]) + 70, [str("DESK DOWN (", h_stop / 10, " cm)")], 40, "center");
  ex_text(su([ex_B - 90, 0, 0]), sv([0, 0, h_max]) + 70, [str("DESK UP (", h_max / 10, " cm)")], 40, "center");
  // legend
  lu = su([ex_A - 850, 0, 0]);  lv = sv([0, 0, 1200]);
  ex_swatch(lu, lv - 4, C_MOVE);
  ex_text(lu + 55, lv, ["MOVES WITH THE DESK: desktop, box (at the back),", "controller, motor, outer tube, bottom limit switch,", "cable and clips"]);
  ex_swatch(lu, lv - 126, C_FIXED, 20);  ex_swatch(lu + 20, lv - 126, C_CAM, 20);
  ex_text(lu + 55, lv - 122, ["STAYS IN PLACE: inner tube, foot", "and ramp (cam)"]);
  ex_text(lu, lv - 222, ["-> the cable travels with the bottom limit switch:", "nothing dangles, nothing gets stretched"], ex_ts, "left", C_ARROW);
  // copy B on the right: bottom limit switch cable clips
  c1 = [su(p_clipB[1]) + 180, sv(p_clipB[1])];
  ex_text(c1[0], c1[1] - 7, ["cable clip", "~ every 15 cm"]);
  for (p = p_clipB) ex_arrow([c1[0] - 12, c1[1]], p);
  // zoom insets (4× detail) below both copies: bottom limit switch on the ramp when down, free when up
  ex_inset(p_sw_bot, [su(p_sw_bot), ex_inv], [[-70, -60, -38], [70, 70, 72]], "ZOOM 4×: desk down") ex_copy(ex_A, h_stop);
  ex_inset(p_sw_botB, [su(p_sw_botB), ex_inv], [[-70, -60, -38], [70, 70, 72]], "ZOOM 4×: desk up") ex_copy(ex_B, h_max);
  qa = ex_inq(p_sw_bot, [su(p_sw_bot), ex_inv], p_sw_bot);
  qc = ex_inq(p_sw_bot, [su(p_sw_bot), ex_inv], p_cam_bot);
  a1 = [su(qa) - 370, sv(qa) + 170];
  ex_text(a1[0], a1[1] + 22, ["bottom limit switch", "(roller switch)"], ex_ts, "right");
  ex_arrow([a1[0] + 12, a1[1]], qa);
  a2 = [su(qc) - 370, sv(qc) - 150];
  ex_text(a2[0], a2[1] + 15, ["ramp: the limit switch", "clicks here"], ex_ts, "right");
  ex_arrow([a2[0] + 12, a2[1]], qc);
  qt = ex_inq(p_sw_botB, [su(p_sw_botB), ex_inv], p_sw_botB);
  t1 = [su(qt) + 330, sv(qt) + 170];
  ex_text(t1[0], t1[1] - 7, ["bottom limit switch", "(free when up)"]);
  ex_arrow([t1[0] - 12, t1[1]], qt);
  // copy B on the left: cable, outer and inner tube (text right-aligned, arrow after it)
  k1 = [su(p_cabB) - 170, sv(p_cabB) + 60];
  ex_text(k1[0], k1[1] - 7, ["limit switch cable", "(purple, moves with the tube)"], ex_ts, "right", C_EX_CAB);
  ex_arrow([k1[0] + 12, k1[1]], p_cabB);
  o1 = [su(p_outerB) - 170, sv(p_outerB)];
  ex_text(o1[0], o1[1] - 7, ["outer tube", "(moves)"], ex_ts, "right");
  ex_arrow([o1[0] + 12, o1[1]], p_outerB);
  i1 = [su(p_innerB) - 170, sv(p_innerB)];
  ex_text(i1[0], i1[1] - 7, ["inner tube", "(stays)"], ex_ts, "right");
  ex_arrow([i1[0] + 12, i1[1]], p_innerB);
}

// ============================================================ PRINTABLE PARTS Rev E (print orientations, PETG)
// Test coupon for the Bulgin H8650VB switch + 16 mm button: two walls as in the controller case, a vertical
// pn_wall wall with cutout rk_cut (in the case the cutout is in an almost vertical bottom wall -> same print direction, the top edge
// of the cutout gets bridged the same way) and a horizontal pn_wall plate (+ bt_pad reinforcement as behind the buttons) with hole bt_hole
// (the case front face prints on the bed). The switch slides in from the plate side, the button from below. No supports.
cpn_m = 7;                                     // margin around the switch cutout
// 2026-11-17: display window test coupon: section of the front face around the OLED with the same window (chamfer), 4 pads
// and 4 pegs as in pn_shell. Local frame as in on_face(): z = 0 outer front face, −z inward, +y up toward the top edge.
module oled_coupon() {
  W = oled_pcb + 10;  H = oled_pcb + 10;
  difference() {
    union() {
      translate([-W / 2, -H / 2, -pn_wall]) cube([W, H, pn_wall]);
      for (sx = [-1, 1], sv = [-1, 1]) translate([sx * oled_hole_p[0] / 2, -sv * oled_hole_p[1] / 2, 0]) {
        translate([0, 0, -pn_wall - oled_glass_t]) cylinder(d = 4.5, h = oled_glass_t + 0.3, $fn = 20);
        translate([0, 0, -pn_wall - oled_glass_t - pcb_t - 1.2]) cylinder(d = oled_peg_d, h = pcb_t + 1.3, $fn = 16);
      }
    }
    translate([0, -oled_win_dv, 0]) hull() {
      translate([0, 0, -pn_wall - 1]) linear_extrude(pn_wall) square(oled_win, center = true);
      linear_extrude(0.6) square(oled_win + [2, 2], center = true);
    }
  }
}
module print_oled_coupon() {                         // front face on the bed like the case, "PINS" label at the top next to the pin edge
  H = oled_pcb + 10;
  difference() {
    rotate([180, 0, 0]) oled_coupon();
    translate([0, -(H / 2 - 3.5), pn_wall - 0.4]) linear_extrude(1)
      text("PINS", size = 3.2, font = pn_font, halign = "center", valign = "center");
  }
}
module rocker_coupon() {
  W = rk_cut[0] + 2 * cpn_m;
  H = pn_wall + cpn_m + rk_cut[1] + cpn_m;
  bc = pn_wall + 21;                           // button hole axis distance from the wall (clear of the switch rocker)
  D = bc + bt_pk_out_ac / 2 + 4;
  difference() {
    union() {
      cube([W, pn_wall, H]);                                                  // wall with cutout
      linear_extrude(pn_wall) hull() {                                        // plate with button hole
        square([W, 1]);
        for (x = [3, W - 3]) translate([x, D - 3]) circle(r = 3, $fn = 24);
      }
      translate([W / 2, bc, pn_wall - 0.01]) rotate(30) cylinder(d = bt_pk_out_ac, h = bt_pad + 0.01, $fn = 6);   // reinforcement
      if (bt_pocket) translate([W / 2, bc, pn_wall + bt_pad - 0.01]) rotate(30) cylinder(d = bt_pk_out_ac, h = bt_pk_depth + 0.01, $fn = 6);   // pocket collar
      for (x = [0, W - 2]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(2)                  // ribs
        polygon([[pn_wall - 0.01, pn_wall - 0.01], [pn_wall - 0.01, H * 0.6], [12, pn_wall - 0.01]]);
    }
    translate([W / 2 - rk_cut[0] / 2, -1, pn_wall + cpn_m]) cube([rk_cut[0], pn_wall + 2, rk_cut[1]]);
    translate([W / 2, bc, -1]) cylinder(d = bt_hole, h = pn_wall + bt_pad + bt_pk_depth + 2, $fn = 64);
    if (bt_pocket) translate([W / 2, bc, pn_wall + bt_pad]) rotate(30) cylinder(d = bt_pk_af / cos(30), h = bt_pk_depth + 1, $fn = 6);   // nut pocket
    // engraved dimensions (so the test coupons don't get mixed up)
    translate([W / 2, pn_wall + 5, pn_wall - 0.4]) linear_extrude(1)
      text(str(rk_cut[0], " x ", rk_cut[1]), size = 3.2, font = pn_font, halign = "center", valign = "center");
    translate([W - 3.3, bc, pn_wall - 0.4]) rotate([0, 0, 90]) linear_extrude(1)
      text(str("M16 ", bt_hole), size = 3, font = pn_font, halign = "center", valign = "center");
  }
}
// bottom clip: flipped (top edge of the band on the bed, D2F cheek pointing up)
module print_clip_bottom() {
  translate([0, 0, tube_bot_z + clip_h]) rotate([180, 0, 0]) {
    clip_band_half(tube_bot_z, clip_h, -1, bot_clip_sx);
    bot_cheek();
    sr_back_body();
    translate([12, 0, 0]) clip_band_half(tube_bot_z, clip_h, 1, bot_clip_sx);
  }
}
// clamp with post: dwell face (clamp front) on the bed, clamp cross-section horizontal -> hooks without supports
module print_foot_post() { rotate([90, 0, 0]) translate([0, -y_dwell, 0]) foot_post_body(); }
// 2026-11-17: exploded view of the clamp (piece of the foot, upper part on top, bar below, screws and nuts) for the build guide
fp_view_e = 26;   // foot_post_view explode distance (0 = assembled)
module foot_post_view(e = fp_view_e) {
  color(C_FOOT) {
    translate([-foot_w / 2, y_dwell - 25, -foot_plate_t]) cube([foot_w, fp_l + 50, foot_plate_t]);
    translate([-(foot_w / 2 - foot_ovh), y_dwell - 25, -foot_tot_h]) cube([foot_w - 2 * foot_ovh, fp_l + 50, foot_tot_h - foot_plate_t]);
  }
  translate([0, 0, e]) color(C_CAM) foot_post_body();
  translate([0, 0, -e]) color([0.95, 0.62, 0.25]) foot_bar_body();
  for (s = [-1, 1]) {
    translate([s * fp_xs, fp_scr_y, fp_base_t + 2 * e]) color(C_HDR) {
      cylinder(d = 5.5, h = 3, $fn = 20);  translate([0, 0, -fp_scr_l]) cylinder(d = 3, h = fp_scr_l, $fn = 16);
    }
    translate([s * fp_xs, fp_scr_y, fp_bar_z - 2 * e]) color(C_NUT)
      rotate([0, 0, 30]) cylinder(d = m3_nut_af / cos(30), h = m3_nut_h, $fn = 6);
  }
}
module print_foot_bar() { translate([0, -(y_dwell + fp_l / 2), -fp_bar_z]) foot_bar_body(); }   // bar flat, nut pockets on the bed
// tube base collar: both halves on their side (outer face ±col_xo on the bed), right half next to the left one
col_pp = "both";   // PART tube_collar: "both" | "left" | "right" (each half is printed on its own)
module print_tube_collar() {
  if (col_pp != "right") translate([0, -(col_y0 + col_yb) / 2, col_xo]) rotate([0, -90, 0]) tube_collar_half(-1);   // z' = x + col_xo
  if (col_pp != "left")  translate([8, -(col_y0 + col_yb) / 2, col_xo]) rotate([0, 90, 0]) tube_collar_half(1);     // z' = col_xo − x
}
// 2026-11-28: exploded view of the collar for the build guide (piece of the foot and base of the narrower tube, halves apart, screws and nuts)
col_view_e = 16;
module tube_collar_view(e = col_view_e) {
  color(C_FOOT) {
    translate([-foot_w / 2, col_y0 - 30, -foot_plate_t]) cube([foot_w, col_yb - col_y0 + 50, foot_plate_t]);
    translate([-(foot_w / 2 - foot_ovh), col_y0 - 30, -foot_tot_h]) cube([foot_w - 2 * foot_ovh, col_yb - col_y0 + 50, foot_tot_h - foot_plate_t]);
  }
  color(C_FIXED) translate([0, leg_cy, 0]) linear_extrude(70) difference() {
    rrect_2d(in_w, in_d, tube_r);  rrect_2d(in_w - 2 * tube_t, in_d - 2 * tube_t, max(0.5, tube_r - tube_t));
  }
  color([0.55, 0.57, 0.6], 0.3) translate([0, leg_cy, col_h + 25]) linear_extrude(45) difference() {   // wide tube (transparent)
    rrect_2d(leg_w, leg_d, tube_r);  rrect_2d(leg_w - 2 * tube_t, leg_d - 2 * tube_t, max(0.5, tube_r - tube_t));
  }
  translate([-e, 0, 0]) color(C_CAM) tube_collar_half(-1);
  translate([e, 0, 0]) color([0.95, 0.62, 0.25]) tube_collar_half(1);
  for (y = col_scr_y) translate([0, y, col_scr_z]) {
    translate([3 * e, 0, 0]) color(C_HDR) {
      translate([col_seat_x, 0, 0]) rotate([0, 90, 0]) cylinder(d = 5.5, h = 3, $fn = 16);
      translate([col_tip_x, 0, 0]) rotate([0, 90, 0]) cylinder(d = 3, h = col_scr_l, $fn = 12);
    }
    translate([col_nut_x0 + 0.15 - e, 0, 2 * e]) color(C_NUT) rotate([0, 90, 0]) cylinder(d = m3_nut_af / cos(30), h = m3_nut_h, $fn = 6);
  }
}
// ============================================================ 3D WEB (2026-11-20)
// PART "web" + WEB = one part in desk coordinates (3MF export with colors), PART "web_data" = echo JSON (cable routes, positions).
// Full 120 cm desktop: the left leg mirrors the right one about the desktop center (PLACEHOLDER, left side not measured).
WEB        = "";
web_desk_w = 1200;                              // SKARSTA 120 × 70
web_x0     = desk_x1 - web_desk_w;              // left edge of the desktop
web_mid    = (web_x0 + desk_x1) / 2;
module web_mirror() { translate([2 * web_mid, 0, 0]) mirror([1, 0, 0]) children(); }
module web_part(w) {
  if (w == "leg_r")        ikea_leg(outer_l, rail_x0 = web_mid);
  else if (w == "leg_l")   web_mirror() ikea_leg(outer_l, rail_x0 = web_mid);
  else if (w == "lower_r") leg_lower();
  else if (w == "lower_l") web_mirror() leg_lower();
  else if (w == "drive")   { drive_unit(show_guard); motor_terminals(); }
  else if (w == "switch")  limit_bottom();
  else if (w == "post")    tube_collar();
  else if (w == "box")     place_box() enclosure(lid = true);
  else if (w == "power")   under_desk_power();
  else if (w == "panel")   pn_mounted();
  else if (w == "ties")    { ties_at(ties_link); ties_at(ties_drive); for (z = tube_tie_z) tube_tie(z); }
  else if (w == "plate_r") web_plates();
  else if (w == "plate_l") web_mirror() web_plates();
  // controller in parts, so the web viewer can open it up and show the inside
  else if (w == "panel_shell") translate([pn_x0, pn_y0, 0]) { color(C_PNL) pn_shell(emb = false); color(C_INLAY) pn_inlay_white(); }
  else if (w == "panel_lid")   translate([pn_x0, pn_y0, 0]) color(C_PNL) pn_lid();
  else if (w == "panel_inner") translate([pn_x0, pn_y0, 0]) { color([0.20, 0.45, 0.75]) oled_holder_face(); pn_hardware(); }
}
// ---- wires inside the controller (3D web only, approximate routes): local controller coords, converted to desk coords via pnl()
function pnl(p) = [pn_x0 + p[0], pn_y0 + p[1], p[2]];
function pnl_all(r) = [for (p = r) pnl(p)];
function face_pt(u, v, z) = let(a = 90 - pn_tilt) [u, -v * cos(a) - z * sin(a), -v * sin(a) + z * cos(a)];   // same as on_face()
function cp_plug(n) = let(c = [for (q = cp_conn) if (q[0] == n) q][0], b = cp_env_box(c)) [(b[0] + b[3]) / 2, b[1], (b[2] + b[5]) / 2];
web_bt_tail = bt_wall + bt_body + bt_tab;                 // faston ends behind the front face (wires are soldered here)
function bt_end(i) = face_pt(pn_btn_u[i], pn_v, -web_bt_tail);
web_in_y  = cp_plug("J5")[1] - 3;                         // channel in front of the mated housings on the connector board
web_oled  = face_pt(pn_oled_u, pn_v - oled_pcb / 2 + 2.5, -(oh_pcb_d + pcb_t + 3));   // OLED pins at the top (module pins up)
function to_btn(n, i) = let(a = cp_plug(n), b = bt_end(i))
  [a, [a[0], web_in_y - 4, a[2] - 2], [b[0], b[1] + 6, b[2] + 2], b];
web_in = [
  ["K2in", concat([[ln_pwr - pn_x0, pn_d + 2, z_run], [ln_pwr - pn_x0, cp_yi - 6, z_run], [ln_pwr - pn_x0 - 8, web_in_y - 4, -7]],
                  [[rk_body[2] + 8, web_in_y - 4, -7], [rk_body[2] + 3, rk_sy, rk_sz + 6], [rk_body[2], rk_sy, rk_sz]])],
  ["K3Ain", [[ln_sig - pn_x0 + 2, pn_d + 2, z_run], [ln_sig - pn_x0 + 2, cp_yi - 6, z_run], [cp_plug("J8A")[0] + 10, web_in_y - 4, -8], cp_plug("J8A")]],
  ["K3Bin", [[ln_sig - pn_x0 - 2, pn_d + 2, z_run], [ln_sig - pn_x0 - 2, cp_yi - 6, z_run], [cp_plug("J8B")[0] + 10, web_in_y - 6, -8], cp_plug("J8B")]],
  ["P1", [cp_plug("J5"), [cp_plug("J5")[0], web_in_y - 6, cp_plug("J5")[2]], [web_oled[0] + 6, web_oled[1] + 8, web_oled[2] - 2], web_oled]],
  ["P2", to_btn("J6a", 0)], ["P3", to_btn("J6b", 1)], ["P4", to_btn("J6c", 2)], ["P5", to_btn("J6d", 3)], ["P6", to_btn("J6e", 4)],
  ["P7", let(a = cp_plug("J10"), b = bt_end(4) + [3, 0, 3]) [a, [a[0], web_in_y - 4, a[2] + 2], [b[0], b[1] + 6, b[2] + 4], b]],
  ["P8", [for (i = [0 : 4]) bt_end(i) + [0, 0, 5]]]];
// leg head side plate along the full desktop depth (leg_plates only draws a 300 mm section) + plate above the rear screws
module web_plates() {
  color(C_STEEL) {
    side_plate();
    translate([-175, rail_ry, -top_pl_t]) cube([top_pl_x1 + 175, top_pl_l, top_pl_t]);
  }
}
// JSON from OpenSCAD values: [["key", value], ...] -> object, lists -> arrays, strings in quotes
function wj(v) = is_undef(v) ? "null" : is_string(v) ? str("\"", v, "\"") : is_list(v) ? str("[", wjl(v, 0), "]") : str(v);
function wjl(v, i) = i >= len(v) ? "" : str(wj(v[i]), i < len(v) - 1 ? "," : "", wjl(v, i + 1));
function wjo(kv, i = 0) = i >= len(kv) ? "" : str(i == 0 ? "{" : "", wj(kv[i][0]), ":", is_list(kv[i][1]) && len(kv[i][1]) > 0 && is_list(kv[i][1][0]) && is_string(kv[i][1][0][0]) ? wjo(kv[i][1]) : wj(kv[i][1]),
                                                    i < len(kv) - 1 ? "," : "}", wjo(kv, i + 1));
function wr(p, n = 1) = [for (q = p) [for (c = q) round(c * 10 * n) / (10 * n)]];
function web_cable(id, r, d, sm) = let(s = smooth(r, sm))
  [["id", id], ["d", d], ["raw", wr(r)], ["path", wr(s)], ["len_raw", round(cum_len(r)[len(r) - 1])], ["len", round(cum_len(s)[len(s) - 1])]];
module web_data() {
  echo(str("WEBJSON:", wjo([
    ["desk", [["x0", web_x0], ["x1", desk_x1], ["y0", desk_front_y], ["y1", desk_back_y], ["t", top_t], ["mid", web_mid]]],
    ["height", [["h_min", h_min], ["h_max", h_max], ["ikea_top", 1165], ["export_h", desk_h]]],
    ["leg", [["w", leg_w], ["d", leg_d], ["cy", leg_cy], ["gb_w", gb_w], ["gb_d", gb_d], ["gb_h", gb_h], ["tube_bot_z", tube_bot_z],
             ["floor_z", floor_z], ["foot_h", foot_h], ["in_w", in_w], ["in_d", in_d], ["foot_w", foot_w]]],
    ["rail", [["front_y", rail_in], ["rear_y", rail_ry], ["h", rail_h], ["dip_z", rail_dip_z]]],
    ["plate", [["x", side_pl_x], ["t", 3], ["h", side_pl_h], ["h_end", side_pl_h_end], ["full", side_pl_full]]],
    ["box", [["x0", box_x0], ["y0", box_y0], ["w", box_w], ["d", box_d], ["h", box_h]]],
    ["panel", [["x0", pn_x0], ["y0", pn_y0], ["w", pn_w], ["d", pn_d], ["h", pn_h], ["ent_x", [ln_sig, ln_pwr]]]],
    ["strip", [["x0", ps_x0], ["y0", ps_y0], ["l", ps_l], ["w", ps_w], ["h", ps_h]]],
    ["psu", [["x1", psu_xe], ["l", psu_l], ["w", psu_w], ["h", psu_h]]],
    ["glands", [["G2", box_pt([box_w, gl_y[0], gl_zl])], ["G3", box_pt([box_w, gl_y[1], gl_zl])], ["G4", box_pt([box_w, gl_y[2], gl_zl])],
                ["G1B", box_pt([g8_x[0], 0, g8_z])], ["G1A", box_pt([g8_x[1], 0, g8_z])],
                ["G6", box_pt([0, jack_y, jack_z])], ["G7", box_pt([0, gl9_y, gl9_z])]]],
    ["conn", [for (c = mp_conn) if (c[4] == "xh") let(b = mp_fp(c)) [c[0], box_pt([(b[0] + b[3]) / 2, (b[1] + b[4]) / 2, b[5]])]]],
    ["lanes", [["z_run", z_run], ["sig", ln_sig], ["pwr", ln_pwr], ["swb", ln_swb]]],
    ["ties", [for (t = concat(ties_link, ties_drive)) [t[0], t[1], t[2], t[5]]]],
    ["tube_ties", [for (z = tube_tie_z) [sr_x, sr_yt, z]]],
    ["switch", [["x", sw_bot_x], ["z_roll", z_rb], ["clip_z0", tube_bot_z], ["clip_h", clip_h]]],
    ["cables", [["K1", web_cable("K1", r_dc, d_dc, 2)], ["K2", web_cable("K2", r_lpwr, d_pwr, 2)],
                ["K3A", web_cable("K3A", r_link_a, 4.0, 2)], ["K3B", web_cable("K3B", r_link, 4.8, 2)],   // K3A Ø 4, K3B Ø 4.8
                ["K4", web_cable("K4", r_motor, d_mot * 2, 3)], ["K5", web_cable("K5", r_enc, d_enc, 3)],
                ["K7", web_cable("K7", r_sw_bot, d_sw, 2)], ["AC", web_cable("AC", r_mains, 6, 2)]]],
    ["inner", [for (w = web_in) [w[0], web_cable(w[0], pnl_all(w[1]), w[0] == "K2in" ? d_pwr : w[0] == "K3Ain" ? 4.0 : w[0] == "K3Bin" ? 4.8 : w[0] == "P8" ? 1.4 : 2.6, 2)]]],
    ["panel_lbl", [["bt", [for (i = [0 : 4]) pnl(bt_end(i))]], ["oled", pnl(web_oled)], ["board", pnl([cp_u0 + cp_w / 2, cp_yf - 2, cp_zt - cp_h / 2])],
                   ["switch", pnl([rk_body[2] / 2 + 2, rk_sy, rk_sz])], ["conn", [for (c = cp_conn) [c[0], pnl(cp_plug(c[0]))]]]]]
  ])));
}
// ============================================================ PART SELECTION
if (PART == "print") {
  // OBSOLETE (Rev I): frozen old adapter (archived as skarsta_mount.stl), do not print
  echo("OBSOLETE: PART \"print\" = old 36GP adapter, DO NOT PRINT (Rev I: motor_bracket)");
  translate([0, 0, 0]) rotate([180, 0, 0]) mount_base();
} else if (PART == "base") {
  echo("OBSOLETE: PART \"base\" = old 36GP adapter (Rev I: motor_bracket)");
  color(C_PRINT) mount_base();
} else if (PART == "exploded") {
  exploded();
} else if (PART == "drive_side") {
  drive_side();
} else if (PART == "motor_bracket") {
  rotate([0, 0, brk_rot]) print_motor_bracket();
} else if (PART == "motor_bracket_layers") {
  // test print: only the first layers of the bracket (motor face on the bed), to check the first layer, Live Z and hole diameters Ø5 / Ø15 / Ø25
  rotate([0, 0, test_rot]) intersection() { print_motor_bracket(); translate([-200, -200, -1]) cube([400, 400, 1 + test_layers_h]); }
} else if (PART == "motor_bracket_contact") {
  // test print: only the last 2 layers of the bracket = the face that rests against the rear rail (place it with its top side against the rail)
  translate([0, 0, -(mface_y - rail_ry - test_layers_h)])
    intersection() { print_motor_bracket(); translate([-200, -200, mface_y - rail_ry - test_layers_h]) cube([400, 400, test_layers_h + 1]); }
} else if (PART == "test_strips") {
  // both test strips in one print: first layers (3a) in front, contact face (3b) behind it with an 8 mm gap, 3b centered in X
  intersection() { print_motor_bracket(); translate([-200, -200, -1]) cube([400, 400, 1 + test_layers_h]); }
  translate([(brk_x_out + brk_rec_x) / -2 + (brk_x_out + brk_x_r) / 2, (brk_top - brk_zb) + 8, -(mface_y - rail_ry - test_layers_h)])
    intersection() { print_motor_bracket(); translate([-200, -200, mface_y - rail_ry - test_layers_h]) cube([400, 400, test_layers_h + 1]); }
} else if (PART == "bracket_template") {
  print_bracket_template();
} else if (PART == "template_view") {
  template_view();
} else if (PART == "full") {
  full_build();
} else if (PART == "box") {
  enclosure(lid = false, hangers = false);
} else if (PART == "leg") {
  leg_build();
} else if (PART == "leg_explain") {
  leg_explain();
} else if (PART == "panel_print") {
  // 2026-11-17: pp_rot = 45 turns the part diagonally on the MINI bed (the 211 mm case then fits as 175.2 × 175.2)
  // 2026-11-18: Rev K case with pp_rot = 135: the profile uses seam position "rear" (rearmost point on the bed), at 45 that was the front
  //   right corner (seam on the front face), at 135 it is the rear right corner
  if (pp_part == "front") rotate([0, 0, pp_rot]) pn_print_front();
  else if (pp_part == "back") rotate([0, 0, pp_rot]) pn_print_back();
  else if (pp_part == "inlay") rotate([0, 0, pp_rot]) pn_print_inlay();
  else if (pp_part == "holder") rotate([0, 0, pp_rot]) pn_print_holder();
  // 2026-11-18: regions for painted supports (only the ceilings of the OLED window and the switch cutout), in the same orientation as "front"
  else if (pp_part == "enf_oled") rotate([0, 0, pp_rot]) pn_print_place() pn_enf_oled();
  else if (pp_part == "enf_switch") rotate([0, 0, pp_rot]) pn_print_place() pn_enf_switch();
  // 2026-11-18: test coupon = front left corner of the case (window, holder slots, ▲ hole, post with insert)
  // in the same orientation as the case + the same section of the lid next to it, "test_enf" = support region under the window for that coupon
  // 2026-11-18: the display holder itself on the same bed too (one object, because of the painted supports)
  else if (pp_part == "test") {
    translate([pn_test_dx + pn_test_sh, 0, 0]) {
      pn_print_place() intersection() { pn_shell(); pn_test_region(); }
      translate([-pn_w / 2, -(pn_d - pn_h * tan(pn_tilt)) / 2, pn_h]) intersection() { pn_lid(); pn_test_region(); }
    }
    translate([pn_test_x1 / 2 + 6 + oh_w / 2 + pn_test_sh, -(oh_v0 + oh_vb) / 2, 0]) pn_print_holder();
  }
  else if (pp_part == "test_enf") translate([pn_test_dx + pn_test_sh, 0, 0]) pn_print_place() pn_enf_oled();
  else if (pp_part == "test_rk") pn_test_rk_place() intersection() { pn_shell(); pn_test_rk_region(); }
  else if (pp_part == "test_rk_enf") pn_test_rk_place() pn_enf_switch();
  else {                                  // "all": both parts side by side + inlay in color
    color(C_PNL) pn_print_front();
    color(C_INLAY) pn_print_inlay();
    color(C_PNL) translate([0, -80, 0]) pn_print_back();
  }
} else if (PART == "panel_view") {
  panel_view();
} else if (PART == "panel_inside") {
  panel_inside();
} else if (PART == "under_layout") {
  under_layout();
} else if (PART == "oled_coupon") {
  print_oled_coupon();
} else if (PART == "rocker_coupon") {
  rocker_coupon();
} else if (PART == "clip_bottom") {
  print_clip_bottom();
} else if (PART == "foot_post") {
  print_foot_post();
} else if (PART == "foot_bar") {
  print_foot_bar();
} else if (PART == "sw_mount_view") {
  sw_mount_view();
} else if (PART == "foot_post_view") {
  foot_post_view();
} else if (PART == "tube_collar") {
  print_tube_collar();
} else if (PART == "tube_collar_view") {
  tube_collar_view();
} else if (PART == "box_plate") {
  print_box_plate();
} else if (PART == "box_plate_a") {
  print_box_plate("A");
} else if (PART == "box_plate_b") {
  print_box_plate("B");
} else if (PART == "box_plate_test_a") {
  print_box_plate_test("A");
} else if (PART == "box_plate_test_b") {
  print_box_plate_test("B");
} else if (PART == "box_md_test") {
  box_md_test();
} else if (PART == "box_template") {
  box_template();
} else if (PART == "box_hanger") {
  echo("box_hanger was dropped on 2026-11-13: the box has no ears, it screws to the desk by its bottom, lid facing down");
} else if (PART == "coupling_guard") {
  print_coupling_guard();
} else if (PART == "front_cap") {
  print_front_cap();
} else if (PART == "gland_cap") {
  print_gland_cap();
} else if (PART == "gland_cap_test") {
  gland_cap_test();
} else if (PART == "guard_view") {
  guard_view();
} else if (PART == "box_hung") {
  box_hung();
} else if (PART == "bracket_view") {
  bracket_view();
} else if (PART == "web") {
  web_part(WEB);
} else if (PART == "web_data") {
  web_data();
} else {
  assembly();
}
