// Enclosure for the gate opener: NodeMCU v3 LoLin ("new NodeMCU V3", CH340G) +
// Ebyte E07-M1101D-SMA v2.0 (CC1101) + 0.96" 128x64 I2C OLED (SSD1306, GM009605)
// in the lid + 12x12 mm tactile switch with a round cap, wired with female dupont
// jumpers. It stands on a shelf or table with the button and the straight antenna
// on top.
// Part of github.com/nicorini/esp8266-gate-opener. All dimensions in mm.
//
// Print: FDM recommended (PETG or ASA, 0.2 mm layers, 3 perimeters, 20-30 %
// infill, no supports): every overhang is 45 degrees or less, except the bridge
// over the micro-USB and the small M2 holes. The edges on the bed are chamfered,
// the inner corners rounded, against warping. Resin also works (JLC3DP 9600 white,
// no finish; set btn_pillar_hollow = true, ask for supports on the inside faces
// only), but costs more. Nothing in the closure flexes, so both processes behave
// the same. The box prints open side up; part = "lid" is already flipped for
// printing.
// STL files and the README images: sh hardware/render.sh. It also exports a lid
// sweep (lid_tol_0.15/0.20/0.25.stl) for the one box: order the three lids with
// the box and keep the one that drops in with the least play.
//
// Before printing
//   1. Measure your parts with a caliper and fix every value marked MEASURE.
//      The values are caliper and photo measurements of the author's parts;
//      NodeMCU clones vary by up to 1 mm, CC1101 and OLED boards by up to 2.
//   2. Power the bare electronics where the box will sit, antenna vertical, and
//      check that the gate opens from there. Keep it 10-20 cm from metal
//      (fridge, radiator, metal frames).
//   3. Optional: print part = "test" (a 10 mm ring with the screw hole, plus the
//      lid) to check the lid fit, the nut slot and the screw before the box.
//      lid_tol only changes the lid lip; the box never changes with it.
//
// Hardware
//   - 1 x M2 x 8 pan-head machine screw (ISO 7045 or DIN 7985), nylon (PA66).
//   - 1 x M2 hex nut (ISO 4032: 4.0 across flats, 1.6 thick), nylon, a drop of
//     CA glue. Nylon, not steel: the tab sits 2-4 mm above the ESP-12's PCB
//     antenna, and metal there detunes the WiFi. Hand-tight nylon is plenty for a
//     lid that the lip already locates.
//   - No SMA panel nut: the antenna's coupling nut clamps the lid on a pad over the
//     SMA flange (sma_gap, measured). Set sma_panel_nut = true only for an antenna
//     that leaves room for a 1/4"-36 panel nut + washer.
//
// Assembly
//   - NodeMCU: plug the jumpers first, then press the board onto the floor pegs,
//     USB towards the right wall, so the D1-D8 row faces the CC1101. Two fingers
//     under the lid keep it there.
//   - CC1101: plug its jumpers, lower it SMA up next to the right wall, push it
//     onto the two wall pegs, components facing the wall. The pegs only locate it:
//     don't force a resin peg sideways.
//   - Button: the tactile switch sits on the pillar in the back left corner, legs
//     hanging down on its left and right, a drop of hot glue under the body. The
//     pillar takes the press, the lid only guides the cap.
//   - OLED: glass towards the lid window, header towards the back wall, pressed
//     into the frame under the lid, a drop of hot glue on the PCB corners. The
//     flex cable folds round the front edge, where the frame leaves room. Wire
//     GND to G, VDD to 3V, SCK to D4, SDA to D3 (D1 and D2, the default I2C
//     pins, are taken by the CC1101 and the button).
//   - Nut: push the M2 nut into the slot in the tab under the lid's front-left
//     edge (it enters from the tab's bottom face, flats vertical). Thread the
//     screw through the tab into the nut, so the screw centres it, then put a drop
//     of CA glue on the nut faces at the open slot bottom, away from the thread.
//     Back the screw out once the glue has set.
//   - Lid: cap and SMA through their holes. The lip only locates the lid, it does
//     not hold it. First drive the M2 screw through the left wall into the nut,
//     by hand, and stop when the head touches: it pulls the tab against the wall,
//     and the plastic carries no thread, so it needs no force. Only then put the
//     screw the antenna on, by hand until it stops: its coupling nut presses the
//     lid onto the SMA flange through the pad round the hole. No spanner: the lid
//     is brittle round the hole.
//     To open: antenna, screw, then lift the lid at the pry slot.
//   - Wiring: see README.md. 10 cm jumpers fit best; bundle longer ones.
//   - Optional: stick-on rubber feet under the box. With btn_pillar_hollow (resin)
//     the button pillar is open underneath: that hole is meant to be there.

// Open Window > Customizer in OpenSCAD to change these with menus, boxes and sliders.
/* [View] */
part = "both";        // [both:Preview, box:Box (export), lid:Lid (export), test:Fit test (export)]
// Preview only: how far the lid floats above the box (0 = closed)
lid_lift = 12;        // [0:1:80]
// Preview only: cut away everything in front of this depth to look inside (0 = off)
cut_y = 0;            // [0:1:60]
// Preview only: lid opacity (1 = solid)
lid_opacity = 0.6;    // [0.1:0.1:1]
show_box = true;
show_lid = true;
// Simplified electronics, preview only, never exported
show_nodemcu = true;
show_cc1101 = true;
show_oled = true;
show_button = true;
show_antenna = true;
show_hardware = true;  // M2 screw and nut, SMA washer and panel nut (with the lid)

