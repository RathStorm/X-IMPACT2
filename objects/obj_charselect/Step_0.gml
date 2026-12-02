// safety net: if Create never finished, don't crash on sel / ready
if (!variable_global_exists("characters")) characters_init();
if (!variable_global_exists("settings")) settings_load();
if (!variable_instance_exists(id, "sel")) sel = [0, 1];
if (!variable_instance_exists(id, "ready")) ready = [false, false];
if (!variable_instance_exists(id, "show_rules")) show_rules = false;

var _count = array_length(global.characters);

// ---- RULES overlay ----
// Open: F1, or click the red RULES button top-right (same rect as drawn in Draw GUI).
// Close: Esc, F1, or any click. While it is open, selection is frozen and Esc
// closes the overlay instead of leaving the screen. BACK (click) goes to the menu.
var _sc = display_get_gui_width() / 1920;
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _clicked = mouse_check_button_pressed(mb_left);
var _rules_x0 = display_get_gui_width() - 214 * _sc;
var _rules_x1 = display_get_gui_width() - 24 * _sc;
var _btn_y0 = 22 * _sc;
var _btn_y1 = 88 * _sc;
var _on_rules = (_mx >= _rules_x0) && (_mx <= _rules_x1) && (_my >= _btn_y0) && (_my <= _btn_y1);
var _on_back = (_mx >= 24 * _sc) && (_mx <= 214 * _sc) && (_my >= _btn_y0) && (_my <= _btn_y1);

if (show_rules) {
    if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_f1) || _clicked || pad_any_pressed(gp_face2) || pad_any_pressed(gp_start)) {
        show_rules = false;
    }
    exit; // frozen while the overlay is open - no choosing, no starting the match
}

if (keyboard_check_pressed(vk_f1) || (_clicked && _on_rules)) {
    show_rules = true;
    exit;
}
if (_clicked && _on_back) {
    room_goto(RM_menu);
    exit;
}



for (var p = 1; p <= 2; p++) {
    var _i = p - 1;
    if (!ready[_i]) {
        var _mv = input_pressed("right", p) - input_pressed("left", p);
        sel[_i] = (sel[_i] + _mv + _count) mod _count;
        if (input_pressed("attack", p)) ready[_i] = true;
    } else if (input_pressed("jump", p)) {
        ready[_i] = false;
    }
}

if (ready[0] && ready[1]) {
    go_timer--;
    if (go_timer <= 0) {
        global.p_char = [sel[0], sel[1]];
        audio_stop_sound(Intro); room_goto(rm_stage1);
    }
} else {
    go_timer = 40;
}

// Back is START on a controller, NOT B (gp_face2): B is Attack, which
// readies a character on this screen, so B-as-back sent the player
// straight back to the menu on the very press that readied them.
if (keyboard_check_pressed(vk_escape) || pad_any_pressed(gp_start)) room_goto(RM_menu);