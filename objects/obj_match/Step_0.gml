// hit-stop countdown: the fighters freeze while this is above 0
if (global.hitstop > 0) global.hitstop--;

switch (state) {
    case "intro":
        global.fight_active = false;
        timer--;
        if (timer <= 0) {
            state = "fight";
            global.fight_active = true;
        }
        break;

    case "fight":
        // safety net: Draw guards p1/p2, Step did not - a missing fighter crashed here on p1.hp
        if (!instance_exists(p1) || !instance_exists(p2)) {
            spawn();
            state = "intro";
            timer = 150;
            break;
        }
        round_timer--;
        var _over = (p1.hp <= 0 || p2.hp <= 0 || round_timer <= 0);
        if (_over) {
            ko_text = (round_timer <= 0 && p1.hp > 0 && p2.hp > 0) ? "TIME UP" : "K.O.";
            winner = 0;
            if (p1.hp > p2.hp) winner = 1;
            else if (p2.hp > p1.hp) winner = 2;

            if (winner == 0) ko_text = "DRAW";

            if (ko_text == "K.O." && winner > 0) {
                var _w = (winner == 1) ? p1 : p2;
                if (_w.hp >= _w.max_hp) ko_text = "PERFECT";
            }

            if (winner > 0) global.wins[winner - 1]++;
            global.fight_active = false;
            state = "ko";
            timer = 150;
        }
        break;

    case "ko":
        timer--;
        if (timer <= 0) {
            if (winner > 0 && global.wins[winner - 1] >= rounds_to_win) {
                state = "end";
                timer = 45;
            } else {
                round_no++;
                spawn();
                state = "intro";
                timer = 150;
            }
        }
        break;

    case "end":
        timer--;
        if (timer > 0) break;
        var _u  = keyboard_check_pressed(vk_up)   || keyboard_check_pressed(ord("W")) || pad_any_pressed(gp_padu);
        var _d  = keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")) || pad_any_pressed(gp_padd);
        var _ok = keyboard_check_pressed(vk_enter) || pad_any_pressed(gp_face1);
        end_sel = (end_sel + _d - _u + array_length(end_options)) mod array_length(end_options);
        if (_ok) {
            switch (end_sel) {
                case 0: global.wins = [0, 0]; room_restart(); break;
                case 1: audio_stop_sound(snd_fight); room_goto(RM_charselect); break;
                case 2: audio_stop_sound(snd_fight); room_goto(RM_menu); break;
            }
        }
        break;
}