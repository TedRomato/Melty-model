// bottom_insides.scad
// Bottom interior features (sockets, mounts)

include <config.scad>
use <common.scad>

// Gyroscope socket features: mount columns and support triangles.
module gyro_socket(
    bottom_shell_height=BOTTOM_SHELL_HEIGHT,
    battery_width=BATTERY_WIDTH,
    battery_length=BATTERY_LENGTH,
    battery_height=BATTERY_HEIGHT,
    gyro_height=GYRO_HEIGHT,
    gyro_length=GYRO_LENGTH,
    gyro_mount_distance=GYRO_MOUNT_DISTANCE,
    gyro_mount_center_offset=GYRO_MOUNT_CENTER_OFFSET,
    gyro_mount_radius=GYRO_MOUNT_RADIUS,
    columns_offset_y=COLUMNS_OFFSET_Y,
    socket_wall_width=SOCKET_WALL_WIDTH,
    snug_fit_offset=SNUG_FIT_OFFSET,
    eps=EPSILON
) {
    wall_thickness = socket_wall_width;
    wall_height = gyro_height;
    wall_offset_y = (gyro_length/2) + snug_fit_offset + wall_thickness/2;
    wall_z = bottom_shell_height + wall_height/2;

    gyro_mount_offset_y = gyro_mount_distance / 2;
    for (y_sign = [-1, 1])
        translate([gyro_mount_center_offset, y_sign * gyro_mount_offset_y + columns_offset_y, wall_z])
            cylinder(h=gyro_height, r=gyro_mount_radius, center=true);

    // Support triangle at positive Y wall where pads are
    MAGIC_NUMBER = 5;
    translate([0, battery_length/2 + snug_fit_offset + wall_thickness - EPSILON, bottom_shell_height])
        rotate([90, 0, 90])
            linear_extrude(height=wall_thickness, center=true)
                polygon(points=[
                    [0, 0],
                    [MAGIC_NUMBER, 0],
                    [0, battery_height + gyro_height]
                ]);

    mirror_on_y()
        translate([-battery_width/2 - snug_fit_offset - wall_thickness - eps, gyro_length/2 + (battery_length + wall_thickness - gyro_length)/4, bottom_shell_height])
            rotate([90, 0, 180])
                linear_extrude(height=wall_thickness, center=true)
                    polygon(points=[
                        [0, 0],
                        [MAGIC_NUMBER, 0],
                        [0, battery_height + gyro_height]
                    ]);
}

// Battery socket assembly with pad, walls, and mount holes
module battery_socket_assembly(
    bottom_shell_height=BOTTOM_SHELL_HEIGHT,
    battery_width=BATTERY_WIDTH,
    battery_length=BATTERY_LENGTH,
    battery_height=BATTERY_HEIGHT,
    gyro_height=GYRO_HEIGHT,
    gyro_length=GYRO_LENGTH,
    gyro_mount_distance=GYRO_MOUNT_DISTANCE,
    gyro_mount_center_offset=GYRO_MOUNT_CENTER_OFFSET,
    gyro_mount_radius=GYRO_MOUNT_RADIUS,
    columns_offset_y=COLUMNS_OFFSET_Y,
    socket_wall_width=SOCKET_WALL_WIDTH,
    snug_fit_offset=SNUG_FIT_OFFSET,
    battery_bottom_support_y_offset=BATTERY_BOTTOM_SUPPORT_Y_OFFSET,
    eps=EPSILON,

) {
    total_battery_height = battery_height + gyro_height;
    wall_thickness = socket_wall_width;
    
    difference() {
        union() {
            translate([0, 0, bottom_shell_height + total_battery_height/2])
                socket(
                    width = battery_width,
                    length = battery_length,
                    height = total_battery_height,
                    socket_wall_width = socket_wall_width,
                    snug = snug_fit_offset
                );

            gyro_socket(
                bottom_shell_height=bottom_shell_height,
                battery_width=battery_width,
                battery_length=battery_length,
                battery_height=battery_height,
                gyro_height=gyro_height,
                gyro_length=gyro_length,
                gyro_mount_distance=gyro_mount_distance,
                gyro_mount_center_offset=gyro_mount_center_offset,
                gyro_mount_radius=gyro_mount_radius,
                columns_offset_y=columns_offset_y,
                socket_wall_width=socket_wall_width,
                snug_fit_offset=snug_fit_offset,
                eps=eps
            );
            
            mirror_on_y()
                translate([0, (battery_length/2 + snug_fit_offset - battery_bottom_support_y_offset), bottom_shell_height + gyro_height/2])
                    cube([battery_width + 2*snug_fit_offset + eps, wall_thickness + eps, gyro_height + eps], center=true);
                    
        }
        mirror_on_x()
            translate([ battery_width/4 + battery_width/8, wall_thickness/2 + battery_length/2 + snug_fit_offset, bottom_shell_height + MOTOR_DRIVER_HEIGHT + battery_height/2])
                cube([battery_width/4 + snug_fit_offset*2 + eps,wall_thickness + eps,battery_height + eps], center=true);

        translate([-(wall_thickness/2 + battery_width/2 + snug_fit_offset), 0, bottom_shell_height + total_battery_height/2])
            cube([wall_thickness + eps, gyro_length + 2*snug_fit_offset + eps, total_battery_height + eps], center=true);

    }

}

