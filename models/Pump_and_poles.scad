// File: PumpBoat.scad
// Copyright Robert L. Read, 2025
// Released under CERN Strong-reciprocal Open Hardware License

// An attempt to make the simplest ferrofluid pump I can imagine.
// The idea is place a switch electromagnent on a "boat" 
// that floats on a "sea" of ferrofluid.
// The magnet raises ferrofluid.
// When the magnet is switched off, the fluid falls
// onto a ramp which causes the fluid to flow in one direction.

// This pump will raise the fluid only about 1cm, so obviously
// it will be a low-pressure pump, with relatively low flow.
// Nonetheless, I believe it is intriguing as a pump that 
// has no moving parts.

include <tray.scad>


PB_VERSION = "0.0.5";


// Here are some major parameters:
// (all sizes in mm)
magnet_weight_g = 40; // this needs to be measured.
fluid_density_g_cm3 = 1.3; // this is just a typical value
material_density_g_cm3 = 1.05; // typical resin print density
neutral_buoyancy_volume_cm3 = magnet_weight_g/(fluid_density_g_cm3 - material_density_g_cm3);
echo(neutral_buoyancy_volume_cm3);
adjusted_buoyancy_volume_cm3 = neutral_buoyancy_volume_cm3*1.25;
boat_w = 60;

boat_y = 80;
boat_w_cm = boat_w/10;
boat_y_cm = boat_y/10;
boat_area_cm2 = boat_w_cm*boat_y_cm;
boat_h = 12;

fluid_port_r = 2; // hole for fluid
port_displacement = 2; // position of hole
magnet_diameter = 6.25+0.25;
magnet_radius = magnet_diameter/2; // radius of magnet cylinders
gap_width = 6.25; // gap in the magnet

magnet_center_height = magnet_radius;
number_of_magnets = 4;
chute_wall = 2;
ww = 2; // this is the general wall width
ramp_height = magnet_radius;
// This has to fit inside or magnet..
ramp_length_max = 18;
ramp_length = min(boat_y/2+port_displacement,ramp_length_max);
chute_inner_w = gap_width;
ramp_displacement = magnet_radius/2;
chute_height = magnet_radius*2;
chute_length = ramp_length + magnet_radius;

chimney_height = 45;
chimney_length = (ramp_length+ww*2);

boat_disp_x = boat_w/2 - chimney_length ;

barb_radius = 2.5;
barb_height = 6;
number_of_barbs = 4;
total_barb_length = barb_height * number_of_barbs;
barb_depth = 2;
barb_outer_radius = barb_radius + barb_depth;

$fn = 60;

USE_CHAMBER=0;

USE_VERTICAL_KNIFE = 0;
USE_HORIZONTAL_KNIFE = 0;
USE_LID = 0;
SHOW_PUMP = 1;
SHOW_INLET_TRAY = 1;
SHOW_OUTLET_TRAY = 0;

boat_lip_wall = ww;
boat_lip_height = 2*barb_depth + 1;
boat_lip_outlet_overlap = 0.6;
boat_lip_outlet_flow_w = (gap_width - ww)-1;
boat_lip_outlet_cut_w = max(
    boat_lip_outlet_flow_w,
    gap_width - 2*boat_lip_outlet_overlap
);
// inlet_port_x = 0;
inlet_port_x = -gap_width;
inlet_barb_floor_clearance = 3;
inlet_port_z = -boat_h + inlet_barb_floor_clearance + barb_outer_radius;
inlet_channel_inner_y = 0;
inlet_channel_outer_y = boat_y/2 + barb_depth;
inlet_channel_length = inlet_channel_outer_y - inlet_channel_inner_y;
inlet_channel_center_y = (inlet_channel_inner_y + inlet_channel_outer_y)/2;
inlet_barb_base_y = boat_y/2;

chamber_volume_mm3 = 231000;
safety_factor = 1.5;
chamber_radius_mm = 50;
chamber_height_mm = chamber_volume_mm3*safety_factor/(PI*chamber_radius_mm^2);
chamber_wall_mm = 2;

funnelWidth = 2; //2 or 3 times 6.35 mm, or 1/2 inch
funnelHeight = 0.5;
funnelThickness=0.2;
funnelOutletThickness=0.5;
extrudeHeight = 2;

