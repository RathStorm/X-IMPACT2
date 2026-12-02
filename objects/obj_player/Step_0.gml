// --- Input ---
var move = input_check("right", player) - input_check("left", player);
hsp = move * walksp;
vsp += grv;

// --- Jump (only when standing on a wall) ---
if (place_meeting(x, y + 1, obj_wall) && input_pressed("jump", player)) {
    vsp = jumpsp;
}

// --- Horizontal collision ---
if (place_meeting(x + hsp, y, obj_wall)) {
    while (!place_meeting(x + sign(hsp), y, obj_wall)) {
        x += sign(hsp);
    }
    hsp = 0;
}
x += hsp;

// --- Vertical collision ---
if (place_meeting(x, y + vsp, obj_wall)) {
    while (!place_meeting(x, y + sign(vsp), obj_wall)) {
        y += sign(vsp);
    }
    vsp = 0;
}
y += vsp;

// --- Keep fighters inside the room ---
var margin = 40;
x = clamp(x, margin, room_width - margin);

// --- Face the opponent ---
if (instance_exists(opponent) && opponent.x != x) {
    image_xscale = sign(opponent.x - x) * abs(image_xscale);
}

// --- Attack (fill in later) ---
if (input_pressed("attack", player)) {
    // attack code here
}