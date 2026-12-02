characters_init();
var _c = global.characters[global.p_char[player - 1]];

anims = _c.anims;
attacks = _c.attacks;
low_attacks = _c.low_attacks;
specials = _c.specials;
cur_attack = attacks[0];
anim = "idle";
sprite_index = anims.idle;
image_index = 0;

// Stats from the character
move_speed = 2 + _c.speed;
jump_force = 9 + _c.jump * 1.2;
damage     = 4 + _c.power * 2;
max_hp     = 100;
hp         = max_hp;

// Physics
hsp = 0;
vsp = 0;
grav = 0.7;
ground_y = y;

// Facing: 1 = looking right, -1 = looking left
facing = (player == 1) ? 1 : -1;

// Direction the art was drawn in: 1 = faces right, -1 = faces left
var _d = _c.art_dir;
anim_faces = { idle:_d, walk:_d, jump:_d, attack:_d, hurt:_d, dead:_d, block:_d, parry:_d, crouch:_d };

draw_scale = _c.scale;

// dark outline for characters that need it (Henzo the chicken, white on a bright sky)
draw_outline = variable_struct_exists(_c, "outline") ? _c.outline : false;
reach_y    = 140;
min_gap    = 90;
tag_h      = 210;

dead_hold = (_c.dead_hold < 0) ? sprite_get_number(anims.dead) - 1 : _c.dead_hold;

state = "idle";
attack_timer = 0;
attack_cooldown = 0;
hit_done = false;
hit_landed = false;
chain_queued = false;
hurt_timer = 0;
hurt_len = 15;
dead_timer = 0;
block_timer = 0;
block_cd = 0;
block_hold = 0;
block_low = false;
crouch_timer = 0;
parry_timer = 0;
parry_window = 8;
back_tap = -999;

// double-tap dash (keyboard A/D, D-pad, or stick flick left/right)
dash_timer = 0;
dash_dir = 0;
dash_cd = 0;
dash_tap_dir = 0;
dash_tap_step = -999;
flash = 0;
spark_x = 0;
spark_y = 0;
spark_timer = 0;
opponent = noone;

// combo counter
combo_count = 0;
combo_timer = 0;

// button press history (for motion + button specials)
input_log = [];
step_n = 0;
tracked = ["attack", "attack2", "attack3", "attack4", "attack5", "jump"];

pattern_match = function(_pattern, _window, _ordered) {
    var _len = array_length(_pattern);
    var _n = array_length(input_log);
    if (_n == 0) return false;
    if (input_log[_n - 1].t != step_n) return false;

    if (_ordered) {
        if (input_log[_n - 1].a != _pattern[_len - 1]) return false;
        var _idx = _len - 1;
        for (var i = _n - 1; i >= 0 && _idx >= 0; i--) {
            if (step_n - input_log[i].t > _window) break;
            if (input_log[i].a == _pattern[_idx]) _idx--;
        }
        return (_idx < 0);
    } else {
        var _last_ok = false;
        for (var p = 0; p < _len; p++) {
            if (input_log[_n - 1].a == _pattern[p]) _last_ok = true;
        }
        if (!_last_ok) return false;
        for (var p2 = 0; p2 < _len; p2++) {
            var _found = false;
            for (var j = _n - 1; j >= 0; j--) {
                if (step_n - input_log[j].t > _window) break;
                if (input_log[j].a == _pattern[p2]) { _found = true; break; }
            }
            if (!_found) return false;
        }
        return true;
    }
};

check_special = function() {
    for (var i = 0; i < array_length(specials); i++) {
        var _s = specials[i];
        if (pattern_match(_s.pattern, _s.window, _s.ordered)) return _s;
    }
    return undefined;
};

attack_pressed = function(_n) {
    return input_pressed((_n == 1) ? "attack" : "attack" + string(_n), player);
};

get_attack_press = function() {
    for (var i = 1; i <= array_length(attacks); i++) {
        if (attack_pressed(i)) return i;
    }
    return 0;
};

begin_move = function(_mv) {
    cur_attack = _mv;
    state = "attack";
    attack_timer = 0;
    hit_done = false;
    hit_landed = false;
    chain_queued = false;
    hsp = 0;
    parry_timer = 0;
    anim = "";   // forces the sprite to switch
};

start_attack = function(_n) {
    begin_move(attacks[_n - 1]);
};

start_low_attack = function(_n) {
    begin_move(low_attacks[min(_n, array_length(low_attacks)) - 1]);
};

is_crouching = function() {
    return (state == "crouch") || (state == "block" && block_low);
};

threat_near = function() {
    if (!instance_exists(opponent)) return false;
    if (opponent.state != "attack") return false;
    var _dx = x - opponent.x;
    if (sign(_dx) != opponent.facing) return false;
    return abs(_dx) <= opponent.cur_attack.reach + 60;
};

enter_block = function(_low) {
    state = "block";
    block_timer = 0;
    parry_timer = 0;
    block_hold = 15;
    block_low = _low;
};

// double-tap left/right = dash. _dir is the screen direction of the tap.
// Two taps the same way within 20 steps (1/3 second) start a dash.
try_dash = function(_dir) {
    if (step_n - dash_tap_step <= 20 && dash_tap_dir == _dir && dash_cd <= 0 && state == "idle") {
        state = "dash";
        dash_dir = _dir;
        dash_timer = 14;
        dash_cd = 34;
        dash_tap_step = -999;
    } else {
        dash_tap_dir = _dir;
        dash_tap_step = step_n;
    }
};

stun = function(_steps) {
    if (state == "dead") return;
    state = "hurt";
    hurt_timer = _steps;
    hurt_len = _steps;
    hsp = -facing * 4;
    attack_timer = 0;
    block_timer = 0;
    parry_timer = 0;
    combo_count = 0;
    chain_queued = false;
};

take_hit = function(_dmg, _dir, _atk = noone, _height = "mid") {
    if (state == "dead") return;

    // blocking: back blocks high + mid, back + down blocks low + mid
    if (state == "block" && facing == -_dir) {
        var _blocked = false;
        if (_height == "mid") _blocked = true;
        else if (_height == "high") _blocked = !block_low;
        else if (_height == "low") _blocked = block_low;

        if (_blocked) {
            if (step_n - back_tap <= parry_window) {
                parry_timer = 14;
                hsp = _dir * 1;
                if (instance_exists(_atk)) _atk.stun(30);
            } else {
                hsp = _dir * 3;
            }
            return;
        }
    }

    hp = max(0, hp - _dmg);
    hsp = _dir * 6;
    flash = 6;
    attack_timer = 0;
    block_timer = 0;
    parry_timer = 0;
    combo_count = 0;
    combo_timer = 0;
    chain_queued = false;
    if (hp <= 0) {
        state = "dead";
        dead_timer = 0;
    } else {
        state = "hurt";
        hurt_timer = 24;
        hurt_len = 24;
    }
};