module barb(radius, height, barb_depth) {
    rotate_extrude()
    polygon(points=[
        [radius, 0.0],
        [radius + barb_depth, height],
        [radius, height],
        [radius + barb_depth, 2*height],
        [radius, 2*height],
        [radius + barb_depth, 3*height],
        [radius, 3*height],
        [radius + barb_depth, 4*height],
        [radius-0.5, 4*height], // Inner wall
        [radius-0.5, 0]
    ]);  
}

module barb1(radius, height, barb_depth) {
    rotate_extrude()
    polygon(points=[
        [radius, 0.0],
        [radius + barb_depth, height],
        [radius, height],
        [radius + barb_depth, 2*height],
        [radius, 2*height],
        [radius + barb_depth, 3*height],
        [radius, 3*height],
        [radius + barb_depth, 4*height],
        [radius-0.5, 3.3*height], // Inner wall
        [radius-0.5, 0]
    ]);  
}

module boat_lip() {
    difference() {
        translate([0, 0, boat_lip_height/2])
        cube([boat_w, boat_y, boat_lip_height], center = true);

        translate([0, 0, boat_lip_height/2])
        cube(
            [
                boat_w - 2*boat_lip_wall,
                boat_y - 2*boat_lip_wall,
                boat_lip_height + 1
            ],
            center = true
        );
    }
}

module boat_lip_outlet_cut() {
    translate([boat_w/2 - boat_lip_wall/2, 0, boat_lip_height/2])
    cube(
        [
            boat_lip_wall*4,
            boat_lip_outlet_cut_w,
            boat_lip_height + 0.1
        ],
        center = true
    );
}

module boat() {

    difference() {
        translate([-boat_disp_x,0,0])
        difference() {
            union() {
                translate([0,0,-boat_h/2])
                cube([boat_w, boat_y, boat_h], center = true);

                boat_lip();
            }
            translate([-gap_width,0,0])   
            boat_lip_outlet_cut();
        }
            // now remove a sphere fluid reservoir

        reservoir_h = 4.5;
        sphere_mm = 3.3;
        translate([-gap_width,0,0])
        union() {
            translate([0,0,-reservoir_h/2])
            cylinder(h = reservoir_h, r = sphere_mm, center=true);
        
            translate([0,0,-sphere_mm])
            sphere(r = sphere_mm);
        }
    }
}

module chute() {
    h = chute_height;
    l = chute_length;
    w = chute_inner_w+chute_wall*2;
    echo("chute_inner_w");
    echo(chute_inner_w);
    color("red")
    translate([l/2+-magnet_radius+-port_displacement,0,h/2])
    difference() {
        cube([l,w,h],center=true);
        translate([chute_wall,0,0])
        cube([l,chute_inner_w,h+1],center=true);
        translate([-l/2+chute_wall+magnet_radius,0,0])
        rotate([90,0,0])
        cylinder(h=w*10,r = magnet_radius,center=true);
        translate([-l/2+chute_wall+magnet_radius,0,h/2])
        cube([magnet_radius*2,w+1,h],center=true);
    }
}

module old_ramp() {
    color("blue")
    translate([-ramp_displacement,0,0]) {
    rotate([90,0,0])
        linear_extrude(height=chute_inner_w,center=true)
        polygon(points = [[port_displacement,0],[0,ramp_height],[ramp_length,0]]);
    }
}
/* 
In this new model, the outlet ramp consists of three sections: a 1) "wall" that is strongly in the magnet field separating 
the inlet from outlet,
    2) ramp section designed to keep the fluid away from the 
permanent locking magnet and 
    3) a weaker slope to drive the fluid away from the magnets when they are turned off, so they won't suck the fluid back from the outlet.
    This has dimensions:
    magnet_fraction = A fraction of the magnet radius, an adjustable parameter
    ramp_height = a height, likely the expected height of the highest magnet
    lock_avoidance_height = height high enough to get the fluid away form the permanent lock
    lock_avoidance_width = the horizontal displacement used to 
    avoid the magnet, and give thickness to the higher parts
    transport_ramp_height = height of gentle_ramp
    
    
    This can be defined with 5 points as polygon:
    Ax = the origin - magnet_fraction
    Ay = 0
    Bx = Ax
    By = ramp_height
    Cx = lock_avoidance_width
    Cy = lock_avoidance_height
    Dx = Transport_ramp_width
    Dy = transport_ramp_height
    Ex = ramp_width outlet
    
    
*/
module ramp() {
    magnet_fraction = magnet_radius*0.75;
    echo("magnet_fraction");
    echo(magnet_fraction);
    ramp_height = number_of_magnets*(magnet_radius*2) -magnet_radius;
    echo("ramp_height");
    echo(ramp_height);
    Am = [ magnet_fraction,0 ];
    A = [0,magnet_fraction/2];
    B = [A[0],ramp_height];
    w = 1;
    Bp = [w,ramp_height];
    lock_avoidance_height = magnet_radius*2+1;
    lock_avoidance_width = magnet_radius/2; 
    C = [lock_avoidance_width,lock_avoidance_height];
    transport_ramp_width = C[0]+magnet_radius*(1/4);
    transport_ramp_height = C[1]/3;
    D = [transport_ramp_width,transport_ramp_height];
    E = [ramp_length/2,0];
  
