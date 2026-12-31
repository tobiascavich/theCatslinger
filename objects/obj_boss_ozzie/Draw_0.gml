// --- Draw: Ozzie "Stinky" O'Possum (Escala Wild Bunch ~56px) + estilhaços ----
var _prev_c  = draw_get_color();
var _prev_a  = draw_get_alpha();
var _prev_ha = draw_get_halign();
var _prev_va = draw_get_valign();

// Estilhaços de explosão do piso / poeira de queda
for (var _di = 0; _di < array_length(floor_debris); _di++) {
    var _db = floor_debris[_di];
    draw_set_alpha(clamp(_db.life / 20, 0, 1));
    draw_set_color(_db.col);
    draw_rectangle(_db.px - _db.sz * 0.5, _db.py - _db.sz * 0.5, _db.px + _db.sz * 0.5, _db.py + _db.sz * 0.5, false);
}
draw_set_alpha(1);

var _ox    = round(x);
var _oy    = round(y);
var _flash = (hit_flash > 0);
var _heal  = (heal_flash > 0);

var _c_fur      = _flash ? c_white : (_heal ? make_color_rgb(130, 255, 150) : make_color_rgb(172, 168, 176));
var _c_union    = _flash ? c_white : (_heal ? make_color_rgb(110, 235, 130) : make_color_rgb(178, 54, 48));
var _c_overalls = _flash ? c_white : (_heal ? make_color_rgb(90, 200, 110)  : make_color_rgb(66, 86, 128));
var _c_hat      = _flash ? c_white : (_heal ? make_color_rgb(140, 220, 130) : make_color_rgb(118, 78, 44));
var _c_tail     = _flash ? c_white : make_color_rgb(218, 156, 154);

// Linhas de mira curtas durante o ápice de JumpBomb (antes de soltar as 2 dinamites retas)
if (visual_pose == "air_aim" && !jump_bomb_thrown && array_length(jump_bomb_targets) > 0) {
    var _fl_y = get_arena_floor_y();
    var _sy   = _oy - 30;
    for (var _ti = 0; _ti < array_length(jump_bomb_targets); _ti++) {
        var _tx = jump_bomb_targets[_ti];
        draw_set_alpha(0.45);
        draw_set_color(make_color_rgb(255, 142, 54));
        draw_line_width(_ox, _sy, _tx, _fl_y, 2);

        // Marcação no chão dos 2 terços atingidos (mostra claramente o 1/3 seguro)
        var _rad = cfg.jump_bomb.explosion_radius;
        draw_set_alpha(0.28);
        draw_set_color(make_color_rgb(255, 82, 48));
        draw_rectangle(_tx - _rad, _fl_y - 6, _tx + _rad, _fl_y, false);
        draw_set_alpha(0.85);
        draw_set_color(c_yellow);
        draw_circle(_tx, _fl_y - 2, 4, true);
    }
    draw_set_alpha(1);
}