/* [Shell] */
wall = 2.0;           // 4 lines with a 0.4 mm nozzle; floor too
r_out = 3;            // outer corner radius
r_in = r_out - wall;  // inner corner radius: even wall at the corners
bed_ch = 0.8;         // 45-degree chamfer on the edges that print on the bed
lid_t = 2.0;          // lid plate
lip_h = 3;            // lid lip that goes into the box
lip_t = 1.6;
test_h = 10;          // part = "test": ring height (JLC3DP minimum: 5 resin, 10 FDM)
// Resin only: hollow button pillar, open underneath, so resin drains. FDM: leave it
// off, the slicer's infill keeps the solid pillar light and the floor stays closed.
btn_pillar_hollow = false;
// Lid lip to wall gap per side. Only the lid lip follows it: the box is laid out
// for lay_tol, the largest value of the sweep, so lids at 0.15/0.20/0.25 fit the
// same box. 0.20 is JLC3DP's minimum clearance for assembled resin parts.
lid_tol = 0.20;       // [0.1:0.05:0.25]
lay_tol = 0.25;       // layout clearance: fixed, never tied to lid_tol
lip_chamfer = 0.4;    // lead-in on the lip's outer bottom edge
$fn = 48;

/* [NodeMCU v3 LoLin] */
mcu_l = 58.05;        // MEASURE: 57.8-59 depending on the clone
mcu_w = 31.35;        // MEASURE: 31-32
pcb_t = 1.6;          // MEASURE
pcb_tol = 0.3;        // gap around the PCB in the corner pockets
hole_dx = 52.5;       // MEASURE: mounting holes, centre to centre (from a photo)
hole_dy = 25.35;      // MEASURE
mcu_peg_d = 2.6;      // MEASURE the holes: ~3.3 on this board, peg 0.7 smaller
peg_h = 2.5;
usb_over = 0.55;      // MEASURE: micro-USB overhang past the PCB edge
usb_w = 12.5;         // cutout for the micro-USB plug's overmould
usb_h = 9;            // 9, not 8: the bridge above it sags a little
usb_dz = 1.5;         // connector centre above the PCB top

/* [CC1101 E07-M1101D-SMA] */
cc_l = 28;  cc_w = 15.15;  cc_pcb_t = 1.0;   // MEASURE: datasheet v1.20 says 30 x 15 x 1.2
cc_hole_x = 7.8;      // MEASURE: mounting holes (dia 3.2) from the SMA edge; the
                      //   datasheet says 10
cc_hole_y = 2.75;     //   and from each long edge
sma_l = 10;           // MEASURE: SMA length past the PCB edge
sma_body_l = 1.55;    // MEASURE: thickness of the flat SMA flange at the PCB edge
sma_body_w = 6.55;    // MEASURE: width of that flange (square, axis at its centre)
sma_thread_d = 6.35;  // 1/4"-36
sma_d = 6.7;          // lid hole: 0.35 over the thread, so the square flange bears on a ring
cc_sma_dz = 1.33;     // MEASURE: SMA axis from the PCB face with the header pins
                      //   (the centre pin is soldered on the component face)
cc_peg_d = 2.4;       // for 3 mm holes
cc_peg_cut = 1.3;     // peg underside below its axis: 0.3 inside the 3.2 hole

/* [Button: 12x12 tactile switch + round cap] */
btn_w = 12;           // MEASURE: switch body, square
btn_body_h = 3.85;    // MEASURE: switch body height, stem excluded
btn_top = 12.1;       // MEASURE: body underside (legs excluded) to the cap top, not pressed
btn_cap_d = 12.9;     // MEASURE: widest cap diameter (the ring at its base)
btn_proud = 2.5;      // cap above the lid
btn_post = 9;         // pillar top: the legs, 12.5 apart, hang outside it

/* [OLED 0.96" 128x64 I2C, GM009605] */
oled_pcb_w = 24.9;    // MEASURE: PCB along the header edge (the glass is as wide)
oled_pcb_h = 26;      // MEASURE: PCB across it, to the tips of the corner tabs
oled_t = 3.0;         // MEASURE: glass face to PCB back, header spacer excluded
oled_fpc = 0;         // MEASURE: flex cable loop past the PCB edge opposite the header
                      //   (0: it stays in the notch between the corner tabs)
oled_hdr_dy = 1.85;   // MEASURE: header pin row from the PCB edge
oled_view_w = 21.74;  // active area (SSD1306 0.96" panels: 21.74 x 10.86)
oled_view_h = 10.86;
oled_view_dy = 1.6;   // MEASURE: active area centre from the PCB centre, towards the header
mcu_top_h = 3.0;      // MEASURE: tallest part on the NodeMCU (ESP-12 module)

