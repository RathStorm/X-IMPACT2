if (!variable_global_exists("characters")) characters_init();

// Child objects set this before calling event_inherited()
if (!variable_instance_exists(id, "player")) player = 1;

hsp = 0;
vsp = 0;
grv = 0.5;

// Pull this fighter's data from the character select
var _c = global.characters[global.p_char[player - 1]];
sprite_index = _c.sprite;

// Stats are on a 1-5 scale in your select screen.
// These formulas give walksp = 4 and jumpsp = -10 at a stat of 3.
walksp = 1 + _c.speed;
jumpsp = -(7 + _c.jump);

// Who am I fighting? (used for facing)
opponent = (player == 1) ? obj_player2 : obj_player1;