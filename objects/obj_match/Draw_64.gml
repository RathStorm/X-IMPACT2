if (p1 == noone || p2 == noone) exit;
if (!instance_exists(p1) || !instance_exists(p2)) exit;

draw_set_font(-1);

var _w  = display_get_gui_width();
var _h  = display_get_gui_height();
var _sc = _w / 1920;     // everything below is designed for a 1920 wide screen

var _cols = [make_color_rgb(220, 50, 50), make_color_rgb(60, 130, 230)];
var _c1 = global.characters[global.p_char[0]];
var _c2 = global.characters[global.p_char[1]];

var _green_top = make_color_rgb(170, 255, 40);
var _green_bot = make_color_rgb(60, 200, 40);

// --- Health bars -------------------------------------------------------
var _by    = 57  * _sc;
var _bh    = 46  * _sc;
var _bw    = 593 * _sc;
var _slant = 30  * _sc;
var _lx    = 212  * _sc;
var _rx    = 1112 * _sc;

draw_set_alpha(0.35);
draw_slant_bar(_lx, _by, _bw, _bh, _slant, 1, false, c_black, c_black);
draw_slant_bar(_rx, _by, _bw, _bh, _slant, 1, true,  c_black, c_black);
draw_set_alpha(1);

draw_slant_bar(_lx, _by, _bw, _bh, _slant, p1.hp / p1.max_hp, false, _green_top, _green_bot);
draw_slant_bar(_rx, _by, _bw, _bh, _slant, p2.hp / p2.max_hp, true,  _green_top, _green_bot);

// --- Portraits ---------------------------------------------------------
var _pr  = 75 * _sc;
var _pcy = 97 * _sc;
var _px1 = 113  * _sc;
var _px2 = 1778 * _sc;   // right portrait sits a little more toward the middle

draw_set_color(c_black);
draw_circle(_px1, _pcy, _pr, false);
draw_circle(_px2, _pcy, _pr, false);

draw_portrait(_c1.sprite, _px1, _pcy, _pr, _c1.portrait_scale);
draw_portrait(_c2.sprite, _px2, _pcy, _pr, _c2.portrait_scale);

draw_ring(_px1, _pcy, _pr, _pr + 8 * _sc, make_color_rgb(255, 196, 35));
draw_ring(_px2, _pcy, _pr, _pr + 8 * _sc, make_color_rgb(255, 196, 35));

// --- Names -------------------------------------------------------------
draw_set_valign(fa_middle);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_text_transformed(268 * _sc, 148 * _sc, "P1  " + _c1.name, _sc, _sc, 0);
draw_set_halign(fa_right);
draw_text_transformed(1652 * _sc, 148 * _sc, _c2.name + "  P2", _sc, _sc, 0);

// --- Round win markers -------------------------------------------------
for (var r = 0; r < rounds_to_win; r++) {
    var _f1 = (global.wins[0] > r);
    var _f2 = (global.wins[1] > r);
    draw_set_color(_cols[0]);
    draw_circle(238 * _sc + r * 34 * _sc, 188 * _sc, 11 * _sc, !_f1);
    draw_set_color(_cols[1]);
    draw_circle(1681 * _sc - r * 34 * _sc, 188 * _sc, 11 * _sc, !_f2);
}

// --- Timer -------------------------------------------------------------
draw_set_halign(fa_center);
draw_set_font(fnt_timer);
draw_text_outline(_w / 2, 90 * _sc, string(max(0, ceil(round_timer / fps_ref))), c_orange, c_black, _sc, 3 * _sc);
draw_set_font(-1);

// --- Combo counters ----------------------------------------------------
var _fs = [p1, p2];
for (var _k = 0; _k < 2; _k++) {
    var _fx = _fs[_k];
    if (instance_exists(_fx) && _fx.combo_count >= 2) {
        var _cx2 = (_k == 0) ? 300 * _sc : _w - 300 * _sc;
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_text_outline(_cx2, 330 * _sc, string(_fx.combo_count) + " HITS", c_black, make_color_rgb(255, 220, 60), 2.2 * _sc, 3 * _sc);
    }
}

// --- Center banners ----------------------------------------------------
var _cy = _h * 0.38;

switch (state) {
    case "intro":
        draw_set_alpha(0.5);
        draw_set_color(c_black);
        draw_rectangle(0, _cy - 50 * _sc, _w, _cy + 50 * _sc, false);
        draw_set_alpha(1);
        draw_set_color(c_white);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_text_transformed(_w / 2, _cy, (timer > 60) ? "ROUND " + string(round_no) : "FIGHT!", 4 * _sc, 4 * _sc, 0);
        break;

    case "ko":
        draw_ko_text(ko_text, _w / 2, _cy, 150 - timer);
        break;

    case "end":
        draw_set_alpha(0.7);
        draw_set_color(c_black);
        draw_rectangle(0, 0, _w, _h, false);
        draw_set_alpha(1);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(_cols[winner - 1]);
        draw_text_transformed(_w / 2, _h * 0.25, "PLAYER " + string(winner) + " WINS", 3 * _sc, 3 * _sc, 0);

        for (var i = 0; i < array_length(end_options); i++) {
            var _y = _h * 0.45 + i * 50 * _sc;
            var _sel = (i == end_sel);
            if (_sel) {
                draw_set_alpha(0.45);
                draw_set_color(make_color_rgb(120, 15, 15));
                draw_rectangle(_w * 0.32, _y - 20 * _sc, _w * 0.68, _y + 20 * _sc, false);
                draw_set_alpha(1);
            }
            draw_set_color(_sel ? c_white : c_ltgray);
            draw_text_transformed(_w / 2, _y, end_options[i], _sc, _sc, 0);
        }
        break;
}

draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);