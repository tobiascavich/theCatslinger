var _prev_color = draw_get_color();
var _prev_alpha = draw_get_alpha();
var _prev_ha    = draw_get_halign();
var _prev_va    = draw_get_valign();
draw_set_halign(fa_left);
draw_set_valign(fa_top);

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
    draw_set_color(c_black);
    draw_set_alpha(0.55);
    draw_rectangle(4, 4, 276, 72, false);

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
