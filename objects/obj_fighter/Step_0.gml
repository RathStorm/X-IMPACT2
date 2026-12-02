// ---- hit-stop: freeze both fighters briefly when a hit lands ----
if (variable_global_exists("hitstop") && global.hitstop > 0) exit;

// ---- find opponent ----
opponent = noone;
with (obj_fighter) {
    if (id != other.id) other.opponent = id;
}

var _fight = variable_global_exists("fight_active") ? global.fight_active : true;
var _on_ground = (y >= ground_y);

step_n++;

// ---- always face the opponent (turns around when they cross) ----
if (instance_exists(opponent) && (state == "idle" || state == "block" || state == "crouch")) {
    if (opponent.x > x) facing = 1;
    else if (opponent.x < x) facing = -1;
}

// ---- direction inputs relative to the opponent ----
var _back_a = (facing == 1) ? "left"  : "right";
var _fwd_a  = (facing == 1) ? "right" : "left";
var _back   = _fight && input_check(_back_a, player);
var _down   = _fight && input_check("down", player);

// ---- record presses (directions first, buttons last) ----
if (_fight) {
    if (input_pressed("down", player)) array_push(input_log, { a: "down", t: step_n });
    if (input_pressed(_back_a, player)) {
        array_push(input_log, { a: "back", t: step_n });
        back_tap = step_n;
        try_dash(-facing);
    }
    if (input_pressed(_fwd_a, player)) {
        array_push(input_log, { a: "forward", t: step_n });
        try_dash(facing);
    }

    for (var _t = 0; _t < array_length(tracked); _t++) {
        if (input_pressed(tracked[_t], player)) array_push(input_log, { a: tracked[_t], t: step_n });
    }
}
while (array_length(input_log) > 0 && step_n - input_log[0].t > 40) array_delete(input_log, 0, 1);

if (combo_timer > 0) combo_timer--; else combo_count = 0;

if (attack_cooldown > 0) attack_cooldown--;
if (dash_cd > 0) dash_cd--;
if (block_cd > 0) block_cd--;
if (flash > 0) flash--;
if (spark_timer > 0) spark_timer--;

// ---- state machine ----
switch (state) {

    case "idle":
        // smooth movement: speed up and slow down gradually instead of stopping dead
        var _move = 0;
        if (_fight) _move = (input_check("right", player) ? 1 : 0) - (input_check("left", player) ? 1 : 0);
        hsp = clamp(hsp + _move * 0.7, -move_speed, move_speed);
        if (_move == 0) hsp *= 0.65;
        if (abs(hsp) < 0.1) hsp = 0;
        if (_fight) {
            if (_on_ground && _back && block_cd <= 0 && threat_near()) {
                enter_block(_down);                       // hold back = block
            } else if (_on_ground && _down) {
                state = "crouch";
                crouch_timer = 0;
            } else {
                if (input_pressed("jump", player) && _on_ground) vsp = -jump_force;

                if (_on_ground && attack_cooldown <= 0) {
                    var _sp = check_special();            // motion / button specials first
                    if (!is_undefined(_sp)) {
                        begin_move(_sp);
                    } else {
                        var _atk_n = get_attack_press();
                        if (_atk_n > 0) start_attack(_atk_n);
                    }
                }
            }
        }
    break;

    case "dash":
        hsp = dash_dir * move_speed * 2.2;
        dash_timer--;
        if (_fight && input_pressed("jump", player) && _on_ground) {
            vsp = -jump_force;
            state = "idle";
        } else if (_fight && attack_cooldown <= 0) {
            var _dsp = check_special();
            if (!is_undefined(_dsp)) {
                begin_move(_dsp);
            } else {
                var _datk = get_attack_press();
                if (_datk > 0) start_attack(_datk);
            }
        }
        if (state == "dash" && dash_timer <= 0) state = "idle";
    break;

    case "crouch":
        hsp = 0;
        crouch_timer++;
        if (!_down || !_fight) {
            state = "idle";
        } else if (_back && block_cd <= 0 && threat_near()) {
            enter_block(true);                            // back + down = low block
        } else if (attack_cooldown <= 0) {
            var _csp2 = check_special();
            if (!is_undefined(_csp2)) {
                begin_move(_csp2);
            } else {
                var _lk = get_attack_press();
                if (_lk > 0) start_low_attack(_lk);       // down + attack = low attack
            }
        }
    break;

    case "block":
        hsp *= 0.8;
        block_timer++;
        block_low = _down;
        if (parry_timer > 0) parry_timer--;

        if (threat_near()) block_hold = 15; else block_hold--;

        var _cs = undefined;
        var _cn = 0;
        if (parry_timer > 0 && _fight) {
            _cs = check_special();
            _cn = get_attack_press();
        }

        if (!is_undefined(_cs)) {
            begin_move(_cs);
        } else if (_cn > 0) {
            if (_down) start_low_attack(_cn); else start_attack(_cn);
        } else if (!_fight || !_back || block_hold <= 0) {
            state = _down ? "crouch" : "idle";
            crouch_timer = 0;
            block_timer = 0;
            parry_timer = 0;
            block_cd = 10;
        }
    break;

    case "attack":
        hsp = 0;
        attack_timer++;

        // cancel into a special
        var _csp = _fight ? check_special() : undefined;
        if (!is_undefined(_csp) && _csp != cur_attack) {
            begin_move(_csp);
        } else {
            // remember a chain press that comes slightly early
            if (_fight && cur_attack.next > 0 && attack_pressed(1)) chain_queued = true;

            // the hit lands
            if (attack_timer >= cur_attack.hit && !hit_done) {
                hit_done = true;
                if (instance_exists(opponent) && opponent.state != "dead") {
                    var _dx = opponent.x - x;
                    var _whiff = (cur_attack.height == "high" && opponent.is_crouching());
                    if (!_whiff && sign(_dx) == facing && abs(_dx) <= cur_attack.reach && abs(opponent.y - y) <= reach_y) {
                        var _dmg = damage * cur_attack.mult * max(0.5, 1 - 0.1 * combo_count);
                        var _hp0 = opponent.hp;
                        opponent.take_hit(_dmg, facing, id, cur_attack.height);
                        if (opponent.hp < _hp0) {
                            hit_landed = true;
                            combo_count++;
                            combo_timer = 90;
                            // hit-stop + spark: freeze the action briefly and mark the hit
                            global.hitstop = (cur_attack.mult >= 1.9) ? 8 : 4;
                            spark_x = opponent.x;
                            spark_y = opponent.y - 120;
                            spark_timer = 8;
                        }
                    }
                }
            }

            // combo: continue the chain after a successful hit
            if (hit_done && hit_landed && chain_queued && cur_attack.next > 0) {
                start_attack(cur_attack.next);
            } else if (attack_timer >= cur_attack.len) {
                state = "idle";
                attack_timer = 0;
                attack_cooldown = cur_attack.cd;
                chain_queued = false;
            }
        }
    break;

    case "hurt":
        hurt_timer--;
        hsp *= 0.85;
        if (hurt_timer <= 0) state = "idle";
    break;

    case "dead":
        hsp *= 0.85;
        dead_timer++;
        attack_timer = 0;
        hurt_timer = 0;
        state = "dead";
    break;
}

