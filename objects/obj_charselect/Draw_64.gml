// --- safety net: if Create never finished, Draw must not crash ---
// (this was the panel_cols crash: Draw ran with panel_cols unset)
if (!variable_global_exists("characters")) characters_init();
if (!variable_global_exists("settings")) settings_load();
if (!variable_instance_exists(id, "panel_cols") || !is_array(panel_cols) || array_length(panel_cols) == 0) {
    panel_cols = [
        make_color_rgb(235, 170, 35),   // gold
        make_color_rgb(80, 0, 20),     // darker wine red
        make_color_rgb(60, 95, 205),    // blue
        make_color_rgb(40, 170, 120),   // green
        make_color_rgb(150, 60, 200)    // purple
    ];
}
if (!variable_instance_exists(id, "sel")) sel = [0, 1];
if (!variable_instance_exists(id, "ready")) ready = [false, false];
if (!variable_instance_exists(id, "show_rules")) show_rules = false;

var _w  = display_get_gui_width();
var _h  = display_get_gui_height();
var _sc = _w / 1920;
var _n  = array_length(global.characters);
var _pcol = [make_color_rgb(220, 50, 50), make_color_rgb(60, 130, 230)]; // P1 red, P2 blue

// --- background: dark purple, like the reference ---
draw_rectangle_color(0, 0, _w, _h, make_color_rgb(28, 18, 58), make_color_rgb(28, 18, 58), make_color_rgb(72, 32, 112), make_color_rgb(72, 32, 112), false);

// --- top bar: BACK / CHOOSE YOUR CHARACTER! / RULES ---
var _top_h = 110 * _sc;
draw_set_color(c_black);
draw_rectangle(0, 0, _w, _top_h, false);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_font(-1);

// BACK, left - red button
draw_set_color(make_color_rgb(220, 30, 30));
draw_rectangle(24 * _sc, 22 * _sc, 214 * _sc, 88 * _sc, false);
draw_set_color(c_white);
draw_text_transformed(119 * _sc, 55 * _sc, "< BACK", 1.3 * _sc, 1.3 * _sc, 0);

// RULES, right - red button
draw_set_color(make_color_rgb(220, 30, 30));
draw_rectangle(_w - 214 * _sc, 22 * _sc, _w - 24 * _sc, 88 * _sc, false);
draw_set_color(c_white);
draw_text_transformed(_w - 119 * _sc, 55 * _sc, "RULES", 1.3 * _sc, 1.3 * _sc, 0);

// centre title - light grey bar, dark text, auto-fit so it never overflows
draw_set_color(make_color_rgb(220, 220, 220));
draw_rectangle(_w * 0.30, 18 * _sc, _w * 0.70, 92 * _sc, false);
draw_set_color(make_color_rgb(30, 30, 30));
var _ts = min(1.7 * _sc, (_w * 0.38) / max(1, string_width("CHOOSE YOUR CHARACTER!")));
draw_text_transformed(_w / 2, 55 * _sc, "CHOOSE YOUR CHARACTER!", _ts, _ts, 0);

// --- all three characters on one page, no arrows, no carousel ---
// Three big cards in a row, one per character. Left / Right moves P1/P2
// between them, Attack readies - the Step event already does that.
var _cw = 500 * _sc;
var _ch = 620 * _sc;
var _gap = 80 * _sc;
var _total_w = _n * _cw + (_n - 1) * _gap;
var _x0 = (_w - _total_w) / 2;
var _cy = 180 * _sc;

