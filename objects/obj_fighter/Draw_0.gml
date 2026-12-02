// ---- colour ----
// default colours: no tint, so Player 2 looks exactly like the character art
var _col = c_white;

if (flash > 0) _col = c_red;
else if (state == "block") _col = (parry_timer > 0) ? make_color_rgb(255, 240, 140) : make_color_rgb(190, 220, 255);

// ---- squash a little when crouching with a character that has no crouch sprite ----
var _ys = draw_scale;
if (anim == "crouch" && sprite_index == anims.idle) _ys = draw_scale * 0.8;
if (state == "attack" && cur_attack.height == "low") _ys = draw_scale * 0.88;

var _f = anim_faces[$ anim];
// crisp pixel art: with filtering on, the blown-up pixel art smears into a blur
gpu_set_texfilter(false);

// ---- dark outline so the white chicken reads against the bright sky ----
if (draw_outline) {
    for (var _ox = -1; _ox <= 1; _ox++) for (var _oy = -1; _oy <= 1; _oy++) {
        if (_ox == 0 && _oy == 0) continue;
        draw_sprite_ext(sprite_index, image_index, x + _ox * 3, y + _oy * 3, facing * _f * draw_scale, _ys, 0, c_black, 1);
    }
}

draw_sprite_ext(sprite_index, image_index, x, y, facing * _f * draw_scale, _ys, 0, _col, 1);
gpu_set_texfilter(true);

// ---- hit spark: starburst where the last hit landed ----
if (spark_timer > 0) {
    draw_set_alpha(0.9);
    draw_set_color(make_color_rgb(255, 220, 60));
    for (var _i = 0; _i < 8; _i++) {
        var _sa = _i * 45 + 22;
        draw_line_width(spark_x, spark_y, spark_x + lengthdir_x(14 + spark_timer * 4, _sa), spark_y + lengthdir_y(14 + spark_timer * 4, _sa), 3);
    }
    draw_circle(spark_x, spark_y, 5 + spark_timer * 2, false);
    draw_set_alpha(1);
}

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// ---- special move name flashes above the fighter ----
if (state == "attack" && variable_struct_exists(cur_attack, "name") && attack_timer < 45) {
    draw_text_outline(x, y - tag_h - 50, cur_attack.name, c_black, make_color_rgb(255, 220, 60), 2.5, 3);
}

// ---- P1 / P2 tag above the fighter ----
if (state != "dead") {
    var _tc = (player == 1) ? make_color_rgb(220, 50, 50) : make_color_rgb(60, 130, 230);
    var _ty = y - tag_h;

    draw_text_outline(x, _ty, "P" + string(player), _tc, c_white, 2, 2);

    draw_set_color(_tc);
    draw_triangle(x - 10, _ty + 18, x + 10, _ty + 18, x, _ty + 32, false);
}

draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);