// ---- physics ----
vsp += grav;
y += vsp;
if (y >= ground_y) {
    y = ground_y;
    vsp = 0;
}
x += hsp;

// ---- keep fighters apart on the ground (they can still jump over each other) ----
if (instance_exists(opponent) && y >= ground_y - 1 && opponent.y >= opponent.ground_y - 1) {
    var _sep = x - opponent.x;
    if (abs(_sep) < min_gap) {
        var _push = (min_gap - abs(_sep)) * 0.5;
        var _dd = (_sep == 0) ? -facing : sign(_sep);
        x += _dd * _push;
    }
}

x = clamp(x, 80, room_width - 80);

// ---- choose animation ----
var _want = "idle";
if (state == "attack") _want = "attack";
else if (state == "hurt") _want = "hurt";
else if (state == "dead") _want = "dead";
else if (state == "block") _want = (parry_timer > 0) ? "parry" : (block_low ? "crouch" : "block");
else if (state == "crouch") _want = "crouch";
else if (y < ground_y)    _want = "jump";
else if (hsp != 0)        _want = "walk";

if (_want != anim) {
    anim = _want;
    sprite_index = (anim == "attack") ? cur_attack.sprite : anims[$ anim];
    image_index = 0;
}

// ---- play animation ----
var _n = sprite_get_number(sprite_index);
switch (anim) {
    case "attack":
        image_speed = 0;
        image_index = clamp(attack_timer / cur_attack.len, 0, 0.99) * _n;
    break;
    case "hurt":
        image_speed = 0;
        image_index = clamp(1 - hurt_timer / hurt_len, 0, 0.99) * _n;
    break;
    case "dead":
        image_speed = 0;
        image_index = min(dead_timer / 8, dead_hold);
    break;
    case "block":
        image_speed = 0;
        image_index = min(block_timer / 4, _n - 1);
    break;
    case "crouch":
        image_speed = 0;
        image_index = min(((state == "crouch") ? crouch_timer : block_timer) / 4, _n - 1);
    break;
    case "parry":
        image_speed = 0;
        image_index = clamp(1 - parry_timer / 14, 0, 0.99) * _n;
    break;
    default:
        // walk animation speeds up with the fighter, so the feet match the movement
        image_speed = (anim == "walk") ? clamp(abs(hsp) / move_speed, 0.3, 1) : 1;
    break;
}