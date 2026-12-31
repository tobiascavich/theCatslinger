// Atualiza máquina de fases do Duelo QTE e cooldowns da arma equipada
global.duel.update();
if (!global.duel.is_active()) {
    global.weapons.update();
}

if (slowmo_timer > 0) {
    slowmo_timer--;
    if (slowmo_timer <= 0) {
        game_set_speed(global.cfg.meta.target_fps, gamespeed_fps);
    }
}
if (slowmo_flash > 0) {
    slowmo_flash = max(0, slowmo_flash - 0.045);
}

if (cam_shake_timer > 0) {
    cam_shake_timer--;
    if (cam_shake_timer <= 0) cam_shake_mag = 0;
}

// Atalhos de protótipo / greybox
if (keyboard_check_pressed(vk_f3)) show_debug = !show_debug;

// F4: desbloqueia armas de chefe (Dinamite -> Scattergun) para teste rápido
if (keyboard_check_pressed(vk_f4)) {
    if (!global.weapons.has_ranged("boss_dynamite")) {
        global.weapons.unlock_ranged("boss_dynamite", true);
    } else {
        global.weapons.unlock_ranged("boss_shotgun", true);
    }
}

if (keyboard_check_pressed(ord("R"))) {
    reset_slowmo();
    global.duel.cancel();
    global.weapons.refill_all();
    global.input.clear_buffers();
    room_restart();
}

// Troca rápida entre salas de teste: [1] Movimento/Treino | [2] Arena Boss/Duelo
if (keyboard_check_pressed(ord("1")) || keyboard_check_pressed(vk_f1)) {
    reset_slowmo();
    global.duel.cancel();
    global.input.clear_buffers();
    room_goto(rm_test_greybox);
}
if (keyboard_check_pressed(ord("2")) || keyboard_check_pressed(vk_f2)) {
    reset_slowmo();
    global.duel.cancel();
    global.input.clear_buffers();
    room_goto(rm_test_boss);
}
