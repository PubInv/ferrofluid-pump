// Radially clipped wings. All angles in degrees, dimensions in mm.
// Increase pitch to lengthen each pad. The centerline length is pitch-joint_gap.
// wing_clip is the reduction in half-width at the socket rim.
// pair shows two pads at test_angle. pad_overlap and frame_overlap show
// only intersecting material (empty output means no volumetric overlap).
// Use F6. frame_overlap tests two units with the visible core and pad parts enabled.
// The winding envelope is an optional preview around the spine.
// Articulated C-frame array | mm, degrees
// Each angle turns the NEXT frame about the previous nose center.
// Positive turns toward +X (spine side). All D/E axes stay parallel.
// The joints are geometric, with no retaining hardware.
// Use layout="legacy" for the rectangular stack.
// For sheet cutting, export one DXF each from cut_core, cut_pole_face, and cut_pole_socket.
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
//  slides onto a round end of D or E. Each core end seats against the flat
//  floor of a blind circular socket. The pole faces extend into the core
//  gap, leaving a smaller ferrofluid gap. The pole pieces can be printed
//  separately and attached later (0.1 mm clearance per side by default).
//
//  The crescent pads form the articulated chain. Rectangular pads are flat
//  blocks for a single frame or for stacking along Z with rect_count.
//
//  Everything else is solid. B and C are identical; D and E are identical.
//  All four corners are identical 90-degree bends.
//  The round core and corners share tube_d, and both pole pieces share
//  the same dimensions.
//
//  Requires OpenSCAD 2019.05 or newer (rotate_extrude with angle).
// =====================================================================

/* [Crescent array] */
layout = "chain"; // [chain, single_pad, single_frame, pair, pad_overlap, frame_overlap, legacy, cut_core, cut_pole_face, cut_pole_socket]
magnet_count = 6;
bend_angles = [0, 0, 0, -45, -45]; // One angle per joint. Keep abs(angle) below mesh_pad_bound_deg in the console (48.32 deg at these defaults).
default_bend = 0; // used for missing angles, or every joint if bend_angles = []
joint_gap = 0.25; // radial clearance, mm
pitch = 20; // spacing of successive virtual pivots
wing_clip = 1; // per side, measured across the socket mouth. Zero restores original wings.
test_angle = 80; // for pair, pad_overlap and frame_overlap only
alternate_colors = true;

/* [Resolution] */
$fn = 96;

/* [Pole piece style - used by assembly() when it is called without an argument] */
pad_style = "crescent"; // [crescent, rectangular]

/* [Tube diameter - applies to A, B, C, D, E and all corners] */
tube_d = 5;      // diameter (mm)

/* [Tube lengths] */
A_len  = 40;     // tube A, the long spine (mm)
BC_len = 20;      // tubes B and C, identical (mm)

ferrofluid_gap = 5; // distance between the pole faces (mm), smaller than core_gap
core_gap = ferrofluid_gap+4;    // distance between the D and E core end faces (mm)

/* [Coil preview] */
show_coil = true;
coil_awg = 17;       // AWG of the bare wire (0 = 1/0, -1 = 2/0, etc.)
coil_turns = 80;     // turns per electromagnet
coil_enamel = 0.037; // estimated insulation thickness per side (mm)
coil_end_margin = 1; // unwound distance at each end of the straight spine (mm)

/* [Corners 1-4 - identical 90 degree bends] */
corner_r = 5;    // bend radius measured to the tube CENTERLINE (mm); must be > tube_d/2

/* [Pole sockets] */
hole_clearance = 0.15; // radial clearance between the round core and socket wall (mm)

/* [Pole piece dimensions] */
pad_t          = 5;    // socket depth along the core axis (mm), before the pad extends into the gap
pad_w          = 10;   // pad width and crescent nose diameter (mm)
pad_h          = pad_w;    // height, perpendicular to the frame plane at roll = 0 (mm); must be bigger than the hole
pad_roll       = 0;     // rotation about the tube axis (deg): 0 = h is perpendicular to the plane, 90 = h lies in the plane
                        //   (must be a multiple of 90 when stacking)

/* [Stacking] */
rect_count  = 3;   // rectangular assemblies stacked in Z (0 = none)

/* [Sheet cutting] */
sheet_core_t = 4.7498; // 0.187 in stock for the core and socket plate (mm)
sheet_face_t = 1.8796; // 0.074 in stock for the solid pole face (mm)
sheet_socket_extra_w = 0.6; // additional local width around the socket opening (mm)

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
hole_d = tube_d + 2*hole_clearance;
hole_r = hole_d/2;

// D and E share the spine length left after subtracting the gap.
// The corner offsets cancel, so corner_r does not change this length.
DE_len = (A_len - core_gap)/2;
pad_extension = (core_gap - ferrofluid_gap)/2;
pad_thickness = pad_t + pad_extension;

