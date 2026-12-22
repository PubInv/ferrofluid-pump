// =====================================================================
//  C-shaped tube frame  (tubes A-E, corners 1-4, pole pieces on D and E)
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
//  D and E point at each other with a gap between them. A pole piece
//  slides onto the free end of D and of E. Each pole piece has a hole
//  through it, slightly bigger than the tube, and sits with its inner
//  face flush with the tube's end face. The pole pieces are separate
//  solids (0.1 mm clearance by default) so they can be printed on their
//  own and attached later.
//
//  Two styles of pole piece are available (pad_style):
//    "rectangular" - a flat block.
//    "curved"      - a slice of a hollow ring (a washer) standing so that
//                    the tube runs along the ring's axis. Looking along
//                    the tube (the Y direction) you see the ring; the
//                    tube meets the slice at the midpoint of its arc, so
//                    it is always perpendicular to the curve's tangent
//                    there. The pieces are exact slices of one ring, so
//                    curve_pieces of them placed around the ring's axis
//                    rebuild it.
//
//  Stacking: rectangular assemblies stack in Z. Curved assemblies continue
//  from the top of that stack around a ring that stands in the X-Z plane.
//  The curved sizes and positions are all calculated from the rectangular
//  pad values. Set rect_count and curve_count in the [Stacking] section.
//
//  Everything else is solid. B and C are identical; D and E are identical.
//  All four corners are identical 90-degree bends.
//  One diameter (tube_d) drives every tube AND every corner, and one
//  set of values drives both pole pieces of the chosen style.
//
//  Requires OpenSCAD 2019.05 or newer (rotate_extrude with angle).
// =====================================================================

/* [Resolution] */
$fn = 96;

/* [Pole piece style - used by assembly() when it is called without an argument] */
pad_style = "curved"; // [rectangular, curved]

/* [Tube diameter - applies to A, B, C, D, E and all corners] */
tube_d = 9.525;      // diameter (mm)

/* [Tube lengths] */
A_len  = 30;     // tube A, the long spine (mm)
BC_len = 20;      // tubes B and C, identical (mm)
DE_len = 10;      // tubes D and E, identical (mm)

/* [Corners 1-4 - identical 90 degree bends] */
corner_r = 5;    // bend radius measured to the tube CENTERLINE (mm); must be > tube_d/2

/* [Holes in the pole pieces - both styles] */
hole_clearance = 0.1;   // how much bigger the hole's RADIUS is than the tube's radius (mm)

/* [Rectangular pole pieces - both pads share these values] */
pad_t          = 5;    // thickness along the tube axis; the pad covers this much of the tube's end (mm)
pad_w          = 3 * (A_len - 2 * DE_len);    // width across the tube, lying in the frame plane at roll = 0 (mm); must be bigger than the hole
pad_h          = pad_w;    // height, perpendicular to the frame plane at roll = 0 (mm); must be bigger than the hole
pad_roll       = 0;     // rotation about the tube axis (deg): 0 = h is perpendicular to the plane, 90 = h lies in the plane
                        //   (must be a multiple of 90 when stacking)

/* [Curved pole pieces - slices of a hollow ring (a washer)] */
// Width, thickness, angle and inner radius are calculated from the values above.
curve_pieces      = 6;  // number of curved pieces in ONE full circle (whole number, 3 or more)
curve_min_inner_r = 1;  // smallest inner radius allowed (mm); only used if the pads are very flat
curve_roll        = 0;  // rotation about the tube axis (deg), sets where the ring's center is relative to the tube:
                        //   0 = in the frame plane, outside the frame (so the arc runs perpendicular to the plane)
                        //   90 = above the plane, 180 = in the plane, inside the frame, 270 = below the plane

/* [Stacking] */
rect_count  = 3;   // rectangular assemblies stacked in Z (0 = none)
curve_count = 3;   // curved assemblies on the ring, starting on top of the stack
                   //   curve_pieces / 2 = top half,  curve_pieces = full circle

/* [Display] */
show_A       = true;
show_B       = true;
show_C       = true;
show_D       = true;
show_E       = true;
show_corners = true;
show_pads    = true;    // pole pieces of the chosen style
use_colors   = true;

/* [Hidden] */
eps = 0.01;       // tiny overlap at tube/corner joints so the union is watertight

// ---------------------------------------------------------------------
//  Derived values and sanity checks
// ---------------------------------------------------------------------
// Diameter / radius of the hole through each pole piece
hole_d = tube_d + 2*hole_clearance;
hole_r = hole_d / 2;

// Distance between the flat end faces of D and E. The pole pieces are flush with
// the tube ends, so this is also the gap between the two pole pieces.
// (the two corner bends cancel out, so corner_r does not change it)
gap_DE = A_len - 2*DE_len;

// --- size of a rectangular pad as it sits in the stack (pad_roll = 90 swaps w and h) ---
pad_on_side = abs(pad_roll % 180) == 90;
stack_w = pad_on_side ? pad_h : pad_w;   // horizontal size across the tube
stack_h = pad_on_side ? pad_w : pad_h;   // vertical size = spacing between stacked tubes