for (var i = 0; i < _n; i++) {
    var _c = global.characters[i];
    var _px = _x0 + i * (_cw + _gap);
    var _py = _cy;
    var _cx = _px + _cw / 2;
    var _ccol = panel_cols[i mod array_length(panel_cols)];
    var _p1 = (sel[0] == i);
    var _p2 = (sel[1] == i);
    var _active = (_p1 || _p2);

    // card: character colour background
    draw_set_color(_ccol);
    draw_rectangle(_px, _py, _px + _cw, _py + _ch, false);

    // the character: draw ONLY the bbox part of the sprite, scaled to fill the card.
    // (the idle sprites have huge / inconsistent canvases with the character
    //  tiny in one corner - drawing the whole sprite is why they looked tiny)
    var _spr = _c.sprite;
    var _bl = sprite_get_bbox_left(_spr);
    var _bt = sprite_get_bbox_top(_spr);
    var _br = sprite_get_bbox_right(_spr);
    var _bb = sprite_get_bbox_bottom(_spr);
    var _bw = max(1, _br - _bl);
    var _bh = max(1, _bb - _bt);
    var _csc = min((_cw * 0.92) / _bw, (_ch * 0.92) / _bh);
    var _dw = _bw * _csc;
    var _dh = _bh * _csc;
    var _dx = _cx - _dw / 2;
    var _dy = _py + _ch - 10 * _sc - _dh;
    var _frame = _active ? (floor(current_time / 120) mod sprite_get_number(_spr)) : 0;
    var _xs = _csc * _c.art_dir;
    var _draw_x = (_xs < 0) ? _dx + _dw : _dx;
    gpu_set_texfilter(false); // crisp pixel art, not blurry
    draw_sprite_part_ext(_spr, _frame, _bl, _bt, _bw, _bh, _draw_x, _dy, _xs, _csc, c_white, 1);
    gpu_set_texfilter(true);

    // dark shade at the bottom so the name reads
    draw_set_alpha(0.35);
    draw_set_color(c_black);
    draw_rectangle(_px, _py + _ch - 130 * _sc, _px + _cw, _py + _ch, false);
    draw_set_alpha(1);

    // thick coloured border on the card(s) a player is on - P1 red, P2 blue
    if (_active) {
        var _bw2 = 8 * _sc;
        var _bc = _p1 ? _pcol[0] : _pcol[1];
        draw_set_color(_bc);
        draw_rectangle(_px - _bw2, _py - _bw2, _px + _cw + _bw2, _py, false);
        draw_rectangle(_px - _bw2, _py + _ch, _px + _cw + _bw2, _py + _ch + _bw2, false);
        draw_rectangle(_px - _bw2, _py, _px, _py + _ch, false);
        draw_rectangle(_px + _cw, _py, _px + _cw + _bw2, _py + _ch, false);
        if (_p1 && _p2) {
            // both players on one card: inner blue border so both show
            draw_set_color(_pcol[1]);
            draw_rectangle(_px, _py, _px + _cw, _py + 6 * _sc, false);
            draw_rectangle(_px, _py + _ch - 6 * _sc, _px + _cw, _py + _ch, false);
        }
    }

    // P1 / P2 badges, bottom-left of the card
    for (var p = 0; p < 2; p++) {
        if (sel[p] == i) {
            // badge slot: 0 if this player is alone on the card, 1 if the
            // other player is already there - so a lone P2 badge sits
            // flush at the left edge, like P1, instead of 56px in
            var _slot = 0;
            for (var _q = 0; _q < p; _q++) if (sel[_q] == i) _slot++;
            var _bx = _px + _slot * 56 * _sc;
            draw_set_color(_pcol[p]);
            draw_triangle(_bx, _py + _ch, _bx + 52 * _sc, _py + _ch, _bx, _py + _ch - 52 * _sc, false);
            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            draw_set_color(c_white);
            draw_text_transformed(_bx + 17 * _sc, _py + _ch - 17 * _sc, string(p + 1), 1.6 * _sc, 1.6 * _sc, 0);
            if (ready[p]) {
                draw_text_outline(_cx, _py + _ch * 0.45, "P" + string(p + 1) + " READY", c_black, _pcol[p], 2 * _sc, 4 * _sc);
            }
        }
    }

    // name, big white text over the bottom of the card
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text_outline(_cx, _py + _ch - 70 * _sc, string_upper(_c.name), c_black, c_white, 2.0 * _sc, 4 * _sc);

    // white name bar under the card
    draw_set_color(make_color_rgb(235, 235, 235));
    draw_rectangle(_px, _py + _ch, _px + _cw, _py + _ch + 64 * _sc, false);
    draw_set_color(make_color_rgb(30, 30, 30));
    draw_text_transformed(_cx, _py + _ch + 32 * _sc, string_upper(_c.name), 1.4 * _sc, 1.4 * _sc, 0);
}

// --- footer: controls only, nothing else ---
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(make_color_rgb(230, 230, 230));
draw_text_transformed(_w / 2, _h - 40 * _sc, "LEFT / RIGHT: CHOOSE      ATTACK: READY      JUMP: CANCEL      ESC: BACK", 1.1 * _sc, 1.1 * _sc, 0);

