var _w  = display_get_gui_width();
var _h  = display_get_gui_height();
var _sc = _w / 1920;
var _red = make_color_rgb(190, 25, 25);

draw_set_font(-1);
draw_set_alpha(1);
draw_set_color(make_color_rgb(8, 8, 12));
draw_rectangle(0, 0, _w, _h, false);

// title
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(c_white);
draw_text_transformed(_w / 2, 60 * _sc, "OPTIONS", 3 * _sc, 3 * _sc, 0);

// tabs
var _tw  = 320 * _sc;
var _tx0 = _w / 2 - _tw * array_length(tabs) / 2;
for (var i = 0; i < array_length(tabs); i++) {
    var _cx = _tx0 + _tw * i + _tw / 2;
    draw_set_color((i == tab) ? c_white : make_color_rgb(120, 120, 130));
    draw_text_transformed(_cx, 140 * _sc, tabs[i], 1.5 * _sc, 1.5 * _sc, 0);
    if (i == tab) {
        draw_set_color(_red);
        draw_rectangle(_cx - _tw * 0.4, 172 * _sc, _cx + _tw * 0.4, 177 * _sc, false);
    }
}

// rows
var _rx0 = 360 * _sc;
var _rx1 = 1560 * _sc;
var _y0  = 290 * _sc;
var _rh  = 68 * _sc;

for (var j = 0; j < array_length(rows); j++) {
    var _r  = rows[j];
    var _y  = _y0 + j * _rh;
    var _on = (j == sel);

    if (_on) {
        draw_set_alpha(0.45);
        draw_set_color(make_color_rgb(120, 15, 15));
        draw_rectangle(_rx0, _y - _rh / 2 + 4 * _sc, _rx1, _y + _rh / 2 - 4 * _sc, false);
        draw_set_alpha(1);
    }
    draw_set_color(_on ? c_white : make_color_rgb(190, 190, 200));

    switch (_r.type) {
        case "display":
            draw_set_halign(fa_left);
            draw_text_transformed(_rx0 + 40 * _sc, _y, "DISPLAY MODE", 1.5 * _sc, 1.5 * _sc, 0);
            draw_set_halign(fa_right);
            draw_text_transformed(_rx1 - 40 * _sc, _y, "<  " + display_names[global.settings.display] + "  >", 1.5 * _sc, 1.5 * _sc, 0);
        break;

        case "moves":
            draw_set_halign(fa_left);
            draw_text_transformed(_rx0 + 40 * _sc, _y, "MOVE LIST IN MATCH  (F1)", 1.5 * _sc, 1.5 * _sc, 0);
            draw_set_halign(fa_right);
            draw_text_transformed(_rx1 - 40 * _sc, _y, "<  " + (global.settings.show_moves ? "ON" : "OFF") + "  >", 1.5 * _sc, 1.5 * _sc, 0);
        break;

        case "volume":
            draw_set_halign(fa_left);
            draw_text_transformed(_rx0 + 40 * _sc, _y, "MASTER VOLUME", 1.5 * _sc, 1.5 * _sc, 0);
            var _bx0 = _rx1 - 560 * _sc;
            var _bx1 = _rx1 - 160 * _sc;
            draw_set_color(make_color_rgb(50, 50, 60));
            draw_rectangle(_bx0, _y - 8 * _sc, _bx1, _y + 8 * _sc, false);
            draw_set_color(_on ? _red : make_color_rgb(140, 40, 40));
            draw_rectangle(_bx0, _y - 8 * _sc, _bx0 + (_bx1 - _bx0) * global.settings.volume, _y + 8 * _sc, false);
            draw_set_color(_on ? c_white : make_color_rgb(190, 190, 200));
            draw_set_halign(fa_right);
            draw_text_transformed(_rx1 - 40 * _sc, _y, string(round(global.settings.volume * 100)) + "%", 1.5 * _sc, 1.5 * _sc, 0);
        break;

        case "pad_side":
            draw_set_halign(fa_left);
            draw_text_transformed(_rx0 + 40 * _sc, _y, "CONTROLLER IS", 1.5 * _sc, 1.5 * _sc, 0);
            draw_set_halign(fa_right);
            draw_text_transformed(_rx1 - 40 * _sc, _y, "<  PLAYER " + string(global.settings.pad_side) + "  >", 1.5 * _sc, 1.5 * _sc, 0);
        break;

        case "bind":
            draw_set_halign(fa_left);
            draw_text_transformed(_rx0 + 40 * _sc, _y, _r.label, 1.5 * _sc, 1.5 * _sc, 0);
            draw_set_halign(fa_right);
            var _val;
            if (rebinding && _on) {
                _val = (_r.grp == "pad") ? "PRESS A BUTTON..." : "PRESS A KEY...";
                draw_set_color(make_color_rgb(255, 210, 60));
            } else {
                _val = (_r.grp == "pad") ? pad_name(global.settings.pad[$ _r.action]) : key_name(global.settings[$ _r.grp][$ _r.action]);
            }
            draw_text_transformed(_rx1 - 40 * _sc, _y, _val, 1.5 * _sc, 1.5 * _sc, 0);
        break;

        case "reset":
            draw_set_halign(fa_center);
            draw_text_transformed(_w / 2, _y, _r.label, 1.3 * _sc, 1.3 * _sc, 0);
        break;
    }
}

// controller note
draw_set_halign(fa_center);
draw_set_color(make_color_rgb(150, 150, 160));
if (tab == 4 && !pad_any_connected()) {
    draw_text_transformed(_w / 2, _h - 140 * _sc, "NO CONTROLLER DETECTED - PLUG ONE IN TO CHANGE BUTTONS", 1.1 * _sc, 1.1 * _sc, 0);
}

// footer hints
draw_set_color(make_color_rgb(120, 120, 130));
draw_text_transformed(_w / 2, _h - 70 * _sc, "UP / DOWN: SELECT      ENTER: CHANGE      Q / E: TABS      ESC: BACK", 1.1 * _sc, 1.1 * _sc, 0);

draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);