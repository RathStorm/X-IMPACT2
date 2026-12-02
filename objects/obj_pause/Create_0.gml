options = ["Resume", "Character Select", "Main Menu", "Quit Game"];
confirm_text = [
    "",
    "Leave the match and go back to character select?",
    "Give up and return to the main menu?",
    "Quit the game?"
];

selected = 0;
paused = false;
confirming = false;
confirm_choice = 0; // 0 = No, 1 = Yes
snapshot = -1;

resume = function() {
    paused = false;
    confirming = false;
    if (sprite_exists(snapshot)) { sprite_delete(snapshot); snapshot = -1; }
    instance_activate_all();
    audio_resume_all();
};

leave = function(_room) {
    if (sprite_exists(snapshot)) { sprite_delete(snapshot); snapshot = -1; }
    instance_activate_all();
    audio_stop_all();
    room_goto(_room);
};