function settings_defaults() {
    return {
        volume: 0.8,
        display: 0,        // 0 = windowed, 1 = fullscreen, 2 = borderless windowed
        show_moves: false,
        pad_side: 2,     // which player the controller is: 1 or 2 (the other player is keyboard)
        keys: {            // Player 1 keyboard
            left: vk_left, right: vk_right, jump: vk_up, down: vk_down,
            attack: ord("L"), attack2: ord("U"), attack3: ord("I"), attack4: ord("O"), attack5: ord("P")
        },
        keys2: {           // Player 2 keyboard
            left: ord("A"), right: ord("D"), jump: ord("W"), down: ord("S"),
            attack: ord("F"), attack2: ord("G"), attack3: ord("H"), attack4: ord("R"), attack5: ord("T")
        },
        pad: {             // controller
            left: gp_padl, right: gp_padr, jump: gp_face1, down: gp_padd,
            attack: gp_face2, attack2: gp_face3, attack3: gp_face4, attack4: gp_shoulderr, attack5: gp_shoulderrb
        }
    };
}

function settings_apply() {
    audio_master_gain(global.settings.volume);
    switch (global.settings.display) {
        case 1:
            window_set_fullscreen(true);
        break;
        case 2:
            window_set_fullscreen(false);
            window_set_showborder(false);
            window_set_rectangle(0, 0, display_get_width(), display_get_height());
        break;
        default:
            window_set_fullscreen(false);
            window_set_showborder(true);
            window_set_size(round(display_get_width() * 0.8), round(display_get_height() * 0.8));
            window_center();
        break;
    }
}

function settings_save() {
    var _f = file_text_open_write("settings.json");
    file_text_write_string(_f, json_stringify(global.settings));
    file_text_close(_f);
}

function settings_load() {
    global.settings = settings_defaults();

    if (file_exists("settings.json")) {
        var _f = file_text_open_read("settings.json");
        var _txt = "";
        while (!file_text_eof(_f)) {
            _txt += file_text_read_string(_f);
            file_text_readln(_f);
        }
        file_text_close(_f);

        var _d = undefined;
        try { _d = json_parse(_txt); } catch (_e) { _d = undefined; }

        if (is_struct(_d)) {
            if (variable_struct_exists(_d, "volume") && is_real(_d.volume)) global.settings.volume = clamp(_d.volume, 0, 1);
            if (variable_struct_exists(_d, "display") && is_real(_d.display)) global.settings.display = _d.display;
            if (variable_struct_exists(_d, "show_moves")) global.settings.show_moves = (_d.show_moves == true || _d.show_moves == 1);
            if (variable_struct_exists(_d, "pad_side") && is_real(_d.pad_side)) global.settings.pad_side = clamp(round(_d.pad_side), 1, 2);

            var _groups = ["keys", "keys2", "pad"];
            for (var g = 0; g < 3; g++) {
                var _gn = _groups[g];
                if (variable_struct_exists(_d, _gn) && is_struct(_d[$ _gn])) {
                    var _src = _d[$ _gn];
                    var _dst = global.settings[$ _gn];
                    var _names = variable_struct_get_names(_dst);
                    for (var i = 0; i < array_length(_names); i++) {
                        var _n = _names[i];
                        if (variable_struct_exists(_src, _n) && is_real(_src[$ _n])) _dst[$ _n] = _src[$ _n];
                    }
                }
            }
        }
    }

    audio_master_gain(global.settings.volume);
    if (global.settings.display != 0) settings_apply();
}

/// Which gamepad slot does this player use? Their own slot if a pad is
/// connected there, otherwise the first connected pad. This matters because
/// Windows does not always put the only controller in slot 0 - if it lands
/// in slot 1, P1 would otherwise get nothing at all.
/// How many gamepad slots to scan - GameMaker supports slots 0-11,
/// so a controller is not missed just because it is not in slot 0-3.
function pad_slot_count() {
    var _n = gamepad_get_device_count();
    if (_n <= 0) _n = 12;
    return min(_n, 12);
}

/// Is any controller connected at all?
function pad_any_connected() {
    for (var _p = 0; _p < pad_slot_count(); _p++) {
        if (gamepad_is_connected(_p)) return true;
    }
    return false;
}

/// Is this button held on ANY connected controller?
function pad_any_check(_button) {
    for (var _p = 0; _p < pad_slot_count(); _p++) {
        if (gamepad_is_connected(_p) && gamepad_button_check(_p, _button)) return true;
    }
    return false;
}

/// Was this button just pressed on ANY connected controller?
function pad_any_pressed(_button) {
    for (var _p = 0; _p < pad_slot_count(); _p++) {
        if (gamepad_is_connected(_p) && gamepad_button_check_pressed(_p, _button)) return true;
    }
    return false;
}

/// Which gamepad slot does this player use?
/// The controller belongs to one player only (global.settings.pad_side):
/// P1 on controller + P2 on keyboard, or the other way around. The other
/// player gets no pad, so one controller can never drive both fighters.
function pad_for_player(_player) {
    var _side = variable_global_exists("settings") ? global.settings.pad_side : 2;
    if (_player != _side) return -1;
    for (var _p = 0; _p < pad_slot_count(); _p++) {
        if (gamepad_is_connected(_p)) return _p;
    }
    return -1;
}

/// Is this player the controller player?
function player_uses_pad(_player) {
    if (!variable_global_exists("settings")) return (_player == 2);
    return (_player == global.settings.pad_side);
}

