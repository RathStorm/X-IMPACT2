if (!paused) exit;

var _w = display_get_gui_width();
var _h = display_get_gui_height();

// --- Frozen frame of the match, darkened ---
if (sprite_exists(snapshot)) draw_sprite_stretched(snapshot, 0, 0, 0, _w, _h);
draw_set_alpha(0.75);
draw_set_color(make_color_rgb(10, 0, 0));
draw_rectangle(0, 0, _w, _h, false);
draw_set_alpha(1);

// --- Title ---
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(c_white);
draw_text_transformed(_w / 2, _h * 0.22, "PAUSED", 2, 2, 0);

// --- Options ---
var _pl = _w * 0.32;
var _pr = _w * 0.68;
for (var i = 0; i < array_length(options); i++) {
    var _y = _h * 0.36 + i * 50;
    var _sel = (i == selected);

    if (_sel) {
        draw_set_alpha(0.45);
        draw_set_color(make_color_rgb(120, 15, 15));
        draw_rectangle(_pl, _y - 20, _pr, _y + 20, false);
        draw_set_alpha(1);
    }
    draw_set_color(_sel ? c_white : c_ltgray);
    draw_text(_w / 2, _y, options[i]);
}

// --- Confirm box ---
if (confirming) {
    var _bx1 = _w * 0.25;
    var _bx2 = _w * 0.75;
    var _by1 = _h * 0.36;
    var _by2 = _h * 0.66;

    draw_set_color(c_black);
    draw_rectangle(_bx1, _by1, _bx2, _by2, false);
    draw_set_color(make_color_rgb(190, 30, 30));
    draw_rectangle(_bx1, _by1, _bx2, _by2, true);

    draw_set_color(c_white);
    draw_text(_w / 2, _by1 + 55, confirm_text[selected]);

    var _no_col  = (confirm_choice == 0) ? c_yellow : c_ltgray;
    var _yes_col = (confirm_choice == 1) ? c_yellow : c_ltgray;
    draw_set_color(_no_col);
    draw_text(_w / 2 - 80, _by2 - 60, "No");
    draw_set_color(_yes_col);
    draw_text(_w / 2 + 80, _by2 - 60, "Yes");

    draw_set_color(c_gray);
    draw_text(_w / 2, _by2 - 25, "Left / Right  Choose      Enter  Confirm      Esc  Cancel");
} else {
    draw_set_color(c_gray);
    draw_text(_w / 2, _h - 40, "Up / Down  Choose      Enter  Select      Esc  Resume");
}

// --- Reset draw state ---
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);