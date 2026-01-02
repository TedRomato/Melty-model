// common.scad
// Shared modules/functions used by both top and bottom parts.

include <config.scad>

// Mirror children on X axis (creates 2 copies at ±X)
module mirror_on_x() {
    children();
    mirror([1, 0, 0]) children();
}

module mirror_on_y() {
    children();
    mirror([0, 1, 0]) children();
}

// Generic cylindrical tube (outer cylinder minus inner cylinder)
module tube(outer_radius, wall, height, center=false, eps=EPSILON) {
    inner_radius = outer_radius - wall;

    difference() {
        cylinder(h=height, r=outer_radius, center=center);
        translate([0, 0, center ? 0 : -eps])
            cylinder(h=height + (center ? 0 : 2*eps), r=inner_radius, center=center);
    }
}

// Rectangular socket with configurable wall and snug fit
// Parameters:
//   width, length, height - inner cavity dimensions (X, Y, Z)
//   socket_wall_width     - wall thickness around cavity
//   snug                  - additional fit added to inner cavity (default SNUG_FIT_OFFSET)
//   eps                   - overlap epsilon for clean boolean (default EPSILON)
module socket(width, length, height, socket_wall_width, snug=SNUG_FIT_OFFSET, eps=EPSILON) {

    inner_width = width + 2*snug;
    inner_length = length + 2*snug;

    outer_width = inner_width + 2*socket_wall_width;
    outer_length = inner_length + 2*socket_wall_width;
    outer_height = height;

    difference() {
        cube([outer_width, outer_length, outer_height], center=true);
        cube([inner_width, inner_length, height + eps], center=true);
    }
}

// Circular pattern of triangular columns
// Parameters:
//   radius       - distance from center to column base
//   tri_size     - triangle base width
//   count        - number of columns in pattern
//   height       - column height (Z direction)
//   start_angle  - rotational offset in degrees (default 0)
//   curve_offset - small X offset for polygon points to avoid artifacts (default -2*EPSILON)
module circular_triangle_columns(radius, tri_size, count, height, start_angle=0, curve_offset=-2*EPSILON) {
    angle_step = 360 / count;

    for (i = [0 : count - 1]) {
        angle = start_angle + i * angle_step;
        x = radius * cos(angle);
        y = radius * sin(angle);

        translate([x, y, 0])
            rotate([0, 0, angle])
                linear_extrude(height=height)
                    polygon(points=[
                        [ tri_size, 0],
                        [ curve_offset, -tri_size],
                        [ curve_offset,  tri_size]
                    ]);
    }
}


// Screw holes in the connector columns: through-hole + counterbore (from top).
// Used by the top piece to match the bottom connector columns.
module connector_column_screw_holes(
    z_start=0,
    wall_height=WALL_HEIGHT,
    top_shell_height=TOP_SHELL_HEIGHT,
    tube_outer_radius=BASE_RADIUS - TOP_WALL_WIDTH,
    bottom_wall_width=BOTTOM_WALL_WIDTH,
    connector_column_size=CONNECTOR_COLUMN_SIZE,
    y_offset_toward_wall=0.5,
    screw_mount_hole_radius=SCREW_MOUNT_HOLE_RADIUS,
    screw_head_radius=SCREW_HEAD_RADIUS,
    screw_head_height=SCREW_HEAD_HEIGHT,
    eps=EPSILON
) {
    inner_radius_calc = tube_outer_radius - bottom_wall_width;
    connector_y_center = inner_radius_calc - connector_column_size/2 + y_offset_toward_wall;

    for (y_sign = [-1, 1]) {
        translate([0, y_sign * connector_y_center, z_start - eps])
            cylinder(h=wall_height + 2*eps, r=screw_mount_hole_radius);

        translate([0, y_sign * connector_y_center, z_start + top_shell_height - screw_head_height])
            cylinder(h=screw_head_height + eps, r=screw_head_radius);
    }
}

// Compute the wheel-hole X center based on the squashed tube geometry.
// This keeps top/bottom aligned without duplicating math.
function wheel_hole_x_center(
    tube_outer_radius,
    tube_wall,
    squashed_region_size,
    hole_width,
    snug=SNUG_FIT_OFFSET
) =
    let(
        inner_radius = tube_outer_radius - tube_wall - snug,
        x_inner = sqrt(inner_radius * inner_radius - (squashed_region_size/2) * (squashed_region_size/2)),
        hole_x_offset = x_inner - hole_width
    )
    hole_x_offset + hole_width/2;

// Wheel cutouts through the wall (centered cube, mirrored on X)
module wheel_cutouts(
    z_center,
    cutout_height,
    tube_outer_radius,
    tube_wall,
    squashed_region_size,
    hole_width,
    hole_length
) {
    hole_x = wheel_hole_x_center(
        tube_outer_radius=tube_outer_radius,
        tube_wall=tube_wall,
        squashed_region_size=squashed_region_size,
        hole_width=hole_width
    );

    mirror_on_x() {
        translate([hole_x, 0, z_center])
            cube([hole_width, hole_length, cutout_height], center=true);
    }
}

// Backwards-compatible name (delegates to wheel_cutouts)
module wheel_wall_cutouts(
    z_center,
    wall_height,
    tube_outer_radius,
    tube_wall,
    squashed_region_size,
    hole_width,
    hole_length,
    eps=EPSILON
) {
    wheel_cutouts(
        z_center=z_center,
        cutout_height=wall_height + eps,
        tube_outer_radius=tube_outer_radius,
        tube_wall=tube_wall,
        squashed_region_size=squashed_region_size,
        hole_width=hole_width,
        hole_length=hole_length
    );
}


// Bevel ring used to reinforce the transition at a radius.
module bevel_ring(
    outer_radius,
    bevel_width=BEVEL_WIDTH,
    bevel_height=BEVEL_HEIGHT,
    eps=EPSILON
) {
    inner_radius = outer_radius - bevel_width;

    difference() {
        cylinder(r=outer_radius, h=bevel_height);
        translate([0, 0, -eps])
            cylinder(h=bevel_height + 2*eps, r1=inner_radius, r2=outer_radius);
    }
}

// LED through-hole helper
module led_through_hole(
    z_start,
    height,
    pos_x=LED_POS_X,
    pos_y=LED_POS_Y,
    radius=LED_RADIUS,
    eps=EPSILON,
    snug=SNUG_FIT_OFFSET
) {
    translate([pos_x, pos_y, z_start - eps])
        cylinder(h=height + 2*eps, r=radius + snug);
}

// LED padding tube around the LED hole
module led_padding(
    z_start,
    height=LED_PADDING_HEIGHT,
    pos_x=LED_POS_X,
    pos_y=LED_POS_Y,
    radius=LED_RADIUS,
    wall=SOCKET_WALL_WIDTH,
    eps=EPSILON,
    snug=SNUG_FIT_OFFSET
) {
    translate([pos_x, pos_y, z_start])
        tube(outer_radius=radius + wall + snug, wall=wall, height=height, center=false, eps=eps);
}
