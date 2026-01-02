// bottom_shell.scad
// Bottom structural shell (outer geometry + structural features)

include <config.scad>
use <common.scad>

// Motor mount holes: center shaft + 4 screw holes
module motor_mount_holes(
    hole_depth,
    axis_hole_radius=AXIS_MOUNT_HOLE_RADIUS,
    screw_hole_radius=SCREW_MOUNT_HOLE_RADIUS,
    close_distance=CLOSE_MOUNT_HOLE_DISTANCE,
    far_distance=FAR_MOUNT_HOLE_DISTANCE
) {
    cylinder(h=hole_depth, r=axis_hole_radius, center=true);

    positions = [
        [0,  close_distance],
        [0, -close_distance],
        [ far_distance, 0],
        [-far_distance, 0]
    ];

    for (p = positions) {
        translate([p[0], p[1], 0])
            cylinder(h=hole_depth, r=screw_hole_radius, center=true);
    }
}

// Create a vertical tube with symmetric cutouts along X axis filled with boxes
module squashed_tube(
    outer_radius,
    wall,
    height,
    cutout_size,
    bevel_width=BEVEL_WIDTH,
    bevel_height=BEVEL_HEIGHT,
    eps=EPSILON
) {
    inner_radius = outer_radius - wall;

    x_outer = sqrt(outer_radius * outer_radius - (cutout_size/2) * (cutout_size/2));
    x_inner = sqrt(inner_radius * inner_radius - (cutout_size/2) * (cutout_size/2));

    box_width = x_outer - x_inner;
    cutout_width = outer_radius - x_inner + 2*bevel_width;

    union() {
        difference() {
            union() {
                difference() {
                    tube(outer_radius=outer_radius, wall=wall, height=height, center=false, eps=eps);
                }
                bevel_ring(outer_radius=inner_radius, bevel_width=bevel_width, bevel_height=bevel_height, eps=eps);
            }

            mirror_on_x() {
                translate([x_outer - 2*bevel_width, -cutout_size/2, -eps])
                    cube([cutout_width, cutout_size, height + 2*eps]);
            }
        }

        mirror_on_x() {
            translate([x_inner, -cutout_size/2, 0])
                cube([box_width, cutout_size, height]);
        }
    }
}

// Connector columns with square base on Y axis
module connector_columns(
    tube_outer_radius,
    tube_wall,
    connector_column_size,
    column_height
) {
    inner_radius = tube_outer_radius - tube_wall;

    for (y_sign = [-1, 1])
        translate([0, y_sign * (inner_radius - connector_column_size/2), column_height/2])
            cube([connector_column_size, connector_column_size, column_height], center=true);
}

// Triangular gussets on both ±X sides of each connector column to blend with wall
module connector_column_gussets(
    tube_outer_radius,
    tube_wall,
    connector_column_size,
    column_height,
    gusset_offset=0.2
) {
    inner_radius = tube_outer_radius - tube_wall;
    y_pos = inner_radius - connector_column_size;

    for (y_sign = [-1, 1]) {
        y_base = y_sign * y_pos;

        translate([0, y_base, 0])
            linear_extrude(height=column_height)
                polygon(points=[
                    [ connector_column_size/2, 0],
                    [ connector_column_size*2, y_sign * (connector_column_size - gusset_offset)],
                    [ connector_column_size/2, y_sign * connector_column_size]
                ]);

        translate([0, y_base, 0])
            linear_extrude(height=column_height)
                polygon(points=[
                    [-connector_column_size/2, 0],
                    [-connector_column_size*2, y_sign * (connector_column_size - gusset_offset)],
                    [-connector_column_size/2, y_sign * connector_column_size]
                ]);
    }
}

// Cylindrical holes at the top of connector columns
module connector_column_holes(
    tube_outer_radius,
    tube_wall,
    connector_column_size,
    column_height,
    hole_height=CONNECTOR_HOLE_HEIGHT,
    hole_radius=CONNECTOR_HOLE_RADIUS,
    y_offset_toward_wall=0.5,
    eps=EPSILON
) {
    inner_radius = tube_outer_radius - tube_wall;
    hole_center_z = column_height - hole_height/2;

    for (y_sign = [-1, 1])
        translate([0, y_sign * (inner_radius + y_offset_toward_wall - connector_column_size/2), hole_center_z + eps])
            cylinder(h=hole_height, r=hole_radius, center=true);
}

// Side motor mounts on flattened tube faces
module side_motor_mounts(
    base_radius,
    top_wall_width,
    bottom_wall_width,
    bottom_shell_height,
    wall_height,
    side_hole_depth=10,
    eps=EPSILON
) {
    side_x = base_radius - top_wall_width - bottom_wall_width - eps;
    side_z = bottom_shell_height + wall_height/2;

    translate([side_x, 0, side_z])
        rotate([45, 0, 0])
            rotate([0, 90, 0])
                motor_mount_holes(hole_depth=side_hole_depth);

    translate([-side_x, 0, side_z])
        rotate([-45, 0, 0])
            rotate([0, 90, 0])
                motor_mount_holes(hole_depth=side_hole_depth);
}