    color("white")
    translate([1+-(ramp_displacement),0,-1]) 
    rotate([90,0,0])
    linear_extrude(height=chute_inner_w,center=true)
    offset(r=0.1) {
        polygon(points = [Am,A,B,Bp,C,D,E]);
    }
}

module diode_ramp() {
}

module inlet_channel_cut() {
    translate([inlet_port_x, inlet_channel_center_y, inlet_port_z])
    rotate([90,0,0])
    cylinder(h = inlet_channel_length, r = fluid_port_r, center = true);
}

module inlet_barb() {
    translate([inlet_port_x, inlet_barb_base_y + total_barb_length, inlet_port_z])
    rotate([90,0,0])
    barb(barb_radius , barb_height, barb_depth);
}

module pump() {
    difference(){
        boat();
        inlet_channel_cut();
    }
//    chute();
//    ramp();
}


module magnet_holders(){
    //when looking from +x, top right
    color("green")
    translate([-(magnet_radius+chute_wall), gap_width/2, 0])
    cube([chute_wall, chute_wall, chimney_height]);
    
    //top left
    color("green")
    translate([-(magnet_radius+chute_wall), -(gap_width/2+chute_wall), 0])
    cube([chute_wall, chute_wall, chimney_height]);
    
    //bottom left
    color("green")
    translate([+(magnet_radius), -(gap_width/2+chute_wall), 0])
    cube([chute_wall, chute_wall, chimney_height]);
    
    //bottom right
    color("green")
    translate([+(magnet_radius), (gap_width/2), 0])
    cube([chute_wall, chute_wall, chimney_height]);
}

    
// 
module outlet_ramp(gap, d, ww = 2) {
    color("orange");
    gap_adjustment = 2;

    translate([chimney_length/2-(magnet_radius+chute_wall), 0, chimney_height/2 ])
    difference() {
        cube([chimney_length, gap, chimney_height], center = true);
        // cut away inner part of chimney
        cube([chimney_length-ww*2, (gap - ww)-1, chimney_height + 1], center = true);
        // now cut away a port for so the flow can reach the outlet.
        translate([chimney_length/2,0,-chimney_height/2+barb_depth])
        rotate([0,90,0])       
        cylinder(h=barb_depth*3,r1=barb_radius*0.8,r2= barb_radius*0.8,center = true);
   }
     
     // lid 
    if (USE_LID) {
        translate([0,0,chimney_height +  ww/2])
        difference() {
            cube([d + 2*ww, gap, ww], center = true);
            cylinder(chimney_height,r=ww/3,center=true); 
        }
    }
}

module chamber(gap, d, ww = 2){
    chamber_side = chimney_length/2-(magnet_radius+chute_wall);

    difference(){
        translate([chamber_side,0,chimney_height])
            cylinder(chamber_height_mm,r=chamber_radius_mm);
            
        translate([chamber_side,0,chimney_height+chamber_wall_mm])    
            cylinder(chamber_height_mm-2*chamber_wall_mm,r=chamber_radius_mm-chamber_wall_mm);
        
    translate([chamber_side, 0, chimney_height])
        cube([chimney_length-ww*2, (gap - ww)-1, 2*chamber_wall_mm], center = true);
  }
}

