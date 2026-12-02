if (!variable_global_exists("settings")) settings_load();

tabs = ["DISPLAY", "AUDIO", "P1 KEYBOARD", "P2 KEYBOARD", "CONTROLLER"];

actions = [
    { id: "left",    label: "MOVE LEFT  (HOLD BACK TO BLOCK)" },
    { id: "right",   label: "MOVE RIGHT  (HOLD BACK TO BLOCK)" },
    { id: "jump",    label: "JUMP" },
    { id: "down",    label: "CROUCH  (BACK + DOWN = LOW BLOCK)" },
    { id: "attack",  label: "ATTACK 1" },
    { id: "attack2", label: "ATTACK 2" },
    { id: "attack3", label: "ATTACK 3" },
    { id: "attack4", label: "ATTACK 4" },
    { id: "attack5", label: "ATTACK 5" }
];

display_names = ["WINDOWED", "FULLSCREEN", "BORDERLESS WINDOWED"];

pad_list = [gp_face1, gp_face2, gp_face3, gp_face4, gp_shoulderl, gp_shoulderr, gp_shoulderlb, gp_shoulderrb,
            gp_select, gp_start, gp_stickl, gp_stickr, gp_padu, gp_padd, gp_padl, gp_padr];

// the rows shown on each tab
build_rows = function(_t) {
    var _r = [];
    if (_t == 0) {
        array_push(_r, { type: "display" });
        array_push(_r, { type: "moves" });
    } else if (_t == 1) {
        array_push(_r, { type: "volume" });
    } else {
        if (_t == 4) array_push(_r, { type: "pad_side" });
        var _grp = (_t == 2) ? "keys" : ((_t == 3) ? "keys2" : "pad");
        for (var i = 0; i < array_length(actions); i++) {
            array_push(_r, { type: "bind", grp: _grp, action: actions[i].id, label: actions[i].label });
        }
        array_push(_r, { type: "reset", grp: _grp, label: "RESET TO DEFAULT" });
    }
    return _r;
};

// give an action a new key/button; if another action already used it, swap them
assign_bind = function(_grp, _action, _val) {
    var _g = global.settings[$ _grp];
    var _old = _g[$ _action];
    var _names = variable_struct_get_names(_g);
    for (var i = 0; i < array_length(_names); i++) {
        var _n = _names[i];
        if (_n != _action && _g[$ _n] == _val) _g[$ _n] = _old;
    }
    _g[$ _action] = _val;
    settings_save();
};

tab = 0;
rows = build_rows(tab);
sel = 0;
rebinding = false;
bind_wait = 0;