/* [Closure: M2 screw + antenna clamp] */
// One M2 x 8 pan-head screw, horizontal through the left wall near the front,
// into a captive M2 nut glued in a tab that thickens the lid lip.
m2_y = 12;            // screw axis from the inner front wall (fixed, not tied to lid_tol)
m2_rim = 3.0;         // screw axis below the box rim / lid underside
// Wall hole: 2.6 round, not a 2.4 x 3.2 vertical slot. The misalignment it must
// absorb is mostly in y (lip play, up to lid_tol) plus +-0.2-0.3 of print error in
// every direction; a vertical slot only helps in z, where the lid sits on the rim,
// and it would cut 0.3 mm more out of the ligament above the hole. The pan head
// (3.5-4 mm) still covers 2.6.
m2_hole = 2.6;
m2_tab_hole = 2.8;    // through the tab: the nut holds the screw, not the plastic;
                      //   0.4 per side for the glued nut's position error
m2_screw_l = 8;       // under the head
nut_af = 4.0;         // ISO 4032 M2: across flats
nut_t = 1.6;
nut_slot_w = 4.5;     // nut slot across the flats (0.5 over: printed holes come out
nut_slot_t = 2.0;     //   +-0.3, the nut is glued, never pressed into brittle resin)
nut_slot_x = 2.0;     // tab material between the tab's outer face and the nut slot
tab_w = 8;            // tab along the wall
tab_d = 6.2;          // tab inwards from the wall
tab_gap = 0.1;        // tab to wall: the screw barely pulls the wall in
esp_clear = 1.0;      // tab bottom above the ESP-12 can
sma_gap = 3.1;        // MEASURE: SMA flange top to the antenna's coupling nut, antenna
                      //   screwed fully on, no lid
sma_fit = 0.05;       // lid stack at the SMA this much under sma_gap: the antenna
                      //   still mates fully, and the lid lifts 0.05 at most
sma_panel_nut = false; // true: panel nut + washer clamp the lid (antenna with a longer
                      //   free thread); false: the antenna clamps it on a pad
// Assumptions, not measured: a common SMA panel nut is 1/4"-36 hex, 8 mm
// (5/16") across flats, 2 mm thick; its washer 0.5 mm. An SMA plug's coupling nut
// needs about 3.5 mm of the jack's thread to mate fully; check by hand with the
// real antenna before ordering.
sma_nut_t = 2.0;
sma_nut_af = 8;
sma_washer_t = 0.5;
sma_washer_d = 9;
sma_mate_min = 3.5;

// ---------- derived ----------
// Boards sit high enough for straight female dupont jumpers on the header pins.
hdr_spacer = 2.5;     // plastic spacer of the male headers
dupont_l = 14;        // female dupont housing
wire_bend = 8;        // room for the wire to turn past the housing
lift = hdr_spacer + dupont_l + wire_bend;

// NodeMCU: ESP-12 end at x = mcu_x0, USB end towards the right wall.
mcu_x0 = 1.5;
mcu_y0 = 1.5;
mcu_x1 = mcu_x0 + mcu_l;
cc_gap = 6.5;         // between the NodeMCU and the CC1101
cc_edge = lay_tol + lip_t + 0.3;  // CC1101 to back wall: its top corner clears the lid lip
in_x = mcu_x1 + usb_over + 0.7;
in_y = mcu_y0 + mcu_w + cc_gap + cc_w + cc_edge;
floor_t = wall;
// Pad under the lid round the SMA hole: lid plate + pad = sma_gap - sma_fit, so the
// antenna's coupling nut clamps the lid on the flange. The CC1101 sits that much lower.
sma_pad = sma_panel_nut ? 0 : sma_gap - sma_fit - lid_t;
in_h = max(lift + pcb_t + usb_dz + usb_h/2 + lip_h + 0.5,
           cc_l + sma_body_l + sma_pad + 1);
ox = in_x + 2*wall;  oy = in_y + 2*wall;  oz = floor_t + in_h;

// CC1101 stands vertical: PCB in a y-z plane, SMA body against the lid underside,
// header pins pointing -x. Inside coordinates.
// Wall standoff so the SMA flange clears the lid lip.
cc_standoff = cc_sma_dz - cc_pcb_t + sma_body_w/2 + 0.3 + lip_t + lay_tol;
cc_px = in_x - cc_standoff - cc_pcb_t;    // PCB face with the header pins
cc_y0 = in_y - cc_edge - cc_w;
cc_cy = cc_y0 + cc_w/2;
cc_z1 = in_h - sma_pad - sma_body_l;      // PCB top edge (SMA side)
cc_z0 = cc_z1 - cc_l;                     // PCB bottom edge (header side)
cc_hz = cc_z1 - cc_hole_x;                // mounting holes
sma_x = cc_px + cc_sma_dz;                // SMA axis
sma_out = sma_l - sma_body_l - sma_pad - lid_t;  // thread above the lid
sma_left = sma_out - (sma_panel_nut ? sma_washer_t + sma_nut_t : 0);  // for the antenna

