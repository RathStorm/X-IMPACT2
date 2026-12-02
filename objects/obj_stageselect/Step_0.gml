var _count = array_length(global.stages);

var _mv = 0;
for (var p = 1; p <= 2; p++) _mv += input_pressed("right", p) - input_pressed("left", p);
_mv = sign(_mv);
selected = (selected + _mv + _count) mod _count;

var _ok = input_pressed("attack", 1) || input_pressed("attack", 2) || keyboard_check_pressed(vk_enter);
if (_ok) {
    global.stage = selected;
    global.wins = [0, 0];
    room_goto(global.stages[selected].room);
}

// Back is START, NOT B (gp_face2): B is Attack, which confirms the stage
// just above, so B-as-back bounced back to character select instead.
if (keyboard_check_pressed(vk_escape) || pad_any_pressed(gp_start)) room_goto(RM_charselect);