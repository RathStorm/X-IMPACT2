draw_set_color(c_white);
draw_text(10 + (player - 1) * 400, 200,
    "player: " + string(player) +
    "\nx: " + string(x) +
    "\nhsp: " + string(hsp) +
    "\nL: " + string(input_check("left", player)) +
    "\nR: " + string(input_check("right", player)) +
    "\ninside wall: " + string(place_meeting(x, y, obj_wall)));