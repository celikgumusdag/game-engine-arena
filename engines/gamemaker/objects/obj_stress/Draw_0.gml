draw_box(160, global.view_top + 16, 400, 72, "cell");
draw_label(360, global.view_top + 52, meter.done ? $"Score: {meter.score}" : $"{instance_number(obj_mark)} marks", global.look.text.button);