// Button in the free strip behind the NodeMCU, as far left as the lid lip allows.
lip_in = lay_tol + lip_t;                 // inner face of the lid lip, from the wall (worst case)
btn_hole = btn_cap_d + 1.0;               // 0.5 per side: the cap moves
btn_x = lip_in + 1 + btn_hole/2;
btn_y = (mcu_y0 + mcu_w + in_y)/2;
btn_seat = in_h + lid_t + btn_proud - btn_top;   // switch underside = pillar top
// OLED next to the button, header row over the free strip so its jumpers clear the
// NodeMCU; the rest of the module overhangs the NodeMCU, which sits low enough.
oled_frame = 1.5;
oled_x = btn_x + btn_hole/2 + 1.5 + oled_frame + 0.3 + oled_pcb_w/2;
oled_y = in_y - lip_in - oled_frame - 0.3 - oled_pcb_h/2;   // frame against the lip
oled_hdr_y = oled_y + oled_pcb_h/2 - oled_hdr_dy;
hx0 = mcu_x0 + (mcu_l - hole_dx)/2;
hy0 = mcu_y0 + (mcu_w - hole_dy)/2;
// ESP-12 can as drawn in parts(): 24 x 16 from 0.8 past the ESP-12 end
esp_y0 = mcu_y0 + (mcu_w - 16)/2;  esp_y1 = esp_y0 + 16;
esp_top = lift + pcb_t + mcu_top_h;
pin_x0 = 11.4;                            // first header pin from the ESP-12 end
// M2 screw and lid tab, inside coordinates, all fixed (none follows lid_tol)
m2_z = in_h - m2_rim;                     // screw axis
tab_z0 = esp_top + esp_clear;             // tab bottom
tab_y0 = m2_y - tab_w/2;
nut_ac = nut_af/cos(30);                  // across corners, vertical in the slot
nut_slot_x0 = tab_gap + nut_slot_x;
nut_slot_top = m2_z + nut_ac/2;           // nut resting on it (lid upside down) is on the axis
m2_tip = m2_screw_l - wall;               // screw tip, from the inner wall face
m2_ligament = in_h - (m2_z + m2_hole/2);  // wall left above the hole
finger_s = 3;                             // lid fingers on the NodeMCU, square
finger_gap = 0.3;                         // fingers above the PCB: the board can rise this much
finger_x = mcu_x0 + 6.5;                  // 6.5 mm from the ESP-12 end
finger_y = [mcu_y0 + 1.6, mcu_y0 + mcu_w - 1.6];  // 1.6 from the long edges

echo(str("Outside: ", ox, " x ", oy, " x ", oz + lid_t, " mm"));
echo(str("SMA thread above the lid: ", sma_out, " mm; left for the antenna",
         sma_panel_nut ? " over washer + panel nut: " : ": ", sma_left,
         " mm (want >= ", sma_mate_min, ")"));
echo(str("Button pillar: ", btn_seat, " mm"));
echo(str("M2 screw: axis ", m2_rim, " mm below the rim, ", m2_ligament,
         " mm of wall above the hole; tab ", tab_z0 - esp_top, " mm over the ESP-12, ",
         m2_tip - (nut_slot_x0 + nut_t), " mm of screw past the nut"));
assert(sma_panel_nut || (sma_pad >= 0 && sma_pad + lid_t <= sma_gap),
       "Lid stack at the SMA thicker than sma_gap: the antenna would not mate");
echo(str("SMA: lid stack ", sma_pad + lid_t, " mm under a ", sma_gap,
         " mm gap (pad ", sma_pad, " mm)"));
assert(!sma_panel_nut || sma_left >= sma_mate_min, "SMA thread too short for the antenna: check sma_l, sma_body_l and the panel nut");
assert(lid_tol <= lay_tol, "lid_tol above lay_tol: the lip would hit the CC1101, button and OLED frame");
assert(r_in - lay_tol - lip_chamfer > 0, "Lid lip corner radius not positive: raise r_out or lower wall");
assert(bed_ch < lid_t && bed_ch < r_out, "bed_ch too large for the lid plate or the corner radius");
assert(tab_gap > 0 && tab_gap <= lid_tol, "tab_gap must be positive and no larger than lid_tol");
// screw and tab
assert(m2_ligament >= 1.5, "Too little wall above the M2 hole: raise m2_rim");
assert(m2_z - nut_ac/2 >= tab_z0, "M2 nut pokes out of the tab bottom: raise m2_rim or lower the tab");
assert(nut_slot_top <= in_h - 0.3, "M2 nut slot breaks into the lid plate");
assert(m2_z - m2_tab_hole/2 - tab_z0 >= 1, "Too little tab below the M2 hole");
assert(tab_z0 <= in_h - lip_h, "Tab shorter than the lip");
assert(m2_tip >= nut_slot_x0 + nut_t + 0.8, "M2 screw does not pass through the nut: longer screw");
assert(m2_tip <= tab_gap + tab_d, "M2 screw tip pokes out of the tab: shorter screw or deeper tab");
assert(nut_slot_x0 + nut_slot_t <= tab_d + tab_gap - 1, "Nut slot too close to the tab's inner face");
assert(tab_w - nut_slot_w >= 2.5, "Tab side walls around the nut slot too thin");
assert(tab_z0 >= lift + 3 || tab_y0 >= mcu_y0 + post_s + 0.5, "Tab hits the front-left corner post");
assert(tab_y0 + tab_w <= btn_y - (btn_post + 6)/2 - 1, "Tab hits the button pillar");
assert(tab_z0 >= esp_top + finger_gap + 0.5 || tab_y0 >= esp_y1 || tab_y0 + tab_w <= esp_y0,
       "Tab hits the ESP-12: check mcu_top_h");
