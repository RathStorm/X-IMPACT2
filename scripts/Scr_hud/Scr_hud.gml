/// Slanted bar. _flip = false for P1 (left), true for P2 (right)
function draw_slant_bar(_x, _y, _w, _h, _slant, _pct, _flip, _cTop, _cBot) {
    var _fw = _w * clamp(_pct, 0, 1);
    if (_fw <= 0) exit;
    var _x1 = _flip ? _x : _x + _w - _fw;
    var _x2 = _x1 + _fw;
    var _s  = _flip ? -_slant : _slant;

    draw_primitive_begin(pr_trianglestrip);
    draw_vertex_color(_x1 + _s, _y,      _cTop, 1);
    draw_vertex_color(_x1,      _y + _h, _cBot, 1);
    draw_vertex_color(_x2 + _s, _y,      _cTop, 1);
    draw_vertex_color(_x2,      _y + _h, _cBot, 1);
    draw_primitive_end();
}

/// Text with an outline, like the reference timer
function draw_text_outline(_x, _y, _str, _outCol, _inCol, _scale, _thick) {
    draw_set_color(_outCol);
    for (var a = 0; a < 360; a += 45) {
        draw_text_transformed(_x + lengthdir_x(_thick, a), _y + lengthdir_y(_thick, a), _str, _scale, _scale, 0);
    }
    draw_set_color(_inCol);
    draw_text_transformed(_x, _y, _str, _scale, _scale, 0);
}

/// Thick ring (donut)
function draw_ring(_cx, _cy, _r1, _r2, _col) {
    draw_set_color(_col);
    draw_primitive_begin(pr_trianglestrip);
    for (var a = 0; a <= 360; a += 10) {
        draw_vertex(_cx + lengthdir_x(_r1, a), _cy + lengthdir_y(_r1, a));
        draw_vertex(_cx + lengthdir_x(_r2, a), _cy + lengthdir_y(_r2, a));
    }
    draw_primitive_end();
}

/// Draws the whole character (the sprite's real bounding box) fitted
/// inside a circle, so it fills it. The old version cropped a fixed head
/// square: for Zareth that square was empty canvas (blank portrait) and
/// for Henzo it was mostly empty, so the chicken came out tiny.
function draw_portrait(_spr, _cx, _cy, _r, _pscale) {
    var _bl = sprite_get_bbox_left(_spr);
    var _bt = sprite_get_bbox_top(_spr);
    var _bw = sprite_get_bbox_right(_spr) - _bl + 1;
    var _bh = sprite_get_bbox_bottom(_spr) - _bt + 1;
    // fit by the bounding-box diagonal, not the longest side: the drawn
    // rectangle's corners must stay inside the circle, or the staff, cape
    // and beak poke out past the ring.
    var _diag  = sqrt(_bw * _bw + _bh * _bh);
    var _side  = _r * 2 * 0.95 * _pscale;
    var _scale = _side / _diag;
    var _dw = _bw * _scale;
    var _dh = _bh * _scale;
    gpu_set_texfilter(false);
    draw_sprite_part_ext(_spr, 0, _bl, _bt, _bw, _bh,
        _cx - _dw / 2, _cy - _dh / 2, _scale, _scale, c_white, 1);
    gpu_set_texfilter(true);
}

