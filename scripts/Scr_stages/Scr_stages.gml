function stages_init() {
    if (variable_global_exists("stages")) exit;

    global.stage = 0;
    global.stages = [
        { name: "FAIRY TAIL GUILD", room: rm_stage1, preview: Spr_whole, ground: -260 },
        { name: "DOJO",             room: rm_dojo,   preview: Spr_dojo,  ground: -120 }
    ];
}