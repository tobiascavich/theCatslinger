// 1. Antessala curta estilo Mega Man X + Portas Metálicas (desenhadas sempre, independente da posição do boss)
if (room == rm_test_boss && instance_exists(obj_boss_ozzie)) {
    var _oz = instance_find(obj_boss_ozzie, 0);
    var _pc = draw_get_color();
    var _pa = draw_get_alpha();

    // Suportes de madeira no teto baixo do corredor (x = 16..464, y = 160..170)
    draw_set_alpha(0.85);
    draw_set_color(make_color_rgb(96, 68, 44));
    draw_rectangle(16, 160, 464, 164, false);
    for (var _bx = 80; _bx <= 400; _bx += 80) {
        draw_rectangle(_bx - 4, 160, _bx + 4, 170, false);
    }

    // Lanternas quentes no teto baixo do corredor
    for (var _lx = 80; _lx <= 400; _lx += 160) {
        draw_set_alpha(0.18);
        draw_set_color(make_color_rgb(255, 206, 92));
        draw_circle(_lx, 166, 20, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(255, 224, 112));
        draw_rectangle(_lx - 3, 160, _lx + 3, 164, false);
    }

    // --- PORTA ESQUERDA (de onde o jogador veio — fechada atrás dele: x = 0..16, y = 176..240) ---
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(56, 62, 74));
    draw_rectangle(0, 170, 18, 176, false);
    draw_set_color(make_color_rgb(112, 120, 134));
    draw_rectangle(0, 170, 18, 176, true);

    draw_set_color(make_color_rgb(44, 48, 58));
    draw_rectangle(0, 176, 16, 240, false);
    draw_set_color(make_color_rgb(78, 86, 100));
    draw_rectangle(2, 178, 14, 238, false);
    draw_set_color(make_color_rgb(122, 128, 140));
    for (var _ly = 184; _ly < 234; _ly += 14) {
        draw_rectangle(3, _ly, 13, _ly + 3, false);
    }
    // LED apagado/vermelho discreto (porta trancada)
    draw_set_color(make_color_rgb(128, 42, 42));
    draw_circle(8, 186, 2.5, false);

    // --- PORTA DIREITA DO CHEFÃO (entrada da arena: x = 464..496, y = 176..240) ---
    var _dx     = _oz.door_x;     // 464
    var _dtop   = _oz.door_top_y; // 176
    var _door_h = round(64 * (1 - _oz.door_open_t));
    var _pulse  = ((current_time div 280) mod 2 == 0);

    // Batente metálico duplo (visível tanto da antessala quanto da arena!)
    draw_set_color(make_color_rgb(76, 82, 96));
    draw_rectangle(_dx - 2, _dtop - 6, _dx + 34, _dtop, false);
    draw_set_color(make_color_rgb(236, 186, 52));
    draw_rectangle(_dx - 2, _dtop - 6, _dx + 34, _dtop, true);

    if (_door_h > 0) {
        var _dy1 = _dtop;
        var _dy2 = _dtop + _door_h;

        // Folha dupla metálica estilo Mega Man X
        draw_set_color(make_color_rgb(52, 58, 70));
        draw_rectangle(_dx, _dy1, _dx + 32, _dy2, false);
        draw_set_color(make_color_rgb(102, 112, 130));
        draw_rectangle(_dx + 2, _dy1 + 2, _dx + 14, _dy2 - 2, false);
        draw_rectangle(_dx + 18, _dy1 + 2, _dx + 30, _dy2 - 2, false);

        // Listras de alerta amarelas
        draw_set_color(make_color_rgb(238, 188, 48));
        for (var _sy = _dy1 + 6; _sy < _dy2 - 6; _sy += 14) {
            draw_rectangle(_dx + 3,  _sy, _dx + 13, min(_dy2 - 2, _sy + 4), false);
            draw_rectangle(_dx + 19, _sy, _dx + 29, min(_dy2 - 2, _sy + 4), false);
        }

        // LEDs pulsantes de perigo (ficam verdes ao abrir!)
        var _led = (_oz.door_open_t > 0.05)
                 ? make_color_rgb(96, 255, 128)
                 : (_pulse ? make_color_rgb(255, 72, 46) : make_color_rgb(156, 36, 28));
        draw_set_color(_led);
        draw_circle(_dx + 8,  _dy1 + min(12, _door_h * 0.5), 3, false);
        draw_circle(_dx + 24, _dy1 + min(12, _door_h * 0.5), 3, false);
    }

    draw_set_color(_pc);
    draw_set_alpha(_pa);
}

// 2. Debug visual de Máscara Física (verde), Hurtboxes (ciano/amarelo) e Hitboxes (vermelho)
if (show_debug && !global.duel.is_active()) {
    global.combat.debug_draw();
}