// --- curved piece geometry, taken from the rectangular pad ---
curve_w       = stack_w;                 // end face of a curved piece = top face of a rectangular pad
curve_t       = pad_t;
curve_ang_deg = 360 / curve_pieces;
curve_angle   = 2*PI / curve_pieces;     // the same angle in radians
// The hole should sit stack_h/2 from each end face, like in a rectangular pad:
//     (inner_r + curve_w/2) * sin(angle/2) = stack_h/2
curve_pitch_inner_r = stack_h / (2*sin(curve_ang_deg/2)) - curve_w/2;
curve_inner_r = max(curve_pitch_inner_r, curve_min_inner_r);
curve_r_out   = curve_inner_r + curve_w;
curve_r_mid   = curve_inner_r + curve_w/2;     // radius of the arc the tube passes through
// Shortest distance from the hole's center to an end face of the slice
curve_edge_dist = curve_ang_deg/2 < 90 ? curve_r_mid * sin(curve_ang_deg/2) : curve_r_mid;
// Outline of the slice as seen along the tube: [Y, Z] offsets from the tube axis, before the roll
curve_outline = [ for (r = [curve_inner_r, curve_r_out], i = [0:60])
                    let (phi = -curve_ang_deg/2 + i*curve_ang_deg/60)
                    [curve_r_mid - r*cos(phi), -r*sin(phi)] ];
// How far the slice reaches toward tube A (global +X, the inside of the frame), after the roll
curve_x_max = max([ for (p = curve_outline) -(p[0]*cos(curve_roll) - p[1]*sin(curve_roll)) ]);
// Distance from D's / E's axis to the near surface of tube A
x_A_face = BC_len + 2*corner_r - tube_d/2;

// --- where the ring sits ---
ring_x = -curve_r_mid;                   // ring center, one mid radius to the side of the D/E axis
ring_z = (rect_count - 0.5) * stack_h;   // level with the top face of the rectangular stack
// A long enough ring comes back round underneath and would pass through the stack
ring_hits_stack = rect_count > 0 &&
                  curve_count * curve_ang_deg > 360 - acos(curve_inner_r / curve_r_out);

assert(pad_style == "rectangular" || pad_style == "curved",
       "pad_style must be \"rectangular\" or \"curved\"");
assert(corner_r > tube_d/2,
       "corner_r must be larger than tube_d/2 (otherwise the bend folds through itself)");
assert(gap_DE > 0,
       str("D and E (and their pole pieces) touch or overlap (gap = ", gap_DE,
           "). Increase A_len or shorten DE_len."));
assert(curve_pieces >= 3 && curve_pieces == floor(curve_pieces),
       "curve_pieces must be a whole number, 3 or more");
assert(curve_count >= 0 && curve_count <= curve_pieces,
       "curve_count must be between 0 and curve_pieces (more would overlap the first pieces)");
assert(rect_count == 0 || pad_roll % 90 == 0,
       "pad_roll must be a multiple of 90 for the rectangular pads to stack flat");

echo(hole_diameter = hole_d);
echo(gap_between_pads = gap_DE);

// Checks for one pole piece style (assembly() calls this for the style it draws)
module check_style(style) {
    assert(style == "rectangular" || style == "curved",
           "the style must be \"rectangular\" or \"curved\"");
    if (style == "rectangular") {
        assert(pad_t <= DE_len,
               "pad_t must not be bigger than DE_len (the pad would run over the corner)");
        assert(pad_w > hole_d && pad_h > hole_d,
               str("pad_w and pad_h must both be bigger than the hole diameter (", hole_d, " mm)"));
    } else {
        assert(curve_angle > 0 && curve_angle <= 2*PI,
               "curve_angle (radians) must be greater than 0 and at most 2*PI");
        assert(curve_inner_r > 0, "curve_inner_r must be positive (check curve_min_inner_r)");
        assert(curve_w > hole_d,
               str("curve_w must be bigger than the hole diameter (", hole_d, " mm)"));
        assert(curve_t > 0 && curve_t <= DE_len,
               "curve_t must be positive and not bigger than DE_len (the piece would run over the corner)");
        assert(curve_edge_dist > hole_r,
               "the arc is too short for the hole: increase pad_h or reduce curve_pieces");
        assert(curve_x_max < x_A_face,
               str("the curved pieces reach ", curve_x_max, " mm toward tube A, whose surface is only ",
                   x_A_face, " mm from the D/E axis, so they would run into it. Make the pads smaller ",
                   "(pad_w) or change curve_roll."));
    }
}

// Console summary for one pole piece style
module report_style(style) {
    echo(pole_piece_style = style);
    if (style == "curved") {
        echo(curve_angle_deg = curve_ang_deg,
             pieces_to_complete_the_ring = 2*PI / curve_angle);
        echo(arc_length_inner = curve_inner_r * curve_angle,
             arc_length_mid   = curve_r_mid * curve_angle,
             arc_length_outer = curve_r_out * curve_angle);
    }
}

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