/// Was the left stick just pushed past the threshold in this direction?
/// input_pressed had no stick support at all, so a stick flick did nothing
/// on the character-select screen (which only checks "pressed", not "held").
function pad_axis_pressed(_pad, _action) {
    if (!variable_global_exists("pad_axis_prev")) {
        global.pad_axis_prev = [];
        for (var _i = 0; _i < 12; _i++) global.pad_axis_prev[_i] = { lh: 0, lv: 0 };
    }
    if (_pad < 0 || _pad >= array_length(global.pad_axis_prev)) return false;
    var _prev = global.pad_axis_prev[_pad];
    var _lh = gamepad_axis_value(_pad, gp_axislh);
    var _lv = gamepad_axis_value(_pad, gp_axislv);
    var _now = false;
    if (_action == "left"  && _lh < -0.5 && _prev.lh >= -0.5) _now = true;
    if (_action == "right" && _lh >  0.5 && _prev.lh <=  0.5) _now = true;
    if (_action == "down"  && _lv >  0.5 && _prev.lv <=  0.5) _now = true;
    _prev.lh = _lh;
    _prev.lv = _lv;
    return _now;
}

/// Is the action held? The controller player uses the pad only (keyboard
/// is only a fallback when no controller is plugged in); the other player
/// is keyboard only. So it is always one keyboard + one controller.
function input_check(_action, _player = 1) {
    var _s = global.settings;
    var _pad = pad_for_player(_player);
    if (_pad < 0 || !player_uses_pad(_player)) {
        var _keys = (_player == 1) ? _s.keys : _s.keys2;
        var _k = _keys[$ _action];
        if (!is_undefined(_k) && keyboard_check(_k)) return true;
    }

    if (_pad >= 0) {
        var _b = _s.pad[$ _action];
        if (!is_undefined(_b) && gamepad_button_check(_pad, _b)) return true;
        if (_action == "jump"  && gamepad_button_check(_pad, gp_padu)) return true;
        if (_action == "left"  && gamepad_axis_value(_pad, gp_axislh) < -0.5) return true;
        if (_action == "right" && gamepad_axis_value(_pad, gp_axislh) >  0.5) return true;
        if (_action == "down"  && gamepad_axis_value(_pad, gp_axislv) >  0.5) return true;
    }
    return false;
}

/// Was the action pressed this step?
function input_pressed(_action, _player = 1) {
    var _s = global.settings;
    var _pad = pad_for_player(_player);
    if (_pad < 0 || !player_uses_pad(_player)) {
        var _keys = (_player == 1) ? _s.keys : _s.keys2;
        var _k = _keys[$ _action];
        if (!is_undefined(_k) && keyboard_check_pressed(_k)) return true;
    }

    if (_pad >= 0) {
        var _b = _s.pad[$ _action];
        if (!is_undefined(_b) && gamepad_button_check_pressed(_pad, _b)) return true;
        if (_action == "jump"  && gamepad_button_check_pressed(_pad, gp_padu)) return true;
        if (pad_axis_pressed(_pad, _action)) return true;
    }
    return false;
}

/// Readable name of a keyboard key
function key_name(_k) {
    switch (_k) {
        case vk_left:      return "LEFT";
        case vk_right:     return "RIGHT";
        case vk_up:        return "UP";
        case vk_down:      return "DOWN";
        case vk_space:     return "SPACE";
        case vk_enter:     return "ENTER";
        case vk_shift:     return "SHIFT";
        case vk_lshift:    return "L SHIFT";
        case vk_rshift:    return "R SHIFT";
        case vk_control:   return "CTRL";
        case vk_lcontrol:  return "L CTRL";
        case vk_rcontrol:  return "R CTRL";
        case vk_alt:       return "ALT";
        case vk_tab:       return "TAB";
        case vk_backspace: return "BACKSPACE";
        case vk_delete:    return "DELETE";
        case vk_insert:    return "INSERT";
        case vk_home:      return "HOME";
        case vk_end:       return "END";
        case vk_pageup:    return "PAGE UP";
        case vk_pagedown:  return "PAGE DOWN";
        case vk_nokey:     return "---";
    }
    if (_k >= vk_numpad0 && _k <= vk_numpad9) return "NUM " + string(_k - vk_numpad0);
    if (_k >= vk_f1 && _k <= vk_f12) return "F" + string(_k - vk_f1 + 1);
    if ((_k >= 48 && _k <= 57) || (_k >= 65 && _k <= 90)) return chr(_k);
    return "KEY " + string(_k);
}

/// Readable name of a controller button
function pad_name(_b) {
    switch (_b) {
        case gp_face1:      return "A";
        case gp_face2:      return "B";
        case gp_face3:      return "X";
        case gp_face4:      return "Y";
        case gp_shoulderl:  return "LB";
        case gp_shoulderr:  return "RB";
        case gp_shoulderlb: return "LT";
        case gp_shoulderrb: return "RT";
        case gp_select:     return "BACK";
        case gp_start:      return "START";
        case gp_stickl:     return "L STICK";
        case gp_stickr:     return "R STICK";
        case gp_padu:       return "D-PAD UP";
        case gp_padd:       return "D-PAD DOWN";
        case gp_padl:       return "D-PAD LEFT";
        case gp_padr:       return "D-PAD RIGHT";
    }
    return "BUTTON " + string(_b);
}