// AWG gives the bare diameter. Estimate full layers with adjacent turns
// touching and each successive layer adding one insulated wire diameter.
coil_wire_d = 0.127*pow(92, (36-coil_awg)/39) + 2*coil_enamel;
coil_available_len = A_len - 2*coil_end_margin;
coil_turns_per_layer = max(1, floor(coil_available_len/coil_wire_d));
coil_layers = ceil(coil_turns/coil_turns_per_layer);
coil_len = min(coil_turns, coil_turns_per_layer)*coil_wire_d;
coil_outer_d = tube_d + 2*coil_layers*coil_wire_d;
show_coil_preview = show_coil && $preview &&
                    (layout == "chain" || layout == "single_frame" || layout == "legacy");

// --- size of a rectangular pad as it sits in the stack (pad_roll = 90 swaps w and h) ---
pad_on_side = abs(pad_roll % 180) == 90;
stack_h = pad_on_side ? pad_w : pad_h;   // vertical size = spacing between stacked tubes

// Distance from D's / E's axis to the near surface of tube A
x_A_face = BC_len + 2*corner_r - tube_d/2;

assert(pad_style == "crescent" || pad_style == "rectangular",
       "pad_style must be crescent or rectangular");
assert(corner_r > tube_d/2,
       "corner_r must be larger than tube_d/2 (otherwise the bend folds through itself)");
assert(core_gap > 0 && core_gap < A_len,
       str("core_gap must be positive and smaller than A_len (",A_len," mm)."));
assert(ferrofluid_gap > 0 && ferrofluid_gap < core_gap,
       str("ferrofluid_gap must be positive and smaller than core_gap (",core_gap," mm)."));
assert(pad_t > 0 && pad_t <= DE_len,
       str("pad_t must be positive and fit within each D and E leg (",DE_len,
           " mm). Reduce core_gap if the legs are too short."));
assert(tube_d > 0, "tube_d must be positive.");
assert(hole_clearance >= 0, "hole_clearance must be nonnegative.");
assert(rect_count == 0 || pad_roll % 90 == 0,
       "pad_roll must be a multiple of 90 for the rectangular pads to stack flat");

echo(core_diameter_mm = tube_d, pad_socket_diameter_mm = hole_d);
echo(core_gap_mm = core_gap, gap_between_pads = ferrofluid_gap, D_E_length_mm = DE_len);
echo(pad_socket_depth_mm = pad_t, pad_thickness_mm = pad_thickness);

if (show_coil_preview) {
    assert(coil_awg >= -3 && coil_awg == floor(coil_awg), "Choose a whole AWG of -3 or higher.");
    assert(coil_turns > 0 && coil_turns == floor(coil_turns), "Choose a positive whole number of turns.");
    assert(coil_enamel >= 0 && coil_end_margin >= 0, "Coil insulation and end margin must be nonnegative.");
    assert(coil_available_len >= coil_wire_d, "Leave room for at least one turn on the spine.");
    echo(coil_wire_od_mm = coil_wire_d, coil_turns_per_layer = coil_turns_per_layer,
         coil_layers = coil_layers, coil_length_mm = coil_len, coil_outer_diameter_mm = coil_outer_d);
}