// --- RULES overlay: full rules + both players' controls, from the live settings ---
// (key_name / pad_name read global.settings, so it stays right if the user rebinds keys)
if (show_rules) {
    var _k1 = global.settings.keys;
    var _k2 = global.settings.keys2;
    var _pd = global.settings.pad;

    draw_set_alpha(0.72);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _w, _h, false);
    draw_set_alpha(1);

    var _pw = 1280 * _sc;
    var _ph = 940 * _sc;
    var _px = (_w - _pw) / 2;
    var _py = (_h - _ph) / 2;
    draw_set_color(make_color_rgb(28, 18, 58));
    draw_rectangle(_px, _py, _px + _pw, _py + _ph, false);
    draw_set_color(make_color_rgb(220, 30, 30));
    draw_rectangle(_px, _py, _px + _pw, _py + 84 * _sc, false);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text_transformed(_w / 2, _py + 42 * _sc, "RULES", 1.8 * _sc, 1.8 * _sc, 0);

    var _lx = _px + 60 * _sc;
    var _rx = _px + _pw * 0.52;
    var _y = _py + 130 * _sc;
    var _lh = 40 * _sc;

    draw_set_halign(fa_left);
    draw_set_color(make_color_rgb(255, 220, 0));
    draw_text_transformed(_lx, _y, "HOW TO WIN", 1.3 * _sc, 1.3 * _sc, 0);
    _y += _lh;
    draw_set_color(c_white);
    draw_text_transformed(_lx, _y, "First to 2 rounds wins. 99 seconds a round -", 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh;
    draw_text_transformed(_lx, _y, "most HP left when time runs out takes the round.", 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh * 1.5;

    draw_set_color(make_color_rgb(255, 220, 0));
    draw_text_transformed(_lx, _y, "CONTROLS  -  PLAYER 1", 1.3 * _sc, 1.3 * _sc, 0);
    _y += _lh;
    draw_set_color(c_white);
    draw_text_transformed(_lx, _y, "MOVE: " + key_name(_k1.left) + " / " + key_name(_k1.right) + "      JUMP: " + key_name(_k1.jump) + "      CROUCH: " + key_name(_k1.down), 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh;
    draw_text_transformed(_lx, _y, "ATTACK: " + key_name(_k1.attack) + "      ATTACK 2: " + key_name(_k1.attack2) + "      ATTACK 3: " + key_name(_k1.attack3), 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh;
    draw_text_transformed(_lx, _y, "BLOCK: hold AWAY from your opponent      LOW ATTACK: DOWN + ATTACK", 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh * 1.5;

    draw_set_color(make_color_rgb(255, 220, 0));
    draw_text_transformed(_lx, _y, "CONTROLS  -  PLAYER 2", 1.3 * _sc, 1.3 * _sc, 0);
    _y += _lh;
    draw_set_color(c_white);
    draw_text_transformed(_lx, _y, "MOVE: " + key_name(_k2.left) + " / " + key_name(_k2.right) + "      JUMP: " + key_name(_k2.jump) + "      CROUCH: " + key_name(_k2.down), 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh;
    draw_text_transformed(_lx, _y, "ATTACK: " + key_name(_k2.attack) + "      ATTACK 2: " + key_name(_k2.attack2) + "      ATTACK 3: " + key_name(_k2.attack3), 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh;
    draw_text_transformed(_lx, _y, "BLOCK: hold AWAY from your opponent      LOW ATTACK: DOWN + ATTACK", 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh * 1.5;

    draw_set_color(make_color_rgb(255, 220, 0));
    draw_text_transformed(_lx, _y, "GAMEPAD", 1.3 * _sc, 1.3 * _sc, 0);
    _y += _lh;
    draw_set_color(c_white);
    draw_text_transformed(_lx, _y, "MOVE: D-PAD      JUMP: " + pad_name(_pd.jump) + "      ATTACK: " + pad_name(_pd.attack) + "      ATTACK 2: " + pad_name(_pd.attack2) + "      ATTACK 3: " + pad_name(_pd.attack3), 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh * 1.5;

    draw_set_color(make_color_rgb(255, 220, 0));
    draw_text_transformed(_lx, _y, "SPECIALS  (Forward / Back are toward / away from your opponent)", 1.3 * _sc, 1.3 * _sc, 0);
    _y += _lh;
    draw_set_color(c_white);
    draw_text_transformed(_lx, _y, "ZARETH: Attack chains into a 2nd hit - press Attack again after it lands.", 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh;
    draw_text_transformed(_lx, _y, "KAIRO:  RUSH - Down, Forward, Attack 2  |  BREAKER - Back, Down, Forward, Attack 3", 1.15 * _sc, 1.15 * _sc, 0);
    _y += _lh;
    draw_text_transformed(_lx, _y, "HENZO:  SKY STRIKE - Down, Forward, Attack", 1.15 * _sc, 1.15 * _sc, 0);

    draw_set_halign(fa_center);
    draw_set_color(make_color_rgb(200, 200, 200));
    draw_text_transformed(_w / 2, _py + _ph - 36 * _sc, "ESC / F1 / CLICK: CLOSE", 1.1 * _sc, 1.1 * _sc, 0);
    draw_set_halign(fa_left);
}


draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
draw_set_font(-1);
