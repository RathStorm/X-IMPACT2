function characters_init() {
    if (variable_global_exists("characters") && variable_global_exists("p_char")) exit;
    global.p_char = [0, 1];

    var _c1_anims = {
        idle: spr_c1_idle, walk: spr_c1_run, jump: spr_c1_jump,
        attack: spr_c1_attack1, hurt: spr_c1_hurt, dead: spr_c1_hurt,
        block: spr_c1_idle, parry: spr_c1_idle, crouch: spr_c1_idle
    };
    var _c2_anims = {
        idle: spr_c2_idle, walk: spr_c2_run, jump: spr_c2_jump,
        attack: spr_c2_attack1, hurt: spr_c2_hurt, dead: spr_c2_hurt,
        block: spr_c2_guard, parry: spr_c2_guard2, crouch: spr_c2_crouch
    };
    var _c3_anims = {
        idle: spr_c3_idle, walk: spr_c3_walking, jump: spr_c3_jump,
        attack: spr_c3_attack4, hurt: spr_c3_hurt, dead: spr_c3_hurt,
        block: spr_c3_idle, parry: spr_c3_gothit, crouch: spr_c3_lowhit
    };

    // height: "high" (overhead, whiffs on a crouching player), "mid", "low" (must be crouch-blocked)
    var _c1_attacks = [
        { sprite: spr_c1_attack1, mult: 1.0, len: 20, hit: 8,  reach: 150, cd: 12, next: 2, height: "mid" },
        { sprite: spr_c1_attack2, mult: 1.3, len: 24, hit: 10, reach: 160, cd: 16, next: 0, height: "mid" }
    ];
    var _c1_low = [
        { sprite: spr_c1_attack1, mult: 0.8, len: 22, hit: 9, reach: 140, cd: 14, next: 0, height: "low" }
    ];

    var _c2_attacks = [
        { sprite: spr_c2_attack1, mult: 0.8, len: 18, hit: 7,  reach: 140, cd: 8,  next: 2, height: "mid"  },
        { sprite: spr_c2_attack2, mult: 1.0, len: 22, hit: 9,  reach: 150, cd: 10, next: 3, height: "mid"  },
        { sprite: spr_c2_attack3, mult: 1.3, len: 26, hit: 11, reach: 160, cd: 14, next: 0, height: "high" }
    ];
    var _c2_low = [
        { sprite: spr_c2_attack1, mult: 0.7, len: 20, hit: 8,  reach: 140, cd: 12, next: 0, height: "low" },
        { sprite: spr_c2_attack2, mult: 0.9, len: 24, hit: 10, reach: 150, cd: 14, next: 0, height: "low" },
        { sprite: spr_c2_attack3, mult: 1.1, len: 28, hit: 12, reach: 160, cd: 16, next: 0, height: "low" }
    ];
    var _c2_specials = [
        { name: "RUSH",    pattern: ["down", "forward", "attack2"], ordered: true, window: 30,
          sprite: spr_c2_attack4, mult: 1.9, len: 32, hit: 14, reach: 170, cd: 18, next: 0, height: "mid" },
        { name: "BREAKER", pattern: ["back", "down", "forward", "attack3"], ordered: true, window: 36,
          sprite: spr_c2_attack5, mult: 2.4, len: 40, hit: 18, reach: 190, cd: 28, next: 0, height: "high" }
    ];

    var _c3_attacks = [
        { sprite: spr_c3_attack4, mult: 1.2, len: 28, hit: 12, reach: 160, cd: 16, next: 0, height: "mid" }
    ];
    var _c3_low = [
        { sprite: spr_c3_attack4, mult: 1.0, len: 30, hit: 13, reach: 150, cd: 18, next: 0, height: "low" }
    ];
    var _c3_specials = [
        { name: "SKY STRIKE", pattern: ["down", "forward", "attack"], ordered: true, window: 30,
          sprite: spr_c3_fly, mult: 2.2, len: 36, hit: 16, reach: 180, cd: 24, next: 0, height: "high" }
    ];

    global.characters = [
        { name:"Zareth", sprite: spr_c1_idle, anims:_c1_anims, attacks:_c1_attacks, low_attacks:_c1_low, specials:[], desc:"A balanced fighter.",
          speed:3, power:3, jump:3, head_x:50, head_y:56, head_size:28,
          scale:2.3, art_dir:1, dead_hold:3, portrait_scale:1 },

        { name:"Kairo", sprite: spr_c2_idle, anims:_c2_anims, attacks:_c2_attacks, low_attacks:_c2_low, specials:_c2_specials, desc:"Fast but hits lightly.",
          speed:5, power:2, jump:3, head_x:0, head_y:0, head_size:40,
          scale:2.3, art_dir:1, dead_hold:-1, portrait_scale:1 },

        { name:"Henzo", sprite: spr_c3_idle, anims:_c3_anims, attacks:_c3_attacks, low_attacks:_c3_low, specials:_c3_specials, desc:"Slow but hits very hard.",
          speed:2, power:5, jump:2, head_x:0, head_y:0, head_size:160,
          scale:1.25, art_dir:1, dead_hold:1, outline:true, portrait_scale:1 }
    ];
}