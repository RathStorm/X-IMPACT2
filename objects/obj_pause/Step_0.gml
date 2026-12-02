var _esc   = keyboard_check_pressed(vk_escape) || pad_any_pressed(gp_start);
var _back  = keyboard_check_pressed(vk_escape) || pad_any_pressed(gp_face2);
var _up    = keyboard_check_pressed(vk_up)    || keyboard_check_pressed(ord("W")) || pad_any_pressed(gp_padu);
var _down  = keyboard_check_pressed(vk_down)  || keyboard_check_pressed(ord("S")) || pad_any_pressed(gp_padd);
var _left  = keyboard_check_pressed(vk_left)  || keyboard_check_pressed(ord("A")) || pad_any_pressed(gp_padl);
var _right = keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D")) || pad_any_pressed(gp_padr);
var _ok    = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || pad_any_pressed(gp_face1);

if (!paused) {
    if (_esc) {
        snapshot = sprite_create_from_surface(application_surface, 0, 0,
            surface_get_width(application_surface), surface_get_height(application_surface),
            false, false, 0, 0);
        paused = true;
        selected = 0;
        confirming = false;
        audio_pause_all();
        instance_deactivate_all(true);
    }
    exit;
}

if (confirming) {
    if (_left || _right) confirm_choice = 1 - confirm_choice;
    if (_back) { confirming = false; exit; }
    if (_ok) {
        if (confirm_choice == 1) {
            switch (selected) {
                case 1: leave(RM_charselect); break;
                case 2: leave(RM_menu); break;
                case 3: game_end(); break;
            }
        } else {
            confirming = false;
        }
    }
    exit;
}

if (_back || pad_any_pressed(gp_start)) { resume(); exit; }

selected = (selected + _down - _up + array_length(options)) mod array_length(options);

if (_ok) {
    if (selected == 0) {
        resume();
    } else {
        confirming = true;
        confirm_choice = 0;
    }
}