if (visual_pose == "dramatic_spin_fall") {
    // --- Queda teatral girando em slow-mo (placeholder até o sprite definitivo) ---
    var _cy = _oy - 26;
    var _ca = dcos(dramatic_spin);
    var _sa = dsin(dramatic_spin);

    // Cauda girando
    draw_set_color(_c_tail);
    draw_line_width(_ox - _ca * 14, _cy - _sa * 14, _ox - _ca * 26, _cy - _sa * 26, 3);

    // Tronco rotacionado
    draw_set_color(_c_union);
    draw_line_width(_ox - _ca * 14, _cy - _sa * 14, _ox + _ca * 14, _cy + _sa * 14, 18);
    draw_set_color(_c_overalls);
    draw_line_width(_ox - _ca * 10, _cy - _sa * 10, _ox + _ca * 6, _cy + _sa * 6, 16);

    // Cabeça + olhos X girando
    var _hx = _ox + _ca * 18;
    var _hy = _cy + _sa * 18;
    draw_set_color(_c_fur);
    draw_circle(_hx, _hy, 10, false);
    draw_set_color(c_black);
    draw_line(_hx - 3, _hy - 3, _hx + 3, _hy + 3);
    draw_line(_hx - 3, _hy + 3, _hx + 3, _hy - 3);

    // Chapéu soltando um pouco acima
    draw_set_color(_c_hat);
    draw_rectangle(_hx - 10, _hy - 16, _hx + 10, _hy - 10, false);
} else if (visual_pose == "playing_dead" || visual_pose == "eye_glint") {
    // --- Deitado de costas fingindo de morto (Playing Possum) ----------------
    draw_set_color(_c_tail);
    draw_line_width(_ox - facing * 22, _oy - 6, _ox - facing * 34, _oy - 12, 3);

    draw_set_color(_c_union);
    draw_rectangle(_ox - 20, _oy - 16, _ox + 16, _oy - 2, false);
    draw_set_color(_c_overalls);
    draw_rectangle(_ox - 14, _oy - 15, _ox + 8, _oy - 3, false);

    draw_set_color(_c_fur);
    draw_rectangle(_ox + facing * 12, _oy - 18, _ox + facing * 28, _oy - 4, false);
    draw_set_color(_c_hat);
    draw_rectangle(_ox + facing * 24, _oy - 10, _ox + facing * 38, _oy - 2, false);

    if (visual_pose == "playing_dead") {
        draw_set_color(c_black);
        var _ex = _ox + facing * 20;
        var _ey = _oy - 12;
        draw_line(_ex - 3, _ey - 3, _ex + 3, _ey + 3);
        draw_line(_ex - 3, _ey + 3, _ex + 3, _ey - 3);
    } else {
        // BRILHO DOURADO NO OLHO (Prenúncio de Anubis!)
        var _gx = _ox + facing * 20;
        var _gy = _oy - 12;
        var _gr = 5 + round(eye_glint_t * 14);
        draw_set_color(make_color_rgb(255, 214, 48));
        draw_circle(_gx, _gy, 4, false);
        draw_line_width(_gx - _gr, _gy, _gx + _gr, _gy, 2);
        draw_line_width(_gx, _gy - _gr, _gx, _gy + _gr, 2);
        draw_set_color(c_white);
        draw_circle(_gx, _gy, 2, false);
    }
} else if (hanging) {
    // --- Pendurado de ponta-cabeça pela cauda no GANCHO CENTRAL, balançando --
    draw_set_color(_c_tail);
    draw_line_width(hook_x, hook_y + 3, _ox, _oy - 40, 3);
    draw_circle(hook_x, hook_y + 3, 4, true);

    var _lean = round(clamp(swing_angle * 0.14, -6, 6));
    draw_set_color(_c_overalls);
    draw_rectangle(_ox - 12 + _lean * 0.3, _oy - 40, _ox + 12 + _lean * 0.3, _oy - 18, false);
    draw_set_color(_c_union);
    draw_rectangle(_ox - 13 + _lean * 0.6, _oy - 22, _ox + 13 + _lean * 0.6, _oy - 12, false);

    draw_set_color(_c_fur);
    draw_rectangle(_ox - 10 + _lean, _oy - 14, _ox + 10 + _lean, _oy - 1, false);
    draw_set_color(make_color_rgb(255, 210, 64));
    draw_rectangle(_ox + facing * 2 + _lean, _oy - 9, _ox + facing * 7 + _lean, _oy - 5, false);

    // Braço segurando dinamite ao lançar para os buracos do teto
    if (visual_pose == "hang_throw") {
        var _bdx = _ox + facing * 14 + _lean;
        var _bdy = _oy - 18;
        draw_set_color(make_color_rgb(220, 42, 34));
        draw_rectangle(_bdx - 2, _bdy - 5, _bdx + 2, _bdy + 4, false);
        draw_set_color(c_yellow);
        draw_circle(_bdx, _bdy - 7, 3, false);
    }
} else {
    // --- Em pé / Agachado / Cambaleando (Escala Wild Bunch ~56px) ------------
    var _bob    = (visual_pose == "run" || visual_pose == "stagger_retreat") ? round(sin(current_time * 0.025) * 2) : 0;
    var _squash = (visual_pose == "jump_windup" || visual_pose == "chain_windup" || visual_pose == "kneel_pant") ? 8 : 0;
    var _wobble = (visual_pose == "stagger") ? irandom_range(-2, 2) : 0;
    var _dx0    = _ox + _wobble;
    var _dy0    = _oy + _squash;

    // Aura de tensão pré-duelo quando ajoelhado/ofegante
    if (visual_pose == "kneel_pant") {
        var _pulse = 0.25 + abs(sin(current_time * 0.015)) * 0.35;
        draw_set_alpha(_pulse);
        draw_set_color(make_color_rgb(255, 198, 52));
        draw_circle(_dx0, _oy - 26, 26, true);
        draw_set_alpha(1);
    }

    draw_set_color(_c_tail);
    draw_line_width(_dx0 - facing * 10, _dy0 - 16, _dx0 - facing * 24, _dy0 - 22 + _bob, 3);
    draw_line_width(_dx0 - facing * 24, _dy0 - 22 + _bob, _dx0 - facing * 28, _dy0 - 30 + _bob, 2);

    draw_set_color(make_color_rgb(56, 40, 32));
    draw_rectangle(_dx0 - 11, _oy - 10, _dx0 - 3, _oy, false);
    draw_rectangle(_dx0 + 3,  _oy - 10, _dx0 + 11, _oy, false);

    draw_set_color(_c_union);
    draw_rectangle(_dx0 - 14, _dy0 - 38 + _bob, _dx0 + 14, _dy0 - 12 + _bob, false);

    draw_set_color(_c_overalls);
    draw_rectangle(_dx0 - 13, _dy0 - 32 + _bob, _dx0 + 13, _dy0 - 8 + _bob, false);
    draw_rectangle(_dx0 - 9,  _dy0 - 38 + _bob, _dx0 - 5,  _dy0 - 31 + _bob, false);
    draw_rectangle(_dx0 + 5,  _dy0 - 38 + _bob, _dx0 + 9,  _dy0 - 31 + _bob, false);
    draw_set_color(make_color_rgb(230, 184, 62));
    draw_point(_dx0 - 7, _dy0 - 31 + _bob);
    draw_point(_dx0 + 7, _dy0 - 31 + _bob);

    draw_set_color(_c_fur);
    draw_rectangle(_dx0 - 11, _dy0 - 50 + _bob, _dx0 + 11, _dy0 - 36 + _bob, false);
    draw_rectangle(_dx0 + facing * 10, _dy0 - 45 + _bob, _dx0 + facing * 17, _dy0 - 39 + _bob, false);
    draw_line(_dx0 - 12, _dy0 - 46 + _bob, _dx0 - 16, _dy0 - 48 + _bob);
    draw_line(_dx0 + 12, _dy0 - 46 + _bob, _dx0 + 16, _dy0 - 48 + _bob);

    draw_set_color((phase == 2) ? make_color_rgb(255, 214, 48) : make_color_rgb(255, 128, 48));
    draw_rectangle(_dx0 + facing * 3, _dy0 - 47 + _bob, _dx0 + facing * 8, _dy0 - 43 + _bob, false);
    draw_set_color(c_black);
    draw_point(_dx0 + facing * 6, _dy0 - 45 + _bob);

    draw_set_color(_c_hat);
    draw_rectangle(_dx0 - 16, _dy0 - 52 + _bob, _dx0 + 16, _dy0 - 49 + _bob, false);
    draw_rectangle(_dx0 - 10, _dy0 - 59 + _bob, _dx0 + 10, _dy0 - 51 + _bob, false);
    draw_set_color(make_color_rgb(76, 46, 28));
    draw_rectangle(_dx0 - 10, _dy0 - 53 + _bob, _dx0 + 10, _dy0 - 51 + _bob, false);

    if (visual_pose == "windup" || visual_pose == "throw") {
        var _dxx = _dx0 + facing * 16;
        var _dyy = _dy0 - 44 + _bob;
        draw_set_color(make_color_rgb(220, 42, 34));
        draw_rectangle(_dxx - 2, _dyy - 6, _dxx + 2, _dyy + 4, false);
        draw_set_color(((current_time div 50) mod 2 == 0) ? c_yellow : c_white);
        draw_circle(_dxx, _dyy - 8, 3, false);
    } else if (visual_pose == "air_aim") {
        // Duas dinamites erguidas nas mãos no ápice do pulo
        for (var _s = -1; _s <= 1; _s += 2) {
            var _ax = _dx0 + _s * 16;
            var _ay = _dy0 - 40;
            draw_set_color(make_color_rgb(220, 42, 34));
            draw_rectangle(_ax - 2, _ay - 6, _ax + 2, _ay + 4, false);
            draw_set_color(((current_time div 40) mod 2 == 0) ? c_yellow : c_white);
            draw_circle(_ax, _ay - 8, 3, false);
        }
    }

    if (visual_pose == "turn_telegraph") {
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(c_yellow);
        draw_text(_dx0, _dy0 - 68, "TURN!");
    } else if (visual_pose == "chain_windup") {
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(((current_time div 50) mod 2 == 0) ? c_yellow : make_color_rgb(255, 112, 48));
        draw_text(_dx0, _dy0 - 66, "CHAIN!");
    } else if (visual_pose == "kneel_pant") {
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(make_color_rgb(255, 214, 72));
        draw_text(_dx0, _dy0 - 66, "...");
    }
}

draw_set_color(_prev_c);
draw_set_alpha(_prev_a);
draw_set_halign(_prev_ha);
draw_set_valign(_prev_va);
