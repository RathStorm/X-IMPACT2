var _up   = keyboard_check_pressed(vk_up)   || keyboard_check_pressed(ord("W")) || pad_any_pressed(gp_padu);
var _down = keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")) || pad_any_pressed(gp_padd);
selected = (selected + _down - _up + array_length(options)) mod array_length(options);

if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_any_pressed(gp_face1)) {
    switch (selected) {
        case 0: room_goto(RM_charselect); break;   // music keeps playing into character select
        case 1: room_goto(rm_settings); break;   // music keeps playing in Options too
        case 2: game_end(); break;
    }
}