module outlet_barb() {
    /* Outlet */
    translate([7+magnet_diameter,0,0])
    rotate([90,0,-90])
    translate([0,2,ww*2-(total_barb_length+ramp_length)]) 
    barb(barb_radius , barb_height, barb_depth);
}

/* module outlet_barb_core() {
    translate([7+magnet_diameter,0,0])
    rotate([90,0,-90])
    translate([0,2,ww*2-(total_barb_length+ramp_length)]) 
    cylinder(h = barb_height*4,r = barb_radius);
}*/

module outlet_barb_core() {
    translate([7+magnet_diameter,0,0])
    rotate([90,0,-90])
    translate([0,2,ww*2-(total_barb_length+ramp_length)])
    translate([0,0,-0.1])
    cylinder(
        h = barb_height*4 + 0.2,
        r = barb_radius
    );
}

module outlet_fill() {
    h = ramp_length+barb_height*2+3.5;
    translate([h/2+magnet_diameter-3,0,barb_radius-0.5])
    difference() {
        rotate([0,90,0])
        cylinder(h = h,r = barb_radius,center = true); 
        translate([0,0,-51])
        cube([h*2,100,100],center=true);
        translate([-h/2+3,0,-1])
        rotate([0,90,0])
        cylinder(h = magnet_diameter,r1 = barb_radius*2, r2 = 0,center = true); 
    }
    A = [0,0];
    B = [ramp_length/2+0.5,0];
    C = [ramp_length/2+0.5,barb_radius];
    translate([ramp_length/3-0.8,0,barb_radius*1.75])
    rotate([90,0,0])
    linear_extrude(height = magnet_diameter,center=true)
    polygon(points = [A,B,C]);
}

module shearX_Z(s) {
    multmatrix([
        [1, 0, s, 0],
        [0, 1, 0, 0],
        [0, 0, 1, 0]
    ])
    children();
}

module funnelCupFrame(w,h,t,e){
    translate([0,0,e/2])
    linear_extrude(height = e,convexity = 3, 
            scale=3,
            center=true)
    difference() {
        square([w,w],center=true);
        offset(delta = -t) square([w,w],center=true);
    }
}

module funnelOutlet (w,t){
    translate([-w/2,0,0])
    rotate([-90,0,0])
    translate([0,0,-w/2])
    rotate_extrude(angle=90, convexity=10,$fn=100) 
    difference() {
        square([w,w]);
        offset(delta = -t) square([w,w]);
    }
    
}
// TODO: Change to a cone
module outletPipe(funnelWidth,funnelThickness,length,outlet_radius){
    w = funnelWidth;
    t = funnelThickness;
    e = length;
    or = outlet_radius;

    outlet_radius = or;
    translate([-w/2,0,-w/2])
    
//    rotate([0,-90,0]) 
//    linear_extrude(height = e, scale = 0.5)
//    difference() {
//        square([w,w],center=true);
//        offset(delta = -t) square([w,w],center=true);
//    }
    
        
        rotate([0,-90,0])
transition(L=e,
                  square_outer=funnelWidth,
                  square_inner=funnelWidth-funnelThickness,
                  round_outer=or/2+funnelThickness,
                  round_inner=or/2);
}

module transition(L=40,
                  square_outer=30,
                  square_inner=26,
                  round_outer=30,
                  round_inner=26) {

    difference() {

        // outer surface
        hull() {
            linear_extrude(0.01)
                square([square_outer, square_outer], center=true);

            translate([0,0,L])
                cylinder(h=0.01, d=round_outer, $fn=64);
        }

        // inner passage
        translate([0,0,-0.1])
        hull() {
            linear_extrude(0.01)
                square([square_inner, square_inner], center=true);

            translate([0,0,L])
                cylinder(h=0.3, d=round_inner, $fn=64);
        }
    }
}

module funnel() {
    translate([-magnet_diameter, 0, 0])
        scale([3,3,3])
        union() {
            translate([-0.08,0,-0.1])
            shearX_Z(1.2)
            funnelCupFrame(w=funnelWidth,h=     funnelHeight,t=      funnelThickness, e= extrudeHeight);

        funnelOutlet(w=funnelWidth, t=funnelThickness);

