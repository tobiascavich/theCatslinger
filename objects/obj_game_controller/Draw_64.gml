var _prev_color = draw_get_color();
var _prev_alpha = draw_get_alpha();
var _prev_ha    = draw_get_halign();
var _prev_va    = draw_get_valign();
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// =============================================================================
// 0. EFEITO DE SLOW-MO CINEMATOGRÁFICO (vinheta + flash breve em impactos críticos)
// =============================================================================
if (slowmo_timer > 0 && !global.duel.is_active()) {
    draw_set_color(c_black);
    draw_set_alpha(0.28);
    draw_rectangle(0, 0, view_w, 26, false);
    draw_rectangle(0, view_h - 26, view_w, view_h, false);
}
if (slowmo_flash > 0 && !global.duel.is_active()) {
    draw_set_color(make_color_rgb(255, 240, 200));
    draw_set_alpha(slowmo_flash);
    draw_rectangle(0, 0, view_w, view_h, false);
}
draw_set_alpha(1);

// =============================================================================
// 0b. INSTRUÇÕES DE CONTROLES DA ANTESSALA (fixas acima do corredor — saem de tela ao entrar)
// =============================================================================
if (room == rm_test_boss && cam_x < 476 && !global.duel.is_active()) {
    var _ox = -round(cam_x);
    var _oy = -round(cam_y);

    // Painel acima do teto baixo do corredor (y = 48..150, sem sobrepor HUD superior direito)
    draw_set_color(make_color_rgb(16, 13, 20));
    draw_set_alpha(0.84);
    draw_rectangle(_ox + 26, _oy + 48, _ox + 454, _oy + 150, false);

    draw_set_alpha(1);
    draw_set_color(make_color_rgb(214, 168, 72));
    draw_rectangle(_ox + 26, _oy + 48, _ox + 454, _oy + 150, true);
    draw_rectangle(_ox + 28, _oy + 50, _ox + 452, _oy + 148, true);

    draw_set_halign(fa_center);
    draw_set_valign(fa_top);

    draw_set_color(make_color_rgb(255, 214, 72));
    draw_text(_ox + 240, _oy + 55, "CONTROLES  (TECLADO / GAMEPAD)");

    draw_set_color(c_white);
    draw_text(_ox + 240, _oy + 71,  "MOVER: SETAS / D-PAD    |   PULAR: Z / ESPACO (A)");
    draw_text(_ox + 240, _oy + 86,  "ATIRAR: X (X / RT)      |   DASH: C / SHIFT (RB / B)");
    draw_text(_ox + 240, _oy + 101, "MELEE: V (Y)            |   TROCAR ARMA: B / S (LT)");
    draw_set_color(make_color_rgb(255, 198, 112));
    draw_text(_ox + 240, _oy + 116, "DINAMITE: SEGURE CIMA = ARCO ALTO   |   R: REINICIAR");
    draw_set_color(c_ltgray);
    draw_text(_ox + 240, _oy + 131, "1: SALA TREINO   |   F3: DEBUG   |   F4: DESBLOQUEAR ARMAS");

    // Sinalização acima das duas portas do corredor
    var _blink_b = ((current_time div 320) mod 2 == 0);
    draw_set_color(c_ltgray);
    draw_text(_ox + 42,  _oy + 155, "<< ENTRADA");
    draw_set_color(_blink_b ? make_color_rgb(255, 214, 64) : make_color_rgb(255, 92, 56));
    draw_text(_ox + 440, _oy + 155, "BOSS >>");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// =============================================================================
// 1. HUD DE COMBATE (canto superior direito: HP + Arma Equipada + Munição/Reload)
// =============================================================================
if (instance_exists(obj_player)) {
    var _p = instance_find(obj_player, 0);
    var _w = global.weapons.get_ranged();

    var _hx = view_w - 110;
    var _hy = 6;
    var _pw = 100;

    // Fundo compacto do HUD
    draw_set_color(c_black);
    draw_set_alpha(0.62);
    draw_rectangle(_hx - 4, _hy - 2, view_w - 4, _hy + 38, false);

    // Barra de HP
    draw_set_alpha(1);
    var _hp_fill = round((_pw - 2) * clamp(_p.hp / max(1, _p.max_hp), 0, 1));
    draw_set_color(c_dkgray);
    draw_rectangle(_hx, _hy, _hx + _pw - 1, _hy + 6, false);
    draw_set_color((_p.hp > _p.max_hp * 0.3) ? make_color_rgb(220, 64, 64) : c_yellow);
    if (_hp_fill > 0) draw_rectangle(_hx + 1, _hy + 1, _hx + _hp_fill, _hy + 5, false);

    // Nome da arma equipada + dica de troca quando houver 2+ armas desbloqueadas
    var _wy = _hy + 9;
    draw_set_color(_w.hud_color);
    draw_text(_hx, _wy, _w.label);
    if (global.weapons.ranged_count() > 1) {
        draw_set_halign(fa_right);
        draw_set_color(c_ltgray);
        draw_text(_hx + _pw - 1, _wy, "[B/S]");
        draw_set_halign(fa_left);
    }

    // Cartuchos dinâmicos (adapta ao ammo_max da arma) ou barra RELOAD
    var _ay = _hy + 23;
    if (_w.reload_timer > 0) {
        var _rel_max  = max(1, _w.cfg.reload_cooldown_frames);
        var _rel_pct  = 1 - (_w.reload_timer / _rel_max);
        var _rel_fill = round((_pw - 2) * clamp(_rel_pct, 0, 1));
        draw_set_color(c_dkgray);
        draw_rectangle(_hx, _ay, _hx + _pw - 1, _ay + 10, false);
        draw_set_color(_w.hud_color);
        if (_rel_fill > 0) draw_rectangle(_hx + 1, _ay + 1, _hx + _rel_fill, _ay + 9, false);
        draw_set_color(c_white);
        draw_text(_hx + 22, _ay - 1, "RELOAD");
    } else {
        var _slots = max(1, _w.ammo_max);
        var _gap   = 3;
        var _cw    = floor((_pw - (_slots - 1) * _gap) / _slots);
        for (var _b = 0; _b < _slots; _b++) {
            var _bx     = _hx + _b * (_cw + _gap);
            var _loaded = (_b < _w.ammo);
            draw_set_color(_loaded ? _w.hud_color : make_color_rgb(64, 64, 72));
            draw_rectangle(_bx, _ay, _bx + _cw - 1, _ay + 10, false);
            if (_loaded && _cw >= 6) {
                draw_set_color(c_white);
                draw_rectangle(_bx + 2, _ay + 1, _bx + 4, _ay + 3, false);
            }
        }
    }
}

// =============================================================================
// 1b. BARRA DE HP DE CHEFÃO + BANNER FAKEOUT PLAYING POSSUM
// =============================================================================
if (instance_exists(obj_boss_ozzie) && !global.duel.is_active()) {
    var _oz = instance_find(obj_boss_ozzie, 0);
    if (_oz.fight_started) {
    var _bw = 264;
    var _bx = round((view_w - _bw) * 0.5);
    var _by = show_debug ? (view_h - 42) : (view_h - 26);

    draw_set_color(c_black);
    draw_set_alpha(0.72);
    draw_rectangle(_bx - 6, _by - 14, _bx + _bw + 6, _by + 11, false);

    draw_set_alpha(1);
    draw_set_color(make_color_rgb(245, 206, 92));
    draw_text(_bx, _by - 13, _oz.boss_name);

    draw_set_halign(fa_right);
    draw_set_color((_oz.phase == 2) ? make_color_rgb(255, 214, 64) : c_ltgray);
    draw_text(_bx + _bw, _by - 13, (_oz.phase == 2) ? "ACT II" : "ACT I");
    draw_set_halign(fa_left);

    // Barra de HP
    draw_set_color(make_color_rgb(38, 32, 36));
    draw_rectangle(_bx, _by, _bx + _bw, _by + 8, false);

    var _pct  = clamp(_oz.hp / max(1, _oz.max_hp), 0, 1);
    var _fill = round((_bw - 2) * _pct);
    var _bcol = (_oz.phase == 2) ? make_color_rgb(255, 138, 42) : make_color_rgb(218, 56, 48);
    if (_oz.hit_flash > 0)  _bcol = c_white;
    if (_oz.heal_flash > 0) _bcol = make_color_rgb(96, 236, 128);

    if (_fill > 0) {
        draw_set_color(_bcol);
        draw_rectangle(_bx + 1, _by + 1, _bx + 1 + _fill, _by + 7, false);
    }

    // Marcador dourado de 50% (gatilho Playing Possum na Fase 1)
    if (_oz.phase == 1) {
        var _nx = _bx + round(_bw * _oz.cfg.phase2_hp_pct);
        draw_set_color(make_color_rgb(255, 218, 72));
        draw_line(_nx, _by - 1, _nx, _by + 9);
    }

    draw_set_color(make_color_rgb(186, 152, 86));
    draw_rectangle(_bx, _by, _bx + _bw, _by + 8, true);

    // Banner cinematográfico da farsa Playing Possum
    if (_oz.fake_victory_banner == 1) {
        var _cx = view_w * 0.5;
        draw_set_color(c_black);
        draw_set_alpha(0.78);
        draw_rectangle(_cx - 136, 72, _cx + 136, 114, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(255, 218, 72));
        draw_rectangle(_cx - 136, 72, _cx + 136, 114, true);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(make_color_rgb(130, 255, 150));
        draw_text(_cx, 86, "BOUNTY COLLECTED!");
        draw_set_color(c_white);
        draw_text(_cx, 102, "OZZIE DEFEATED...?");
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    } else if (_oz.fake_victory_banner == 2) {
        var _cx2 = view_w * 0.5 + irandom_range(-2, 2);
        var _cy2 = 92 + irandom_range(-1, 1);
        draw_set_color(make_color_rgb(38, 12, 12));
        draw_set_alpha(0.9);
        draw_rectangle(_cx2 - 144, _cy2 - 20, _cx2 + 144, _cy2 + 20, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(255, 206, 48));
        draw_rectangle(_cx2 - 144, _cy2 - 20, _cx2 + 144, _cy2 + 20, true);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(make_color_rgb(255, 214, 64));
        draw_text(_cx2, _cy2 - 6, "HEH... PLAYING POSSUM!");
        draw_set_color(make_color_rgb(255, 116, 72));
        draw_text(_cx2, _cy2 + 8, "WATCH THE FLOOR!");
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    }
    }
}

// Banner toast de aquisição de nova arma
if (global.weapons.toast_timer > 0 && !global.duel.is_active()) {
    var _cx = view_w * 0.5;
    draw_set_color(c_black);
    draw_set_alpha(0.78);
    draw_rectangle(_cx - 150, 48, _cx + 150, 68, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(255, 214, 72));
    draw_rectangle(_cx - 150, 48, _cx + 150, 68, true);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_cx, 58, global.weapons.toast_text);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// =============================================================================
// 2. DEBUG HUD (alternável via F3)
// =============================================================================
if (show_debug) {
    var _has_boss = instance_exists(obj_boss_ozzie);
    var _dbg_h    = _has_boss ? 85 : 72;

    draw_set_color(c_black);
    draw_set_alpha(0.55);
    draw_rectangle(4, 4, 286, _dbg_h, false);

    draw_set_alpha(1);
    draw_set_color(c_white);

    var _dev = (global.input.last_device == "gamepad")
             ? ("GP#" + string(global.input.gamepad_slot))
             : "KB";

    if (instance_exists(obj_player)) {
        var _p = instance_find(obj_player, 0);
        var _w = global.weapons.get_ranged();
        draw_text(8,  6, "STATE: " + _p.fsm.current_name + "  |  " + room_get_name(room) + "  |  " + _dev);
        draw_text(8, 19, "HP: " + string(_p.hp) + "/" + string(_p.max_hp)
                       + "  " + _w.label + ":" + string(_w.ammo) + "/" + string(_w.ammo_max)
                       + ((_w.reload_timer > 0) ? (" REL:" + string(_w.reload_timer)) : ""));
        draw_text(8, 32, "SPD: " + string_format(_p.hsp, 1, 2) + ", " + string_format(_p.vsp, 1, 2)
                       + "  GND:" + string(_p.on_ground) + " WALL:" + string(_p.on_wall)
                       + " IFR:" + string(_p.hurtbox.invuln_timer));
        draw_text(8, 45, "COY:" + string(_p.coyote_timer) + " WCOY:" + string(_p.wall_coyote_timer)
                       + "  BUF J:" + string(global.input.buffer_time("jump"))
                       + " D:" + string(global.input.buffer_time("dash"))
                       + " F:" + string(global.input.buffer_time("fire"))
                       + " M:" + string(global.input.buffer_time("melee")));
        draw_set_color(c_ltgray);
        draw_text(8, 58, "BOX: Green=Phys  Cyan=Hurt  Yellow=iFr  Red=Hit");
        if (_has_boss) {
            var _ozd = instance_find(obj_boss_ozzie, 0);
            draw_set_color(make_color_rgb(255, 214, 96));
            draw_text(8, 71, "OZZIE: " + _ozd.fsm.current_name + "  P" + string(_ozd.phase)
                           + "  HP:" + string(_ozd.hp) + "/" + string(_ozd.max_hp)
                           + "  CHAIN:" + string(_ozd.chain_blast_used));
        }
    } else {
        draw_text(8, 6, "obj_player ausente na room | FPS: " + string(fps) + " | " + _dev);
    }

    // Barra inferior: controles do protótipo
    draw_set_color(c_black);
    draw_set_alpha(0.55);
    draw_rectangle(4, view_h - 18, view_w - 4, view_h - 4, false);

    draw_set_alpha(1);
    draw_set_color(c_ltgray);
    draw_text(8, view_h - 17, "Arr:Move Z:Jump X:Fire C:Dash V:Melee B/S:Wpn | 1:Move 2:Boss F4:Unlock");
}

// =============================================================================
// 3. OVERLAY CINEMATOGRÁFICO DO DUELO QTE (sobrepõe HUD quando ativo)
// =============================================================================
global.duel.draw_gui(view_w, view_h);

draw_set_color(_prev_color);
draw_set_alpha(_prev_alpha);
draw_set_halign(_prev_ha);
draw_set_valign(_prev_va);
