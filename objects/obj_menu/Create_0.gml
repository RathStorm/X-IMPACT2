if (!variable_global_exists("settings")) settings_load();
characters_init();
options = ["Play", "Options", "Quit"];
selected = 0;
// ---- title music: loop the song, only if it is not already playing ----
if (!audio_is_playing(Intro)) global.title_music = audio_play_sound(Intro, 1, true);
