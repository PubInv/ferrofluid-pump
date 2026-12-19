// =====================================================================
//  C-shaped tube frame  (tubes A-E, corners 1-4, pads on D and E)
//
//  Layout (top view, matching the sketch):
//
//        3 ──── B ──── 1
//        │             │
//        D             │
//                      A
//        E             │
//        │             │
//        4 ──── C ──── 2
//
//  D and E point at each other with a gap between them. A rectangular
//  pad sits on the free end of D and of E, facing into that gap.
//
//  Everything is solid. B and C are identical; D and E are identical.
//  All four corners are identical 90-degree bends.
//  One diameter (tube_d) drives every tube AND every corner, and one
//  set of pad_* values drives both pads.
//
//  Requires OpenSCAD 2019.05 or newer (rotate_extrude with angle).
// =====================================================================

/* [Resolution] */
$fn = 96;

/* [Tube diameter - applies to A, B, C, D, E and all corners] */
tube_d = 20;      // diameter (mm)

/* [Tube lengths] */
A_len  = 100;     // tube A, the long spine (mm)
BC_len = 60;      // tubes B and C, identical (mm)
DE_len = 20;      // tubes D and E, identical (mm)

/* [Corners 1-4 - identical 90 degree bends] */
corner_r = 20;    // bend radius measured to the tube CENTERLINE (mm); must be > tube_d/2

/* [Pads on D and E - both pads share these values] */
pad_t    = 10;    // thickness along the tube axis, pointing into the gap (mm)
pad_w    = 20;    // width across the tube, lying in the frame plane at roll = 0 (mm)
pad_h    = 40;    // height, perpendicular to the frame plane at roll = 0 (mm)
pad_roll = 0;     // rotation about the tube axis (deg): 0 = h is perpendicular to the plane, 90 = h lies in the plane

/* [Display] */
show_A       = true;
show_B       = true;
show_C       = true;
show_D       = true;
show_E       = true;
show_corners = true;
show_pads    = true;
use_colors   = true;

/* [Hidden] */
eps = 0.01;       // tiny overlap at joints so the union is watertight

// ---------------------------------------------------------------------
//  Derived values and sanity checks
// ---------------------------------------------------------------------
// Distance between the flat end faces of D and E
gap_DE = A_len + 2*corner_r - 2*DE_len;

// Distance between the two pads' facing surfaces
pad_gap = gap_DE - 2*pad_t;

assert(corner_r > tube_d/2,
       "corner_r must be larger than tube_d/2 (otherwise the bend folds through itself)");
assert(gap_DE >= 0,
       str("D and E overlap (gap = ", gap_DE,
           "). Increase A_len or corner_r, or shorten DE_len."));
assert(pad_gap > 0,
       str("The pads touch or overlap (gap = ", pad_gap,
           "). Make the pads thinner, shorten DE_len, or increase A_len / corner_r."));

echo(gap_between_D_and_E = gap_DE);
echo(gap_between_pads = pad_gap);

// ---------------------------------------------------------------------
//  Building blocks
// ---------------------------------------------------------------------

// Solid straight tube, starts at the origin and runs along +X.
// join_start / join_end add a tiny overlap where it meets a corner.
module tube(len, join_start = true, join_end = true) {
    s = join_start ? eps : 0;
    e = join_end   ? eps : 0;
    translate([-s, 0, 0])
        rotate([0, 90, 0])
            cylinder(h = len + s + e, d = tube_d);
}

// Solid 90 degree bend. Starts at the origin heading +X,
// turns right (clockwise from above) and ends at (corner_r, -corner_r) heading -Y.
module corner() {
    translate([0, -corner_r, 0])
        rotate_extrude(angle = 90)
            translate([corner_r, 0])
                circle(d = tube_d);
}

module paint(c) {
    if (use_colors) color(c) children();
    else children();
}

// ---------------------------------------------------------------------
//  Named parts
// ---------------------------------------------------------------------
module part_A() { if (show_A) paint("steelblue")  tube(A_len); }
module part_B() { if (show_B) paint("seagreen")   tube(BC_len); }
module part_C() { if (show_C) paint("seagreen")   tube(BC_len); }
module part_D() { if (show_D) paint("goldenrod")  tube(DE_len, join_start = false); }
module part_E() { if (show_E) paint("goldenrod")  tube(DE_len, join_end   = false); }

// Rectangular prism lying along the tube axis (local +X) from x0 to x0 + t,
// centered on the tube axis and rolled about it by `roll` degrees.
module pad(x0, t, w, h, roll) {
    rotate([roll, 0, 0])
        translate([x0, -w/2, -h/2])
            cube([t, w, h]);
}

// Pad D: starts at D's free end (local x = 0) and extends backwards into the gap.
module part_padD() {
    if (show_pads) paint("slategray")
        pad(-pad_t, pad_t + eps, pad_w, pad_h, pad_roll);
}

// Pad E: starts at E's free end (local x = DE_len) and extends forwards into the gap.
module part_padE() {
    if (show_pads) paint("slategray")
        pad(DE_len - eps, pad_t + eps, pad_w, pad_h, pad_roll);
}

module part_corner() { if (show_corners) paint("indianred") corner(); }

// ---------------------------------------------------------------------
//  Assembly (walks along the centerline, turning right at every corner)
// ---------------------------------------------------------------------
module advance(len) { translate([len, 0, 0]) children(); }

module after_corner() {
    translate([corner_r, -corner_r, 0]) rotate([0, 0, -90]) children();
}

module assembly() {
    rotate([0, 0, 90]) {                 // D's free end sits at the origin, pointing +Y
        part_D();
        part_padD();
        advance(DE_len) {
            part_corner();               // corner 3
            after_corner() {
                part_B();
                advance(BC_len) {
                    part_corner();       // corner 1
                    after_corner() {
                        part_A();
                        advance(A_len) {
                            part_corner();   // corner 2
                            after_corner() {
                                part_C();
                                advance(BC_len) {
                                    part_corner();   // corner 4
                                    after_corner() {
                                        part_E();
                                        part_padE();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

assembly();