// Wheel holes assembly with sockets
module wheel_holes_assembly(
    bottom_shell_height=BOTTOM_SHELL_HEIGHT,
    wall_height=WALL_HEIGHT,
    base_radius=BASE_RADIUS,
    top_wall_width=TOP_WALL_WIDTH,
    bottom_wall_width=BOTTOM_WALL_WIDTH,
    squashed_region_size=SQUASHED_REGION_SIZE,
    wheel_hole_width=WHEEL_HOLE_WIDTH,
    wheel_hole_length=WHEEL_HOLE_LENGTH,
    socket_wall_width=SOCKET_WALL_WIDTH,
    cable_gap=CABLE_GAP,
    eps=EPSILON
) {
    tube_outer_radius = base_radius - top_wall_width;
    hole_x = wheel_hole_x_center(
        tube_outer_radius=tube_outer_radius,
        tube_wall=bottom_wall_width,
        squashed_region_size=squashed_region_size,
        hole_width=wheel_hole_width
    );

    mirror_on_x() {
        translate([hole_x, 0, bottom_shell_height + wall_height/2])
            difference() {
                socket(
                    width = wheel_hole_width,
                    length = wheel_hole_length,
                    height = wall_height,
                    socket_wall_width = socket_wall_width,
                    snug = 0
                );

                translate([wheel_hole_width/2 + socket_wall_width/2, 0, 0])
                    cube([socket_wall_width + eps, wheel_hole_length + 2*socket_wall_width + eps, wall_height + eps], center=true);

                translate([wheel_hole_width/2 - cable_gap/2, socket_wall_width, wall_height/4])
                    cube([cable_gap + eps, wheel_hole_length + 2*socket_wall_width + eps, 3*wall_height/5 + eps], center=true);
            }
    }
}

// Individual socket modules
module motor_driver_socket(
    bottom_shell_height=BOTTOM_SHELL_HEIGHT,
    socket_wall_width=SOCKET_WALL_WIDTH,
    snug_fit_offset=SNUG_FIT_OFFSET,
    motor_driver_pos_x=MOTOR_DRIVER_POS_X,
    motor_driver_pos_y=MOTOR_DRIVER_POS_Y,
    motor_driver_rot=MOTOR_DRIVER_ROT,
    motor_driver_width=MOTOR_DRIVER_WIDTH,
    motor_driver_length=MOTOR_DRIVER_LENGTH,
    motor_driver_height=MOTOR_DRIVER_HEIGHT
) {
    for (x_sign = [-1, 1])
        translate([x_sign * motor_driver_pos_x, motor_driver_pos_y, bottom_shell_height + motor_driver_height/2])
            rotate([0, 0, x_sign * motor_driver_rot])
                difference() {
                    socket(
                        width = motor_driver_width,
                        length = motor_driver_length,
                        height = motor_driver_height,
                        socket_wall_width = socket_wall_width,
                        snug = snug_fit_offset
                    );
                    translate([0, (motor_driver_length/2 + snug_fit_offset + socket_wall_width/2), 0])
                        cube([motor_driver_width + 2*snug_fit_offset, socket_wall_width + EPSILON, motor_driver_height + EPSILON], center=true);
                }
}

module esp_socket(
    bottom_shell_height=BOTTOM_SHELL_HEIGHT,
    socket_wall_width=SOCKET_WALL_WIDTH,
    snug_fit_offset=SNUG_FIT_OFFSET,
    esp_pos_x=ESP_POS_X,
    esp_pos_y=ESP_POS_Y,
    esp_rot=ESP_ROT,
    esp_width=ESP_WIDTH,
    esp_length=ESP_LENGTH,
    esp_height=ESP_HEIGHT
) {
    translate([esp_pos_x, esp_pos_y, bottom_shell_height + esp_height/2])
        rotate([0, 0, esp_rot])
            
            difference() {
                socket(
                    width = esp_width,
                    length = esp_length,
                    height = esp_height,
                    socket_wall_width = socket_wall_width,
                    snug = snug_fit_offset
                );
                translate([0, esp_length/2 + snug_fit_offset + socket_wall_width/2, esp_height/4])
                    cube([esp_width/5*3, socket_wall_width + EPSILON, esp_height/2 + EPSILON], center=true);
            }

}

