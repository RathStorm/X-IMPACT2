draw_text(50, 50, "stage select works");
var _w = display_get_gui_width();
var _h = display_get_gui_height();
var _count = array_length(global.stages);

draw_rectangle_color(0, 0, _w, _h, c_black, c_black, make_color_rgb(25, 5, 5), make_color_rgb(25, 5, 5), false);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(c_white);
draw_text_transformed(_w / 2, 50, "SELECT STAGE", 2, 2, 0);

// --- Stage cards ---
var _cw = 320;
var _ch = 180;
var _gap = 40;
var _total = _count * _cw + (_count - 1) * _gap;
var _startx = (_w - _total) / 2;
var _cy = 120;

for (var i = 0; i < _count; i++) {
    var _s = global.stages[i];
    var _cx = _startx + i * (_cw + _gap);
    var _sel = (i == selected);

    var _spr = _s.preview;
    var _sc = max(_cw / sprite_get_width(_spr), _ch / sprite_get_height(_spr));
    draw_sprite_part_ext(_spr, 0, 0, 0, _cw / _sc, _ch / _sc, _cx, _cy, _sc, _sc, _sel ? c_white : c_gray, 1);

    draw_set_color(_sel ? make_color_rgb(190, 30, 30) : c_gray);
    draw_rectangle(_cx, _cy, _cx + _cw, _cy + _ch, true);
    if (_sel) draw_rectangle(_cx - 2, _cy - 2, _cx + _cw + 2, _cy + _ch + 2, true);

    draw_set_color(_sel ? c_white : c_ltgray);
    draw_text(_cx + _cw / 2, _cy + _ch + 25, _s.name);
}

draw_set_color(c_gray);
draw_text(_w / 2, _h - 30, "Left / Right  Choose      Attack / Enter  Confirm      Esc  Back");

draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);