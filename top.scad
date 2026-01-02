// top.scad

include <config.scad>
use <common.scad>

module weapon_mounts(
    outer_radius=BASE_RADIUS,
    wall_height=WALL_HEIGHT,
    weapon_width=WEAPON_WIDTH,
    weapon_length=WEAPON_LENGTH,
    wall_thickness=TOP_WALL_WIDTH
) {
    for (y_sign = [-1, 1])
        translate([0, y_sign * (outer_radius + weapon_length/2  - wall_thickness + EPSILON), -wall_height/2])
            cube([weapon_width, weapon_length, wall_height], center=true);
}

// Cylindrical columns extending down from the top piece.
// This is used by the top to create battery alignment/support columns.
module alignment_columns(
    wall_height=WALL_HEIGHT,
    battery_height=BATTERY_HEIGHT,
    gyro_height=GYRO_HEIGHT,
    battery_length=BATTERY_LENGTH,
    support_column_radius=SUPPORT_COLUMN_RADIUS
) {
    column_height = wall_height - battery_height - gyro_height;
    y_offset = battery_length / 6;

    for (y_sign = [-1, 1])
        translate([0, y_sign * y_offset, -column_height])
            cylinder(h=column_height, r=support_column_radius);
}

// Support columns for electronics (ESP, motor drivers, regulator)
module electronics_support_columns() {
    // Motor driver support columns (mirrored on X axis)
    motor_driver_column_height = WALL_HEIGHT - MOTOR_DRIVER_HEIGHT;
    for (x_sign = [-1, 1])
        translate([x_sign * MOTOR_DRIVER_POS_X, MOTOR_DRIVER_POS_Y, -motor_driver_column_height])
            cylinder(h=motor_driver_column_height, r=SUPPORT_COLUMN_RADIUS);
    
    // ESP support column
    // esp_column_height = WALL_HEIGHT - ESP_HEIGHT;
    // translate([ESP_POS_X, ESP_POS_Y, -esp_column_height])
    //     cylinder(h=esp_column_height, r=SUPPORT_COLUMN_RADIUS);
    
    // Regulator support column
    // regulator_column_height = WALL_HEIGHT - REGULATOR_HEIGHT;
    // translate([REGULATOR_POS_X, REGULATOR_POS_Y, -regulator_column_height])
    //     cylinder(h=regulator_column_height, r=SUPPORT_COLUMN_RADIUS);
}

module top() {
    top_z = BOTTOM_SHELL_HEIGHT + WALL_HEIGHT;
    outer_radius = BASE_RADIUS;
    tube_outer_radius = BASE_RADIUS - TOP_WALL_WIDTH;
    
    translate([0, 0, top_z]) {
        difference() {
            union() {
                // Top shell
                cylinder(h=TOP_SHELL_HEIGHT, r=outer_radius);
                
                // Wall extending down
                translate([0, 0, -WALL_HEIGHT])
                    tube(outer_radius=outer_radius, wall=TOP_WALL_WIDTH, height=WALL_HEIGHT, eps=EPSILON);
                                
                // Weapon mounts on outer wall (both sides)
                weapon_mounts(outer_radius=outer_radius, wall_height=WALL_HEIGHT);
            }
            
            // Subtract triangular columns from bottom
            
            radius = BASE_RADIUS - TOP_WALL_WIDTH - EPSILON;
            translate([0, 0, -WALL_HEIGHT - EPSILON])
                circular_triangle_columns(
                    radius = radius,
                    tri_size = OUTER_TRI_COLUMN_SIZE,
                    count = OUTER_TRI_COLUMN_COUNT,
                    height = WALL_HEIGHT,
                    start_angle = 22.5
                );
            
            // LED through hole
            led_through_hole(z_start=0, height=WALL_HEIGHT);

            // Switch access hole (through top shell only)
            translate([SWITCH_POS_X, SWITCH_POS_Y, -EPSILON])
                cylinder(h=TOP_SHELL_HEIGHT + 2*EPSILON, r=SWITCH_HOLE_RADIUS);

            // Screw holes in connector columns (on bottom piece)
            connector_column_screw_holes(
                z_start = 0,
                wall_height = WALL_HEIGHT,
                top_shell_height = TOP_SHELL_HEIGHT,
                tube_outer_radius = tube_outer_radius,
                bottom_wall_width = BOTTOM_WALL_WIDTH,
                connector_column_size = CONNECTOR_COLUMN_SIZE,
                y_offset_toward_wall = 0.5,
                screw_mount_hole_radius = SCREW_MOUNT_HOLE_RADIUS,
                screw_head_radius = SCREW_HEAD_RADIUS,
                screw_head_height = SCREW_HEAD_HEIGHT,
                eps = EPSILON
            );
            
            // Wheel cutout holes
            wheel_cutouts(
                z_center = 0,
                cutout_height = WALL_HEIGHT + EPSILON,
                tube_outer_radius = tube_outer_radius,
                tube_wall = BOTTOM_WALL_WIDTH,
                squashed_region_size = SQUASHED_REGION_SIZE,
                hole_width = WHEEL_HOLE_WIDTH,
                hole_length = WHEEL_HOLE_LENGTH
            );
        }

        // alignment_columns();
        electronics_support_columns();
        
        // LED padding tube
        led_padding(z_start=-(LED_PADDING_HEIGHT-TOP_SHELL_HEIGHT), height=LED_PADDING_HEIGHT-TOP_SHELL_HEIGHT);
    }
}
top();