// Checks for one pole piece style (assembly() calls this for the style it draws)
module check_style(style) {
    assert(style == "crescent" || style == "rectangular",
           "the style must be crescent or rectangular");
    if (style == "crescent") {
        check_crescent();
    } else {
        assert(pad_w > hole_d && pad_h > hole_d,
               str("pad_w and pad_h must exceed the ",hole_d," mm socket diameter."));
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

// Envelope of a direct-wound coil. The bore matches the spine diameter.
module coil_envelope() {
    translate([(A_len-coil_len)/2,0,0])
        rotate([0,90,0])
            difference() {
                cylinder(h=coil_len, d=coil_outer_d);
                translate([0,0,-eps]) cylinder(h=coil_len+2*eps, d=tube_d);
            }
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
module part_A() {
    if (show_A) paint("steelblue") tube(A_len);
    if (show_coil_preview) %coil_envelope();
}
module part_B() { if (show_B) paint("seagreen")   tube(BC_len); }
module part_C() { if (show_C) paint("seagreen")   tube(BC_len); }
module part_D() { if (show_D) paint("goldenrod") tube(DE_len, join_start=false); }
module part_E() { if (show_E) paint("goldenrod") tube(DE_len, join_end=false); }

// ---- rectangular pole piece ----

// Rectangular blank starts at the pole face and extends along the core axis (+X).
module rectangular_pad_blank() {
    rotate([pad_roll, 0, 0])
        translate([0, -pad_w/2, -pad_h/2])
            cube([pad_thickness, pad_w, pad_h]);
}

// Face coordinates are transverse position and Z, with the bore at the origin.
// The nose semicircle spans the pad width. Its center and the socket
// center are one pitch apart, with the bore midway between the axial extremes.
half_w = pad_w/2;
nose_radius = half_w;
nose_z = (pitch - 2*nose_radius - joint_gap)/2;
socket_z = nose_z - pitch;
socket_r = nose_radius + joint_gap;
// Coordinates about a shared pivot, measured from the forward axis.
// At radius r >= socket_r the previous pad lies within asin(half_w/r)
// of the BACKWARD axis. The next pad lies within beta of FORWARD.
// The smallest angular separation occurs on the socket rim. At equality
// the tip meets the old straight flank if it extends down by flank_drop.
// These checks preserve that witness as the pitch or clipping changes.
tip_w = half_w-wing_clip;
beta = asin(tip_w/socket_r);
flare_end = half_w/tan(beta);
flank_drop = sqrt(socket_r*socket_r-half_w*half_w);
min_pitch = flare_end+flank_drop;
pad_contact = 180-asin(half_w/socket_r)-beta;
// A polygonal socket admits material as close as its apothem.
// For zero clip we also use the radial boundary to cap the mouth.
apothem = socket_r*cos(180/$fn);
pad_bound = 180-asin(half_w/apothem)-beta;
module report_limits() {
    echo(centerline_length_mm=pitch-joint_gap, pitch_mm=pitch,
         nose_diameter_mm=2*nose_radius, nose_center_from_bore_mm=nose_z,
         socket_mouth_mm=2*tip_w, minimum_pitch_for_proof_mm=min_pitch);
    echo(ideal_pad_contact_deg=pad_contact, mesh_pad_bound_deg=pad_bound,
         unclipped_ideal_deg=2*acos(half_w/socket_r));
    echo("Adjacent pole pieces only. Check frames and remote links separately.");
}
function turn(i) = i < len(bend_angles) ? bend_angles[i] : default_bend;

module check_crescent() {
    assert(pad_w > hole_d && half_w < x_A_face,
           str("pad_w must exceed the ",hole_d," mm socket diameter and be below ",2*x_A_face,
               " mm for spine clearance."));
    assert($fn>=8 && floor($fn)==$fn && half_w>0);
    assert(wing_clip>=0 && tip_w>0, "Clip must be in [0,pad_w/2).");
    assert(pitch>min_pitch, str("Lengthen pitch above ",min_pitch," mm or reduce wing_clip."));
    assert(-socket_z*sin(beta) > hole_r, "The wing clip reaches the round socket.");
    assert(-socket_z-hole_r > socket_r, "The crescent cutout reaches the round socket.");
    assert(hole_r <= nose_z || hole_r+max(0,-nose_z) < nose_radius*cos(180/$fn),
           "The round socket reaches the nose edge.");
    assert(pitch > socket_r);
    assert(joint_gap > 0 && socket_r*cos(180/$fn) > nose_radius,
           "Increase joint_gap or resolution.");
}

// Join the straight sides to a semicircle and scoop out the socket end.
// Both parts have the same orientation, including on return leg E.
module crescent_face() {
    nose_segments = 2*ceil($fn/4); // Include both ends and the tip of the semicircle.
    nose_arc = [for (i = [0:nose_segments])
        let (angle = 180*i/nose_segments)
        [nose_radius*cos(angle), nose_z+nose_radius*sin(angle)]];
    difference() {
        // The wing cuts radiate from the socket center, then join the parallel sides.
        polygon(concat([[0,socket_z], [half_w,socket_z+flare_end]],
                       nose_arc, [[-half_w,socket_z+flare_end]]));
        translate([0,socket_z]) circle(r=socket_r);
    }
}

// The outer and inner profiles share the four bend centers.
module sheet_core_outline(bend_radius, leg_len) {
    hull()
        for (x = [corner_r, BC_len+corner_r], y = [leg_len-A_len, leg_len])
            translate([x,y]) circle(r=bend_radius);
}

module cut_core_profile() {
    gap = ferrofluid_gap + 2*sheet_face_t;
    assert(sheet_face_t > 0 && gap < A_len, "The sheet pole faces must leave room for the core legs.");
    leg_len = (A_len-gap)/2;
    echo(sheet_core_gap_mm=gap, sheet_ferrofluid_gap_mm=ferrofluid_gap);
    difference() {
        sheet_core_outline(corner_r+tube_d/2, leg_len);
        sheet_core_outline(corner_r-tube_d/2, leg_len);
        translate([-tube_d,-gap]) square([tube_d+corner_r,gap]);
    }
}

module cut_pole_socket_profile() {
    window_h = sheet_core_t + 2*hole_clearance;
    shoulder_w = pad_w + sheet_socket_extra_w;
    shoulder_h = max(8, window_h+1.5);
    assert(sheet_core_t > 0 && shoulder_w > hole_d, "The socket plate must surround the opening.");
    echo(sheet_socket_width_mm=hole_d, sheet_socket_height_mm=window_h,
         sheet_socket_side_web_mm=(shoulder_w-hole_d)/2);
    difference() {
        union() {
            crescent_face();
            offset(r=0.5) square([shoulder_w-1,shoulder_h-1], center=true);
        }
        square([hole_d,window_h], center=true);
    }
}

module crescent_pad_blank() {
    multmatrix([[0,0,1,0],[1,0,0,0],[0,1,0,0],[0,0,0,1]])
        linear_extrude(height=pad_thickness, convexity=6) crescent_face();
}

// ---- pole pieces on D and E ----

// The socket floor is at the core tip (X = 0), with the opening toward +X.
module pole_pad(style) {
    alternate_crescent = style == "crescent" && alternate_colors &&
                         !is_undef($link_index) && $link_index%2 == 1;
    pad_color = style == "rectangular" ? "slategray" :
                alternate_crescent ? "darkcyan" : "cadetblue";
    paint(pad_color)
        difference() {
            translate([-pad_extension,0,0]) {
                if (style == "crescent") crescent_pad_blank();
                else rectangular_pad_blank();
            }
            rotate([0,90,0]) cylinder(h=pad_t+eps, d=hole_d);
        }
}

module part_padD(style) { if (show_pads) 
#pole_pad(style); }

// E's tip is at X = DE_len and its socket opens in the opposite direction.
module part_padE(style) {
    if (show_pads) translate([DE_len,0,0]) mirror([1,0,0]) pole_pad(style);
}

module part_corner() { if (show_corners) paint("indianred") corner(); }

// ---------------------------------------------------------------------
//  Assembly (walks along the centerline, turning right at every corner)
// ---------------------------------------------------------------------
module advance(len) { translate([len, 0, 0]) children(); }

module after_corner() {
    translate([corner_r, -corner_r, 0]) rotate([0, 0, -90]) children();
}

// Defaults to the pad_style dropdown.
module assembly(style = pad_style) {
    check_style(style);
    echo(pole_piece_style = style);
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

// Move the next socket center onto the current nose center, then
// turn the entire next C frame about Y through that common center.
module at_next_frame(angle) {
    translate([0,0,nose_z])
        rotate([0,angle,0])
            translate([0,0,-socket_z]) children();
}

module chain(i=0) {
    $link_index = i;
    assembly("crescent");
    if (i+1 < magnet_count) {
        a = turn(i);
        echo(joint=i+1, bend_deg=a, pad_margin_deg=pad_bound-abs(a));
        assert(abs(a)<pad_bound,
               str("Joint ",i+1," bend of ",a," deg is outside the adjacent pad limit. ",
                   "Keep its magnitude below ",pad_bound," deg for pad_w = ",pad_w,
                   " mm and wing_clip = ",wing_clip," mm."));
        if (a > 0 && pitch <= 2*(BC_len+2*corner_r)*tan(a/2)+tube_d/cos(a/2))
            echo("Check adjacent spine clearance at joint",i+1);
        at_next_frame(a) chain(i+1);
    }
}

// In face view positive Y-axis turns appear clockwise. The shared
// pivot is at the origin. Diagnostic modes bypass the chain assertion.
module face_pair(overlap=false) {
    module first() { translate([0,-nose_z]) crescent_face(); }
    module second() { rotate(-test_angle) translate([0,-socket_z]) crescent_face(); }
    if (overlap) {
        intersection() { first(); second(); }
    } else {
        color("cadetblue") first();
        color("goldenrod") second();
    }
}
if (layout!="legacy" && layout!="cut_core" && (layout!="single_frame" || pad_style=="crescent")) {
    check_crescent();
    report_limits();
}
if (layout=="pair" || layout=="pad_overlap") face_pair(layout=="pad_overlap");
else if (layout=="frame_overlap") {
    intersection() {
        assembly("crescent");
        at_next_frame(test_angle) assembly("crescent");
    }
} else if (layout == "chain") {
    assert(magnet_count >= 1 && magnet_count == floor(magnet_count));
    chain();
} else if (layout == "single_pad") {
    // Put the pole face on the build plane with the socket opening upward.
    multmatrix([[0,1,0,0],[0,0,1,0],[1,0,0,pad_extension],[0,0,0,1]])
        pole_pad("crescent");
} else if (layout == "single_frame") assembly();
else if (layout == "legacy") rect_stack();
else if (layout == "cut_core") cut_core_profile();
else if (layout == "cut_pole_face") crescent_face();
else if (layout == "cut_pole_socket") cut_pole_socket_profile();
else assert(false,"Unknown layout");
