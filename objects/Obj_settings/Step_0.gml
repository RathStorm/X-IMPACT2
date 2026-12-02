// ---------- waiting for a new key / button ----------
if (rebinding) {
    var _rb = rows[sel];
    if (bind_wait > 0) {
        bind_wait--;
    } else if (keyboard_check_pressed(vk_escape)) {
        rebinding = false;
    } else if (_rb.grp != "pad") {
        if (keyboard_check_pressed(vk_anykey)) {
            var _k = keyboard_lastkey;
            if (_k != vk_nokey) {
                assign_bind(_rb.grp, _rb.action, _k);
                rebinding = false;
            }
        }
    } else {
        for (var p = 0; p < pad_slot_count(); p++) {
            if (!gamepad_is_connected(p)) continue;
            for (var b = 0; b < array_length(pad_list); b++) {
                if (gamepad_button_check_pressed(p, pad_list[b])) {
                    assign_bind("pad", _rb.action, pad_list[b]);
                    rebinding = false;
                    break;
                }
            }
            if (!rebinding) break;
        }
    }
    exit;
}

// ---------- normal navigation ----------
var _up = keyboard_check_pressed(vk_up)    || keyboard_check_pressed(ord("W")) || pad_any_pressed(gp_padu);
var _dn = keyboard_check_pressed(vk_down)  || keyboard_check_pressed(ord("S")) || pad_any_pressed(gp_padd);
var _lf = keyboard_check_pressed(vk_left)  || keyboard_check_pressed(ord("A")) || pad_any_pressed(gp_padl);
var _rt = keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D")) || pad_any_pressed(gp_padr);
var _tm = keyboard_check_pressed(ord("Q")) || pad_any_pressed(gp_shoulderl);
var _tp = keyboard_check_pressed(ord("E")) || pad_any_pressed(gp_shoulderr);
var _ok = keyboard_check_pressed(vk_enter) || pad_any_pressed(gp_face1);
var _bk = keyboard_check_pressed(vk_escape) || pad_any_pressed(gp_face2);

// change tab
if (_tp != _tm) {
    tab = (tab + _tp - _tm + array_length(tabs)) mod array_length(tabs);
    rows = build_rows(tab);
    sel = 0;
}

// move between rows
sel = (sel + _dn - _up + array_length(rows)) mod array_length(rows);

var _r = rows[sel];
switch (_r.type) {
    case "display":
        var _dd = _rt - _lf;
        if (_ok) _dd = 1;
        if (_dd != 0) {
            global.settings.display = (global.settings.display + _dd + 3) mod 3;
            settings_apply();
            settings_save();
        }
    break;

    case "moves":
        if (_ok || _lf || _rt) {
            global.settings.show_moves = !global.settings.show_moves;
            settings_save();
        }
    break;

    case "volume":
        var _v = 0;
        if (keyboard_check(vk_left)  || keyboard_check(ord("A")) || pad_any_check(gp_padl)) _v -= 0.01;
        if (keyboard_check(vk_right) || keyboard_check(ord("D")) || pad_any_check(gp_padr)) _v += 0.01;
        if (_v != 0) {
            global.settings.volume = clamp(global.settings.volume + _v, 0, 1);
            audio_master_gain(global.settings.volume);
        }
    break;

    case "pad_side":
        if (_ok || _lf || _rt) {
            global.settings.pad_side = (global.settings.pad_side == 1) ? 2 : 1;
            settings_save();
        }
    break;

    case "bind":
        if (_ok) {
            rebinding = true;
            bind_wait = 2;
        }
    break;

    case "reset":
        if (_ok) {
            global.settings[$ _r.grp] = settings_defaults()[$ _r.grp];
            settings_save();
        }
    break;
}

// leave
if (_bk) {
    settings_save();
    room_goto(RM_menu);
}