assert(tab_gap + tab_d <= mcu_x0 + pin_x0 - 1.27 - 1, "Tab over the NodeMCU header pins and jumpers");
assert(tab_gap + tab_d <= finger_x - finger_s/2 - 1 ||
       tab_y0 >= finger_y[0] + finger_s/2 + 1, "Tab hits a lid finger");
assert(tab_y0 >= -1 && tab_y0 + tab_w <= in_y - lip_in, "Tab outside the left wall");
assert(oled_x - oled_pcb_w/2 - 0.3 - oled_frame >= tab_gap + tab_d + 1 ||
       oled_y - oled_pcb_h/2 - 0.3 - oled_frame >= tab_y0 + tab_w + 1, "Tab hits the OLED frame");
assert(cc_z0 >= 0.5, "CC1101 hits the floor: raise in_h");
assert(in_h - oled_t >= lift + pcb_t + mcu_top_h + 0.5, "OLED touches the NodeMCU");
assert(oled_hdr_y - 1.27 >= mcu_y0 + mcu_w + 0.5, "OLED jumpers hit the NodeMCU");
assert(oled_x + oled_pcb_w/2 + 0.3 + oled_frame <= sma_x - sma_body_w/2 - 0.5,
       "OLED frame hits the SMA flange");
assert(oled_frame >= 1.5, "OLED frame thinner than 1.5 mm (JLC3DP: locating features)");
assert(oled_x - oled_pcb_w/2 - 0.3 - oled_frame >= btn_x + btn_hole/2 + 1.5,
       "OLED frame too close to the button hole");
assert(btn_seat + btn_body_h <= in_h - 1, "Button body hits the lid: check btn_top");

// ---------- helpers ----------
module rbox(x, y, z, r) {
  hull() for (i = [r, x-r], j = [r, y-r]) translate([i, j, 0]) cylinder(r = r, h = z);
}
// Rounded box whose bottom edge has a 45-degree chamfer c (the bed edge): a
// chamfer, not a fillet, which would hang almost flat over the bed.
module rbox_ch(x, y, z, r, c) hull() {
  translate([c, c, 0]) rbox(x - 2*c, y - 2*c, 0.01, r - c);
  translate([0, 0, c]) rbox(x, y, z - c, r);
}
module inside(){ translate([wall, wall, floor_t]) children(); }

module rrect_x(w, h, len, r = 1.5) {
  hull() for (j = [-w/2+r, w/2-r], k = [-h/2+r, h/2-r])
    translate([0, j, k]) rotate([0, 90, 0]) cylinder(r = r, h = len);
}

module peg(d) cylinder(d1 = d, d2 = d - 0.5, h = peg_h);

// Teardrop, point along -x, cut flat `cut` below the centre.
module tear2d(r, cut) hull() {
  circle(r = r);
  w = r*sqrt(2) - cut;
  translate([-cut, -w]) square([0.01, 2*w]);
}
// Horizontal CC1101 peg, pointing -x from the boss face: teardrop sides and an
// underside that rises 45 degrees away from the face, so no layer hangs in air.
// The top keeps the round, tapered profile the hanging module rests on.
module cc_peg() intersection() {
  hull() {
    rotate([0, -90, 0]) linear_extrude(0.01) tear2d(cc_peg_d/2, cc_peg_cut);
    translate([-peg_h, 0, 0]) rotate([0, -90, 0]) linear_extrude(0.01) tear2d(cc_peg_d/2 - 0.25, cc_peg_cut);
  }
  translate([0, 0, -cc_peg_cut]) rotate([0, 45, 0]) translate([-10, -5, 0]) cube([20, 10, 10]);
}

// Corner pocket for the NodeMCU: an L-shaped rim around a 5x5 seat.
// Posts closer than 2 mm to a wall are merged into it.
post_s = 5;
post_f = 1.2 + pcb_tol;
mcu_corners = [[mcu_x0, mcu_y0, -1, -1], [mcu_x1, mcu_y0, 1, -1],
               [mcu_x0, mcu_y0 + mcu_w, -1, 1], [mcu_x1, mcu_y0 + mcu_w, 1, 1]];

module corner_post(x, y, dx, dy) {
  q = [dx > 0 ? x - post_s : x - post_f,  dy > 0 ? y - post_s : y - post_f,
       dx > 0 ? x + post_f : x + post_s,  dy > 0 ? y + post_f : y + post_s];
  x0 = q[0] < 2 ? -0.5 : q[0];        x1 = in_x - q[2] < 2 ? in_x + 0.5 : q[2];
  y0 = q[1] < 2 ? -0.5 : q[1];        y1 = in_y - q[3] < 2 ? in_y + 0.5 : q[3];
  difference() {
    translate([x0, y0, 0]) cube([x1 - x0, y1 - y0, lift + 2.5]);
    translate([dx > 0 ? x - post_s - 1 : x - pcb_tol, dy > 0 ? y - post_s - 1 : y - pcb_tol, lift])
      cube([post_s + 1 + pcb_tol, post_s + 1 + pcb_tol, 10]);
  }
}

