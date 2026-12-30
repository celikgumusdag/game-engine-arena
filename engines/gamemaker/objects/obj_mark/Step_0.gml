var _seconds = delta_time / 1000000;
x += speed_x * _seconds;
y += speed_y * _seconds;
image_angle += spin * _seconds;
// Turn toward the inside instead of flipping, so that a mark never sticks to an edge.
if (x < global.view_left) speed_x = abs(speed_x);
else if (x > global.view_left + global.view_width) speed_x = -abs(speed_x);
if (y < global.view_top) speed_y = abs(speed_y);
else if (y > global.view_top + global.view_height) speed_y = -abs(speed_y);