/// Big styled round-end text: K.O. / PERFECT / DRAW / TIME UP
function draw_ko_text(_text, _x, _y, _t) {
    var _gui = display_get_gui_width() / 1920;

    var _pop = 1;
    if (_t < 14) _pop = lerp(3, 1, _t / 14);
    else if (_t < 22) _pop = 1 + sin((_t - 14) / 8 * pi) * 0.12;
    var _a = clamp(_t / 6, 0, 1);

    var _base = 1.7, _ang = 0;
    if (_text == "K.O.") { _base = 2.6; _ang = -4; }
    var _sc = _base * _pop * _gui;

    var _top, _bot, _in, _out;
    switch (_text) {
        case "K.O.":
            _top = c_black; _bot = c_black;
            _in  = c_white;
            _out = make_colour_rgb(255, 150, 30);
        break;
        case "PERFECT":
            _top = make_colour_rgb(255, 245, 140); _bot = make_colour_rgb(230, 140, 15);
            _in  = make_colour_rgb(70, 35, 0);
            _out = c_black;
        break;
        case "DRAW":
            _top = make_colour_rgb(190, 245, 100); _bot = make_colour_rgb(40, 150, 45);
            _in  = make_colour_rgb(10, 55, 25);
            _out = c_black;
        break;
        default:
            _top = c_white; _bot = make_colour_rgb(150, 190, 255);
            _in  = make_colour_rgb(20, 30, 80);
            _out = c_black;
        break;
    }

    var _fnt = asset_get_index("fnt_ko");
    if (_fnt == -1) _fnt = fnt_timer;
    draw_set_font(_fnt);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    var _r1 = max(6, 7 * _sc);
    var _r2 = max(3, 3.5 * _sc);

    draw_text_transformed_color(_x + _r1, _y + _r1 * 1.2, _text, _sc, _sc, _ang, c_black, c_black, c_black, c_black, _a * 0.5);

    for (var _d = 0; _d < 360; _d += 20) {
        draw_text_transformed_color(_x + lengthdir_x(_r1, _d), _y + lengthdir_y(_r1, _d), _text, _sc, _sc, _ang, _out, _out, _out, _out, _a);
    }
    for (var _d2 = 0; _d2 < 360; _d2 += 20) {
        draw_text_transformed_color(_x + lengthdir_x(_r2, _d2), _y + lengthdir_y(_r2, _d2), _text, _sc, _sc, _ang, _in, _in, _in, _in, _a);
    }
    draw_text_transformed_color(_x, _y, _text, _sc, _sc, _ang, _top, _top, _bot, _bot, _a);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_font(-1);
}

/// Static styled text, the same look as the PERFECT banner. _active = false gives a grey version.
/// _maxw = the text is shrunk to fit this width
function draw_style_text(_text, _x, _y, _scale, _maxw, _active) {
    var _top, _bot, _in, _out;
    if (_active) {
        _top = make_colour_rgb(255, 245, 140); _bot = make_colour_rgb(230, 140, 15);
        _in  = make_colour_rgb(70, 35, 0);
        _out = c_black;
    } else {
        _top = make_colour_rgb(200, 200, 210); _bot = make_colour_rgb(110, 110, 125);
        _in  = make_colour_rgb(35, 35, 45);
        _out = c_black;
    }

    var _fnt = asset_get_index("fnt_ko");
    if (_fnt == -1) _fnt = fnt_timer;
    draw_set_font(_fnt);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    // shrink to fit
    var _sw = string_width(_text);
    var _s = _scale;
    if (_sw * _s > _maxw) _s = _maxw / _sw;

    var _r1 = max(4, 7 * _s);
    var _r2 = max(2, 3.5 * _s);

    draw_text_transformed_color(_x + _r1, _y + _r1 * 1.2, _text, _s, _s, 0, c_black, c_black, c_black, c_black, 0.5);

    for (var _d = 0; _d < 360; _d += 20) {
        draw_text_transformed_color(_x + lengthdir_x(_r1, _d), _y + lengthdir_y(_r1, _d), _text, _s, _s, 0, _out, _out, _out, _out, 1);
    }
    for (var _d2 = 0; _d2 < 360; _d2 += 20) {
        draw_text_transformed_color(_x + lengthdir_x(_r2, _d2), _y + lengthdir_y(_r2, _d2), _text, _s, _s, 0, _in, _in, _in, _in, 1);
    }
    draw_text_transformed_color(_x, _y, _text, _s, _s, 0, _top, _top, _bot, _bot, 1);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_font(-1);
}