// Wall boss for one CC1101 hole: 4.5 mm square face, 45-degree underside so it
// prints without supports, horizontal self-supporting peg (cc_peg) into the hole.
module cc_boss(y) {
  d = cc_standoff;  s = 4.5;
  hull() {
    translate([in_x - d, y - s/2, cc_hz - s/2]) cube([d + 0.5, s, s]);
    translate([in_x - 0.01, y - s/2, cc_hz - s/2 - d]) cube([0.51, s, 0.01]);
  }
  translate([in_x - d, y, cc_hz]) cc_peg();
}

// ---------- box ----------
module box_solid() {
  difference() {
    rbox_ch(ox, oy, oz, r_out, bed_ch);
    translate([wall, wall, floor_t]) rbox(in_x, in_y, in_h + 1, r_in);
    // micro-USB
    inside() translate([in_x - 1, mcu_y0 + mcu_w/2, lift + pcb_t + usb_dz])
      rrect_x(usb_w, usb_h, wall + 2);
    // pry slot for the lid
    translate([ox/2 - 6, oy - wall - 1, oz - 1.5]) cube([12, wall + 2, 2]);
    // M2 screw through the left wall
    inside() translate([-wall - 1, m2_y, m2_z]) rotate([0, 90, 0]) cylinder(d = m2_hole, h = wall + 2);
  }
  inside() {
    for (c = mcu_corners) corner_post(c[0], c[1], c[2], c[3]);
    for (i = [0, hole_dx], j = [0, hole_dy]) translate([hx0 + i, hy0 + j, lift]) peg(mcu_peg_d);
    for (y = [cc_y0 + cc_hole_y, cc_y0 + cc_w - cc_hole_y]) cc_boss(y);
    // button pillar, flared at the floor
    translate([btn_x, btn_y, 0]) pillar(0, btn_seat);
  }
}

// Button pillar shape, inset by i. Hollow (btn_pillar_hollow): a 1.5 mm shell
// open through the floor, so resin drains and costs less; the top stays solid
// and the hollow ends in a 45-degree roof, so FDM needs no support inside.
module pillar(i, h) hull() {
  translate([-btn_post/2 + i, -btn_post/2 + i, 0]) cube([btn_post - 2*i, btn_post - 2*i, h]);
  translate([-(btn_post + 6)/2 + i, -(btn_post + 6)/2 + i, 0]) cube([btn_post + 6 - 2*i, btn_post + 6 - 2*i, 0.01]);
}
module box() {
  difference() {
    box_solid();
    // hollow ends in a 45-degree pyramid roof, not a flat bridge, 2 mm under the top
    if (btn_pillar_hollow) inside() translate([btn_x, btn_y, -floor_t - 1]) hull() {
      roof = btn_post/2 - 1.5;
      h = btn_seat - 2 + floor_t + 1 - roof;
      pillar(1.5, h);
      translate([-0.01, -0.01, h + roof - 0.02]) cube([0.02, 0.02, 0.02]);
    }
  }
}