module regulator_socket(
    bottom_shell_height=BOTTOM_SHELL_HEIGHT,
    socket_wall_width=SOCKET_WALL_WIDTH,
    snug_fit_offset=SNUG_FIT_OFFSET,
    regulator_pos_x=REGULATOR_POS_X,
    regulator_pos_y=REGULATOR_POS_Y,
    regulator_rot=REGULATOR_ROT,
    regulator_width=REGULATOR_WIDTH,
    regulator_length=REGULATOR_LENGTH,
    regulator_height=REGULATOR_HEIGHT
) {
    translate([regulator_pos_x, regulator_pos_y, bottom_shell_height + regulator_height/2])
        rotate([0, 0, regulator_rot])
            socket(
                width = regulator_width,
                length = regulator_length,
                height = regulator_height,
                socket_wall_width = socket_wall_width,
                snug = snug_fit_offset
            );
}

module switch_socket(
    bottom_shell_height=BOTTOM_SHELL_HEIGHT,
    socket_wall_width=SOCKET_WALL_WIDTH,
    snug_fit_offset=SNUG_FIT_OFFSET,
    switch_pos_x=SWITCH_POS_X,
    switch_pos_y=SWITCH_POS_Y,
    switch_rot=SWITCH_ROT,
    switch_width=SWITCH_WIDTH,
    switch_length=SWITCH_LENGTH,
    switch_height=SWITCH_HEIGHT
) {
    translate([switch_pos_x, switch_pos_y, bottom_shell_height + switch_height/2])
        rotate([0, 0, switch_rot])
            difference() {
                socket(
                    width = switch_width,
                    length = switch_length,
                    height = switch_height,
                    socket_wall_width = socket_wall_width,
                    snug = snug_fit_offset
                );
                translate([0, switch_length/2 + snug_fit_offset + socket_wall_width/2, 0])
                    cube([switch_width/2 + 2*snug_fit_offset, socket_wall_width + EPSILON, switch_height + EPSILON], center=true);
            }
}

// Electronics sockets: motor drivers (mirrored on X), ESP, regulator, switch
module electronics_sockets(
    bottom_shell_height=BOTTOM_SHELL_HEIGHT,
    socket_wall_width=SOCKET_WALL_WIDTH,
    snug_fit_offset=SNUG_FIT_OFFSET,

    motor_driver_pos_x=MOTOR_DRIVER_POS_X,
    motor_driver_pos_y=MOTOR_DRIVER_POS_Y,
    motor_driver_rot=MOTOR_DRIVER_ROT,
    motor_driver_width=MOTOR_DRIVER_WIDTH,
    motor_driver_length=MOTOR_DRIVER_LENGTH,
    motor_driver_height=MOTOR_DRIVER_HEIGHT,

    esp_pos_x=ESP_POS_X,
    esp_pos_y=ESP_POS_Y,
    esp_rot=ESP_ROT,
    esp_width=ESP_WIDTH,
    esp_length=ESP_LENGTH,
    esp_height=ESP_HEIGHT,

    regulator_pos_x=REGULATOR_POS_X,
    regulator_pos_y=REGULATOR_POS_Y,
    regulator_rot=REGULATOR_ROT,
    regulator_width=REGULATOR_WIDTH,
    regulator_length=REGULATOR_LENGTH,
    regulator_height=REGULATOR_HEIGHT,

    switch_pos_x=SWITCH_POS_X,
    switch_pos_y=SWITCH_POS_Y,
    switch_rot=SWITCH_ROT,
    switch_width=SWITCH_WIDTH,
    switch_length=SWITCH_LENGTH,
    switch_height=SWITCH_HEIGHT
) {
    motor_driver_socket(
        bottom_shell_height=bottom_shell_height,
        socket_wall_width=socket_wall_width,
        snug_fit_offset=snug_fit_offset,
        motor_driver_pos_x=motor_driver_pos_x,
        motor_driver_pos_y=motor_driver_pos_y,
        motor_driver_rot=motor_driver_rot,
        motor_driver_width=motor_driver_width,
        motor_driver_length=motor_driver_length,
        motor_driver_height=motor_driver_height
    );

    esp_socket(
        bottom_shell_height=bottom_shell_height,
        socket_wall_width=socket_wall_width,
        snug_fit_offset=snug_fit_offset,
        esp_pos_x=esp_pos_x,
        esp_pos_y=esp_pos_y,
        esp_rot=esp_rot,
        esp_width=esp_width,
        esp_length=esp_length,
        esp_height=esp_height
    );

    regulator_socket(
        bottom_shell_height=bottom_shell_height,
        socket_wall_width=socket_wall_width,
        snug_fit_offset=snug_fit_offset,
        regulator_pos_x=regulator_pos_x,
        regulator_pos_y=regulator_pos_y,
        regulator_rot=regulator_rot,
        regulator_width=regulator_width,
        regulator_length=regulator_length,
        regulator_height=regulator_height
    );

    switch_socket(
        bottom_shell_height=bottom_shell_height,
        socket_wall_width=socket_wall_width,
        snug_fit_offset=snug_fit_offset,
        switch_pos_x=switch_pos_x,
        switch_pos_y=switch_pos_y,
        switch_rot=switch_rot,
        switch_width=switch_width,
        switch_length=switch_length,
        switch_height=switch_height
    );
}


// switch_socket();



