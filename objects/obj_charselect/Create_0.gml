// panel colours FIRST - Draw reads panel_cols, so this must exist
// even if anything below this line fails in Create.
panel_cols = [
    make_color_rgb(235, 170, 35),   // gold
    make_color_rgb(80, 0, 20),     // darker wine red
    make_color_rgb(60, 95, 205),    // blue
    make_color_rgb(40, 170, 120),   // green
    make_color_rgb(150, 60, 200)    // purple
];

if (!variable_global_exists("settings")) settings_load();

characters_init();

// guard against a stale / short global.p_char left over from another room
if (!variable_global_exists("p_char") || !is_array(global.p_char) || array_length(global.p_char) < 2) global.p_char = [0, 1];

sel   = [global.p_char[0], global.p_char[1]];
ready = [false, false];
go_timer = 40;
show_rules = false;   // RULES overlay open/closed
global.wins = [0, 0];
