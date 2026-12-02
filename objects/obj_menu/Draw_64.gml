// ---- JoJo-style title: coloured stripes, three characters in a triangle, X-IMPACT + menu at the bottom ----
if (!variable_global_exists("characters")) characters_init();

var _w = display_get_gui_width();
var _h = display_get_gui_height();
var _sc = _w / 1920;

// ---- background: plain black, with a faint purple spotlight in the middle ----
draw_rectangle_color(0, 0, _w, _h, c_black, c_black, c_black, c_black, false);
draw_set_alpha(0.16);
draw_set_color(make_color_rgb(120, 40, 180));
draw_ellipse(_w * 0.08, _h * 0.02, _w * 0.92, _h * 0.92, false);
draw_set_alpha(1);
draw_set_color(c_white);
var _sw = _w / 3;

// ---- white angled slashes, like in the picture ----
// a "/" slash: top is shifted right, bottom is shifted left
draw_set_color(c_white);
for (var i = 1; i < 3; i++) {
    var _bx = i * _sw;
    draw_line_width(_bx + 0.05 * _w, 0, _bx - 0.05 * _w, _h, 20 * _sc);
}
draw_set_color(c_white);

// ---- big title at the top, yellow with a red shadow ----
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text_outline(_w / 2 + 6 * _sc, 72 * _sc + 6 * _sc, "X-IMPACT", c_black, make_color_rgb(190, 20, 60), 3.0 * _sc, 5);
draw_text_outline(_w / 2, 72 * _sc, "X-IMPACT", c_black, make_color_rgb(255, 220, 0), 3.0 * _sc, 5);

// ---- characters all on the same level, in a row ----
// [character index, centre x (fraction of width), feet y (fraction of height), target height]
var _tri = [
    [0, 0.20, 0.78, 420],
    [1, 0.50, 0.78, 420],
    [2, 0.80, 0.78, 420]
];
var _glow_cols = [
    make_color_rgb(150, 60, 200),   // Zareth - purple
    make_color_rgb(190, 20, 60),    // Kairo - red
    make_color_rgb(60, 95, 205)     // Henzo - blue
];

gpu_set_texfilter(false);
for (var t = 0; t < array_length(_tri); t++) {
    var _ci = _tri[t][0];
    var _c = global.characters[_ci];
    var _spr = _c.sprite;
    var _frame = floor(current_time / 120) mod sprite_get_number(_spr);
    var _bl = sprite_get_bbox_left(_spr);
    var _bt = sprite_get_bbox_top(_spr);
    var _br = sprite_get_bbox_right(_spr);
    var _bb = sprite_get_bbox_bottom(_spr);
    var _bw = max(1, _br - _bl);
    var _bh = max(1, _bb - _bt);
    var _th = _tri[t][3] * _sc;
    var _cs = _th / _bh;
    var _dw = _bw * _cs;
    var _dh = _bh * _cs;
    var _cx = _tri[t][1] * _w;
    var _feet = _tri[t][2] * _h;
    // glowing outline around the character: draw the same sprite shifted
    // in every direction, tinted in their colour, then the normal sprite on top.
    // Only the edges stick out, so it follows the character's shape.
    var _ox = _cx - _dw / 2;
    var _oy = _feet - _dh;
    var _off = 6 * _sc;
    var _dirs = [[-_off, 0], [_off, 0], [0, -_off], [0, _off], [-_off, -_off], [_off, _off], [-_off, _off], [_off, -_off]];
    for (var d = 0; d < array_length(_dirs); d++) {
        draw_sprite_part_ext(_spr, _frame, _bl, _bt, _bw, _bh,
            _ox + _dirs[d][0], _oy + _dirs[d][1], _cs * _c.art_dir, _cs, _glow_cols[_ci], 0.9);
    }
    draw_sprite_part_ext(_spr, _frame, _bl, _bt, _bw, _bh,
        _ox, _oy, _cs * _c.art_dir, _cs, c_white, 1);
}
gpu_set_texfilter(true);

// ---- name plates under each character ----
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
for (var t2 = 0; t2 < array_length(_tri); t2++) {
    var _c2 = global.characters[_tri[t2][0]];
    var _nx = _tri[t2][1] * _w;
    var _ny = _tri[t2][2] * _h + 32 * _sc;
    draw_text_outline(_nx, _ny, string_upper(_c2.name), c_black, c_white, 1.1 * _sc, 3);
    draw_set_color(_glow_cols[_tri[t2][0]]);
    draw_line_width(_nx - 70 * _sc, _ny + 26 * _sc, _nx + 70 * _sc, _ny + 26 * _sc, 4 * _sc);
    draw_set_color(c_white);
}

// ---- bottom bar: menu only now, the title moved to the top ----
var _bar_y = _h * 0.86;
draw_rectangle_color(0, _bar_y, _w, _h, c_black, c_black, c_black, c_black, false);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// menu in a row: Left / Right to choose, Enter to select
var _my = _bar_y + 75 * _sc;
var _gap = 280 * _sc;
var _mx0 = _w / 2 - _gap;
for (var i = 0; i < array_length(options); i++) {
    var _mx = _mx0 + i * _gap;
    if (i == selected) {
        draw_set_alpha(0.85);
        draw_set_color(make_color_rgb(190, 20, 60));
        draw_rectangle(_mx - 130 * _sc, _my - 30 * _sc, _mx + 130 * _sc, _my + 30 * _sc, false);
        draw_set_alpha(1);
        draw_set_color(c_yellow);
        draw_text_transformed(_mx - 90 * _sc, _my, ">", 1.6 * _sc, 1.6 * _sc, 0);
        draw_text_outline(_mx, _my, options[i], c_black, c_yellow, 1.6 * _sc, 3);
    } else {
        draw_set_color(c_white);
        draw_text_transformed(_mx, _my, options[i], 1.2 * _sc, 1.2 * _sc, 0);
    }
}

draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