// ---------- lid ----------
module lid() {
  finger_z = floor_t + lift + pcb_t + finger_gap;   // just above the NodeMCU
  lip_x = in_x - 2*lid_tol;  lip_y = in_y - 2*lid_tol;
  difference() {
    union() {
      // plate, outer face down on the bed: same chamfer as the box bottom
      translate([0, 0, oz + lid_t]) mirror([0, 0, 1]) rbox_ch(ox, oy, lid_t, r_out, bed_ch);
      // lip: locates the lid only, lead-in chamfer on its outer bottom edge,
      // corners rounded to follow the box's r_in at lid_tol
      translate([wall + lid_tol, wall + lid_tol, oz - lip_h]) difference() {
        hull() {
          translate([lip_chamfer, lip_chamfer, 0]) rbox(lip_x - 2*lip_chamfer, lip_y - 2*lip_chamfer, lip_h, r_in - lid_tol - lip_chamfer);
          translate([0, 0, lip_chamfer]) rbox(lip_x, lip_y, lip_h - lip_chamfer, r_in - lid_tol);
        }
        translate([lip_t, lip_t, -1]) cube([lip_x - 2*lip_t, lip_y - 2*lip_t, lip_h + 2]);
      }
      // M2 nut tab on the left lip, tab_gap from the wall, same lead-in
      inside() translate([tab_gap, tab_y0, tab_z0]) hull() {
        translate([lip_chamfer, 0, 0]) cube([tab_d - lip_chamfer, tab_w, in_h - tab_z0 + 0.01]);
        translate([0, 0, lip_chamfer]) cube([tab_d, tab_w, in_h - tab_z0 - lip_chamfer + 0.01]);
      }
      // pad over the SMA flange, same footprint: the antenna clamps the lid on it
      if (sma_pad > 0) translate([wall + sma_x - sma_body_w/2, wall + cc_cy - sma_body_w/2, oz - sma_pad])
        cube([sma_body_w, sma_body_w, sma_pad + 0.01]);
      // OLED frame under the window, longer on the front for the flex loop
      translate([wall + oled_x, wall + oled_y - oled_fpc/2, oz - oled_t/2]) difference() {
        cube([oled_pcb_w + 0.6 + 2*oled_frame, oled_pcb_h + oled_fpc + 0.6 + 2*oled_frame, oled_t], center = true);
        cube([oled_pcb_w + 0.6, oled_pcb_h + oled_fpc + 0.6, oled_t + 1], center = true);
      }
      // frame back wall carried into the lip: closes the lay_tol - lid_tol slit
      translate([wall + oled_x - oled_pcb_w/2 - 0.3 - oled_frame, wall + oled_y + oled_pcb_h/2 + 0.3 + oled_frame - 0.01, oz - oled_t])
        cube([oled_pcb_w + 0.6 + 2*oled_frame, lay_tol - lid_tol + 0.1, oled_t]);
      // fingers on the bare PCB near the ESP-12 end corners (clear of pins, holes
      // and resistors), 1 mm chamfer at the root
      for (y = finger_y) translate([wall + finger_x, wall + y, 0]) {
        translate([-finger_s/2, -finger_s/2, finger_z]) cube([finger_s, finger_s, oz - finger_z + 0.01]);
        hull() {
          translate([-finger_s/2, -finger_s/2, oz - 1]) cube([finger_s, finger_s, 1]);
          translate([-finger_s/2 - 1, -finger_s/2 - 1, oz - 0.01]) cube([finger_s + 2, finger_s + 2, 0.02]);
        }
      }
    }
    // M2: hole through the tab, nut slot open to the tab's bottom face
    inside() {
      translate([tab_gap - 1, m2_y, m2_z]) rotate([0, 90, 0]) cylinder(d = m2_tab_hole, h = tab_d + 2);
      translate([nut_slot_x0, m2_y - nut_slot_w/2, tab_z0 - 1]) cube([nut_slot_t, nut_slot_w, nut_slot_top - tab_z0 + 1]);
    }
    // button cap
    translate([wall + btn_x, wall + btn_y, oz - 1]) {
      cylinder(d = btn_hole, h = lid_t + 2);
      // chamfer on the outer face, which prints on the bed
      translate([0, 0, 1 + lid_t - 0.4]) cylinder(d1 = btn_hole, d2 = btn_hole + 0.8, h = 0.41);
    }
    // SMA
    translate([wall + sma_x, wall + cc_cy, oz - sma_pad - 1]) cylinder(d = sma_d, h = sma_pad + lid_t + 2);
    // OLED window, 45-degree chamfer outwards
    translate([wall + oled_x, wall + oled_y + oled_view_dy, oz])
      hull() {
        translate([0, 0, -0.5]) cube([oled_view_w + 0.4, oled_view_h + 0.4, 1], center = true);
        translate([0, 0, lid_t]) cube([oled_view_w + 0.4 + 2*lid_t, oled_view_h + 0.4 + 2*lid_t, 0.02], center = true);
      }
  }
}

module lid_print() { translate([0, oy, oz + lid_t]) rotate([180, 0, 0]) lid(); }