        translate([0,0,0.15])
        outletPipe(funnelWidth=funnelWidth, funnelThickness=funnelOutletThickness, length= 1.6,barb_radius);   
        
    }
}

module complete_funnel(){
    rotate([0, 0, 180])
    translate([-magnet_radius, 0, -inlet_port_z])
        funnel();   
}

module completePump() {
    difference() {
        union() {
            pump();
            if (USE_CHAMBER) {
                chamber(gap_width,magnet_diameter);
            }

            //outlet_ramp(gap_width,magnet_diameter);
            //magnet_holders();
            /*dx: -7.61078  dy: -4.44922  dz: 0*/
            /* Inlet */
            /* TODO: This needs to be made a module, and 
            all the magic numbers removed */
            inlet_barb();
          //  outlet_barb();
        //    outlet_fill();
            //translate([10,0,0])
          //  complete_funnel();
        }
       // translate([-7.6,0,0])
      //  outlet_barb_core();
    }
}
module outlet_tray() {
    // This should center us
    x = 40;
    y = 40;
    z = 9;
    translate([-x/2,-y/2,-z/2])
    tray([x,y,z], thickness=2, bottom_thickness=2);
}

module inlet_tray() {
    x = 40;
    y = 60;
    z = 30;
    translate([-x/2,-y/2,-barb_outer_radius*2-1])
    difference() {
        tray([x,y,z], thickness=2, bottom_thickness=2);
        //now cut a part away so that the hole in the barb is not obstruced.
        translate([(x+-barb_outer_radius*2)/2,-3,3])
        cube([barb_outer_radius*2,10,barb_outer_radius*2]);
    }
}

if (SHOW_OUTLET_TRAY) {
    translate([43,0,-8])
    outlet_tray();
}
if (SHOW_INLET_TRAY) {
    translate([-gap_width,(boat_y+60)/2 + -0.5,-2])
    inlet_tray();
}



if (SHOW_PUMP) {
    if (USE_VERTICAL_KNIFE) {
        difference() {
            completePump();
            translate([0,-100,0])
            cube([200,200,200],center=true);
        }
    } else if (USE_HORIZONTAL_KNIFE) {
        difference() {
            completePump();
            translate([0,0,95])
            cube([200,200,200],center=true);
        }
    } else {
        completePump();
    }
}



// completePump();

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
eps = 0.01;       // tiny overlap at joints so the union is watertight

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
module full() {
    rect_stack();
    curved_ring();
}

// =====================================================================
//  Outlet tube and measuring reservoir
//  The fluid travels up the open slot between the pole pieces, over the
//  arch, down the outlet tube and into the reservoir.
// =====================================================================

/* [Outlet tube] */
show_outlet = true;   // outlet tube and its reservoir
outlet_wall = 1.5;    // wall thickness (mm)
outlet_gap  = 3;      // air gap between the tube's bottom end and the reservoir rim (mm)

/* [Outlet reservoir - same outside size as the inlet tray] */
res_w       = 40;     // outside size in X (mm)
res_l       = 60;     // outside size in Y (mm)
res_h       = 30;     // outside height (mm)
res_wall    = 2;      // wall and floor thickness (mm)
res_mark_ml = 5;      // volume between tick marks (mL); every second tick is numbered

// The tube has the outline of the two rectangular pads plus the slot between them
outlet_w = stack_w;                  // across the slot's width
outlet_d = gap_DE + 2*pad_t;         // pad + slot + pad
// Under the open end of the arch, so it mirrors the rectangular stack about the ring center
outlet_x        = ring_x - curve_r_mid;
outlet_top_z    = pad_h/2 + ring_z;                // end face of the last curved piece
outlet_bottom_z = -boat_h + res_h + outlet_gap;    // just above the reservoir rim
outlet_len      = outlet_top_z - outlet_bottom_z;
// Only a half ring ends pointing straight down
outlet_fits = curve_count * 2 == curve_pieces && outlet_len > 0;

res_in_w        = res_w - 2*res_wall;
res_in_l        = res_l - 2*res_wall;
res_area        = res_in_w * res_in_l;             // mm^2
res_capacity_ml = res_area * (res_h - res_wall) / 1000;

