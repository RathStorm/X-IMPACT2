global.hitstop = 0;   // hit-stop timer: while above 0 the fighters freeze

// fight music: "Epic Boss Battle" by Rafael Krux (FreePD, public domain) - loops for the whole match
if (!audio_is_playing(snd_fight)) audio_play_sound(snd_fight, 0, true);
p1 = noone;
p2 = noone;

characters_init();
if (!variable_global_exists("wins")) global.wins = [0, 0];
global.fight_active = false;

ground_y = room_height - 100;   // raise or lower to place the feet on the floor
rounds_to_win = 2;
fps_ref = game_get_speed(gamespeed_fps);

state = "intro";
timer = 150;
round_no = 1;
round_timer = 99 * fps_ref;
winner = 0;
ko_text = "K.O.";
end_options = ["Rematch", "Character Select", "Main Menu"];
end_sel = 0;

spawn = function() {
    with (obj_fighter) instance_destroy();
    p1 = noone;
    p2 = noone;
    p1 = instance_create_depth(room_width * 0.3, ground_y, -100, obj_fighter, { player: 1 });
    p2 = instance_create_depth(room_width * 0.7, ground_y, -100, obj_fighter, { player: 2 });
    round_timer = 99 * fps_ref;
};

spawn();