// ---------- simplified electronics, preview only ----------
module parts(lid_dz = 0) {
  row_y = 1.25;                         // pin rows 1.25 mm from the long edges
  hdr_w = 4*2.54;                       // CC1101 2x4 header, across the PCB
  inside() {
    // NodeMCU with jumpers on both rows
    if (show_nodemcu) translate([mcu_x0, mcu_y0, lift]) {
      color("darkgreen") cube([mcu_l, mcu_w, pcb_t]);
      color("silver") translate([0.8, (mcu_w - 16)/2, pcb_t]) cube([24, 16, 3]);
      color("silver") translate([mcu_l - 5.5 + usb_over, mcu_w/2 - 4, pcb_t]) cube([5.5, 8, 2.8]);
      for (y = [row_y, mcu_w - row_y]) {
        color("black") translate([pin_x0 - 1.27, y - 1.27, -hdr_spacer]) cube([15*2.54, 2.54, hdr_spacer]);
        color("dimgray") translate([pin_x0 - 1.27, y - 1.27, -hdr_spacer - dupont_l])
          cube([15*2.54, 2.54, dupont_l]);
      }
    }
    // CC1101 standing, header at the bottom, jumpers towards -x
    if (show_cc1101) translate([cc_px, cc_y0, cc_z0]) {
      color("royalblue") cube([cc_pcb_t, cc_w, cc_l]);
      color("black") translate([-hdr_spacer, (cc_w - hdr_w)/2, 0.3]) cube([hdr_spacer, hdr_w, 2*2.54]);
      color("dimgray") translate([-hdr_spacer - dupont_l, (cc_w - hdr_w)/2, 0.3])
        cube([dupont_l, hdr_w, 2*2.54]);
    }
    if (show_cc1101) translate([sma_x, cc_cy, cc_z1]) {
      color("gold") translate([0, 0, sma_body_l/2]) cube([sma_body_w, sma_body_w, sma_body_l - 0.01], center = true);
      color("gold") translate([0, 0, sma_body_l]) cylinder(d = sma_thread_d, h = sma_l - sma_body_l);
    }
    // washer and SMA panel nut on the lid, straight antenna on top
    nut_dz = sma_panel_nut ? sma_washer_t + sma_nut_t : 0;
    if (show_hardware && show_lid && sma_panel_nut) translate([sma_x, cc_cy, in_h + lid_t + lid_dz]) {
      color("silver") difference() {
        cylinder(d = sma_washer_d, h = sma_washer_t);
        translate([0, 0, -1]) cylinder(d = sma_thread_d, h = 3);
      }
      color("silver") translate([0, 0, sma_washer_t]) difference() {
        cylinder(d = sma_nut_af/cos(30), h = sma_nut_t, $fn = 6);
        translate([0, 0, -1]) cylinder(d = sma_thread_d, h = sma_nut_t + 2);
      }
    }
    ant_z = sma_panel_nut ? in_h + lid_t + nut_dz : cc_z1 + sma_body_l + sma_gap;
    // stubby 433 MHz antenna as photographed: chrome collar, hex coupling nut,
    // black rubber whip (rough sizes from photos; only sma_gap is measured)
    if (show_antenna) translate([sma_x, cc_cy, ant_z + lid_dz]) {
      color("silver") cylinder(d = 7, h = 3.5);
      color("gold") translate([0, 0, 3.5]) cylinder(d = 8/cos(30), h = 5, $fn = 6);
      color("black") translate([0, 0, 8.5]) cylinder(d = 9.5, h = 38);
      color("black") translate([0, 0, 46.5]) scale([1, 1, 0.9]) sphere(d = 9.5);
    }
    // M2 nut in the lid tab; the screw goes with the lid, pulled out when it is lifted
    if (show_hardware && show_lid) {
      color("silver") translate([nut_slot_x0, m2_y, m2_z + lid_dz]) rotate([0, 90, 0])  // corners up and down
        difference() {
          cylinder(d = nut_ac, h = nut_t, $fn = 6);
          translate([0, 0, -1]) cylinder(d = 2, h = nut_t + 2);
        }
      color("silver") translate([lid_dz > 0 ? -10 : 0, m2_y, m2_z + lid_dz]) {
        translate([-wall, 0, 0]) rotate([0, 90, 0]) cylinder(d = 2, h = m2_screw_l);
        translate([-wall, 0, 0]) rotate([0, -90, 0]) intersection() {   // pan head on the wall face
          scale([1, 1, 0.8]) sphere(d = 3.8);
          translate([-2, -2, 0]) cube([4, 4, 2]);
        }
      }
    }
    // OLED: PCB + glass, flex loop on the front edge, 4-pin header along the back
    // edge pointing down, jumpers
    if (show_oled) translate([oled_x, oled_y, in_h + lid_dz]) {
      color("white") translate([0, 0, -oled_t/2]) cube([oled_pcb_w, oled_pcb_h, oled_t], center = true);
      color("orange") translate([-6, -oled_pcb_h/2 - oled_fpc, -oled_t]) cube([12, oled_fpc, oled_t]);
      translate([-2*2.54, oled_hdr_y - oled_y - 1.27, -oled_t]) {
        color("black") translate([0, 0, -hdr_spacer]) cube([4*2.54, 2.54, hdr_spacer]);
        color("dimgray") translate([0, 0, -hdr_spacer - dupont_l]) cube([4*2.54, 2.54, dupont_l]);
      }
    }
    // tactile switch on its pillar: body, legs, stem, cap
    if (show_button) translate([btn_x, btn_y, btn_seat]) {
      color("black") translate([-btn_w/2, -btn_w/2, 0]) cube([btn_w, btn_w, btn_body_h]);
      color("silver") for (i = [-1, 1], j = [-1, 1])
        translate([i*6.25 - 0.35, j*2.5 - 0.5, -3.5]) cube([0.7, 1, 3.5]);
      color("green") translate([0, 0, btn_body_h]) cylinder(d = 4, h = 1.5);
      color("green") translate([0, 0, btn_body_h + 1.5]) cylinder(d = btn_cap_d, h = btn_top - btn_body_h - 1.5);
    }
  }
}

// ---------- output ----------
module scene() {
  if (show_box) box();
  if (show_lid) color("orange", lid_opacity) translate([0, 0, lid_lift]) lid();
  parts(lid_dz = lid_lift);
}

if (part == "box") box();
else if (part == "lid") lid_print();
else if (part == "test") {
  // the top test_h of the box walls only (screw hole, pry slot, rim), plus the lid
  translate([0, 0, -(oz - test_h)]) difference() {
    intersection() {
      box();
      translate([-1, -1, oz - test_h]) cube([ox + 2, oy + 2, test_h + 1]);
    }
    translate([wall, wall, 0]) rbox(in_x, in_y, oz + 1, r_in);
  }
  translate([ox + 5, 0, 0]) lid_print();
}
else if (cut_y > 0) intersection() {  // the cut view loses the colours
  scene();
  translate([-1, wall + cut_y, -1]) cube([ox + 2, oy + 2, 200]);
}
else scene();