module outlet_tube() {
    color("orangered")
        translate([outlet_x, 0, outlet_bottom_z])
            difference() {
                translate([-outlet_w/2, -outlet_d/2, 0])
                    cube([outlet_w, outlet_d, outlet_len]);
                translate([-outlet_w + outlet_wall, -outlet_d/2 + outlet_wall, -1])
                    cube([2 * outlet_w, outlet_d - 2*outlet_wall, outlet_len + 2]);
            }
}

// Raised ticks and numbers on the inside of the far (+Y) wall.
// Heights are measured from the reservoir floor.
module volume_marks() {
    face_y = res_in_l/2;
    for (i = [1 : 1 : floor(res_capacity_ml / res_mark_ml)]) {
        ml       = i * res_mark_ml;
        z        = res_wall + ml * 1000 / res_area;
        numbered = i % 2 == 0;
        translate([-12, face_y - 0.6, z - 0.25])
            cube([numbered ? 12 : 6, 0.65, 0.5]);
        if (numbered)
            translate([2, face_y + 0.05, z])
                rotate([90, 0, 0])
                    linear_extrude(0.65)
                        text(str(ml), size = 3, valign = "center");
    }
}

// Open reservoir, standing on the same level as the bottom of the boat.
// It is a separate part: slide it out to read or weigh it.
module outlet_reservoir() {
    assert(outlet_w <= res_in_w && outlet_d <= res_in_l,
           "the reservoir is smaller than the outlet tube: increase res_w or res_l");
    translate([outlet_x, 0, -boat_h]) {
        color("mediumpurple")
            difference() {
                translate([-res_w/2, -res_l/2, 0])
                    cube([res_w, res_l, res_h]);
                translate([-res_in_w/2, -res_in_l/2, res_wall])
                    cube([res_in_w, res_in_l, res_h]);
            }
        color("white") volume_marks();
    }
}

// =====================================================================
//  Placement of the tube frame, pole pieces, outlet tube and reservoir
//
//  Everything from the C-shaped frame onward is built around the origin with
//  the arch and outlet reaching out along -X. This section turns that whole
//  group about the vertical (Z) axis through the origin. The pump boat and
//  the inlet tray are not turned.
// =====================================================================

/* [Placement of the tube frame, pole pieces, outlet tube and reservoir] */
frame_rotate_deg = 90;   // turn about Z in degrees; positive = counterclockwise seen from above
                         //   90 = outlet and reservoir on the -Y side, across from the inlet tube
                         //   0 = the old layout (outlet on -X);  -90 = outlet on the inlet (+Y) side

// Footprint of the reservoir seen from above, after the turn (used for the overlap note)
res_turned = [ for (sx = [-1, 1], sy = [-1, 1])
                 let (cx = outlet_x + sx*res_w/2, cy = sy*res_l/2)
                 [ cx*cos(frame_rotate_deg) - cy*sin(frame_rotate_deg),
                   cx*sin(frame_rotate_deg) + cy*cos(frame_rotate_deg) ] ];
res_x_min = min([ for (c = res_turned) c[0] ]);
res_x_max = max([ for (c = res_turned) c[0] ]);
res_y_min = min([ for (c = res_turned) c[1] ]);
res_y_max = max([ for (c = res_turned) c[1] ]);
// Boat footprint seen from above (the boat is centered at x = -boat_disp_x, y = 0)
res_overlaps_boat = res_x_max > -boat_disp_x - boat_w/2 + 0.01 &&
                    res_x_min < -boat_disp_x + boat_w/2 - 0.01 &&
                    res_y_max > -boat_y/2 + 0.01 &&
                    res_y_min <  boat_y/2 - 0.01;

module frame_system() {
    translate([0, (A_len - 2 * DE_len), pad_h / 4])
        full();
    if (show_outlet && outlet_fits) {
        outlet_tube();
        outlet_reservoir();
    }
}

if (show_outlet && outlet_fits) {
    echo(reservoir_capacity_ml = res_capacity_ml);
    if (res_overlaps_boat)
        echo("NOTE: the outlet reservoir overlaps the boat with these settings.");
}
if (show_outlet && !outlet_fits)
    echo("NOTE: the outlet needs a half ring (curve_count = curve_pieces / 2) on a tall enough stack, so it is not drawn.");

rotate([0, 0, frame_rotate_deg])
    frame_system();