// ---- rectangular pole piece ----

// Rectangular block lying along the tube axis (local +X) from x0 to x0 + t, centered on
// the tube axis, with a round hole (diameter hole_d) through its center along the axis.
// Rolled about the tube axis by `roll` degrees.
module pad(x0, t, w, h, roll) {
    rotate([roll, 0, 0])
        difference() {
            translate([x0, -w/2, -h/2])
                cube([t, w, h]);
            translate([x0 - 1, 0, 0])
                rotate([0, 90, 0])
                    cylinder(h = t + 2, d = hole_d);
        }
}

// ---- curved pole piece ----

// A slice of a hollow ring (a washer), standing so that the tube runs along the ring's axis.
// The slice spans x0 .. x0 + t along the tube axis (local +X) and its arc lies in the plane
// perpendicular to the tube. The ring's center is curve_r_mid away from the tube axis (at local
// +Y before the roll), so the tube hits the slice at the midpoint of its arc, in the middle of
// its width, perpendicular to the curve's tangent. The hole follows the tube axis.
// Rolled about the tube axis by `roll` degrees.
module curved_pad(x0, t, roll) {
    rotate([roll, 0, 0])
        difference() {
            // Ring slice built around the Z axis (slice centered on +X, thickness along Z), then
            // turned so that  Z -> tube axis (+X),  slice midpoint -> tube axis,  ring center -> +Y
            multmatrix([[ 0,  0, 1, x0],
                        [-1,  0, 0, curve_r_mid],
                        [ 0, -1, 0, 0],
                        [ 0,  0, 0, 1]])
                rotate([0, 0, -curve_ang_deg/2])
                    rotate_extrude(angle = curve_ang_deg)
                        translate([curve_inner_r, 0])
                            square([curve_w, t]);
            translate([x0 - 1, 0, 0])
                rotate([0, 90, 0])
                    cylinder(h = t + 2, d = hole_d);
        }
}

// ---- pole pieces on D and E ----

// Pole piece D: slides onto D's free end (local x = 0), covering the last part of the tube.
module part_padD(style) {
    if (show_pads) {
        if (style == "curved")
            paint("cadetblue")
                curved_pad(0, curve_t, curve_roll);
        else
            paint("slategray")
                pad(0, pad_t, pad_w, pad_h, pad_roll);
    }
}

// Pole piece E: slides onto E's free end (local x = DE_len), covering the last part of the tube.
module part_padE(style) {
    if (show_pads) {
        if (style == "curved")
            paint("cadetblue")
                curved_pad(DE_len - curve_t, curve_t, curve_roll);
        else
            paint("slategray")
                pad(DE_len - pad_t, pad_t, pad_w, pad_h, pad_roll);
    }
}

module part_corner() { if (show_corners) paint("indianred") corner(); }

// ---------------------------------------------------------------------
//  Assembly (walks along the centerline, turning right at every corner)
// ---------------------------------------------------------------------
module advance(len) { translate([len, 0, 0]) children(); }

module after_corner() {
    translate([corner_r, -corner_r, 0]) rotate([0, 0, -90]) children();
}

// style: "rectangular" or "curved" (defaults to the pad_style dropdown)
module assembly(style = pad_style) {
    check_style(style);
    report_style(style);
    rotate([0, 0, 90]) {                 // D's free end sits at the origin, pointing +Y
        part_D();
        part_padD(style);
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
                                        part_padE(style);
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

// ---------------------------------------------------------------------
//  Stacking
// ---------------------------------------------------------------------

// Rectangular assemblies, one pad height apart in Z
module rect_stack() {
    if (rect_count > 0)
        for (i = [0 : rect_count - 1])
            translate([0, 0, i * stack_h])
                assembly("rectangular");
}

// Curved assembly number i. Number 0 sits on the rectangular stack, and each
// following one butts against the end face of the one before it.
module ring_piece(i) {
    mid = (i + 0.5) * curve_ang_deg;              // angle of the piece's middle, from +X toward +Z
    translate([ring_x, 0, ring_z])                // 3. move the ring center into place
        rotate([0, -(mid + curve_roll), 0])       // 2. swing the piece around the ring center
            translate([curve_r_mid * cos(curve_roll), 0,
                       -curve_r_mid * sin(curve_roll)])   // 1. bring the ring center to the origin
                assembly("curved");
}

module curved_ring() {
    if (curve_count > 0)
        for (i = [0 : curve_count - 1])
            ring_piece(i);
}

if (curve_pitch_inner_r < curve_min_inner_r)
    echo("NOTE: pads are too flat for equal tube spacing. Curved pieces still stack flush, with their tubes further apart.");
if (ring_hits_stack)
    echo("NOTE: this many curved pieces would pass through the rectangular stack, so the stack is not drawn.");

if (!ring_hits_stack) rect_stack();
curved_ring();