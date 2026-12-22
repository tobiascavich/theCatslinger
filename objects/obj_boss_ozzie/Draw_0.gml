// --- Draw: Ozzie "Stinky" O'Possum (Escala Wild Bunch ~56px) + estilhaços ----
var _prev_c  = draw_get_color();
var _prev_a  = draw_get_alpha();
var _prev_ha = draw_get_halign();
var _prev_va = draw_get_valign();

// Estilhaços de explosão do piso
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
var _c_union    = _flash ? c_white : (_heal ? make_color_rgb(110, 235, 130) : make_color_rgb(178, 54, 48));  // Ceroula inteiriça
var _c_overalls = _flash ? c_white : (_heal ? make_color_rgb(90, 200, 110)  : make_color_rgb(66, 86, 128));  // Macacão surrado
var _c_hat      = _flash ? c_white : (_heal ? make_color_rgb(140, 220, 130) : make_color_rgb(118, 78, 44));  // Chapéu Stinky Pete
var _c_tail     = _flash ? c_white : make_color_rgb(218, 156, 154);                                          // Cauda preênsil pelada

if (visual_pose == "playing_dead" || visual_pose == "eye_glint") {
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
    // --- Pendurado de ponta-cabeça pela cauda preênsil no trilho do teto -----
    draw_set_color(_c_tail);
    draw_line_width(_ox, _oy - 52, _ox, _oy - 38, 3);
    draw_circle(_ox, _oy - 52, 4, true);

    draw_set_color(_c_overalls);
    draw_rectangle(_ox - 12, _oy - 40, _ox + 12, _oy - 18, false);
    draw_set_color(_c_union);
    draw_rectangle(_ox - 13, _oy - 22, _ox + 13, _oy - 12, false);

    draw_set_color(_c_fur);
    draw_rectangle(_ox - 10, _oy - 14, _ox + 10, _oy - 1, false);
    draw_set_color(make_color_rgb(255, 210, 64));
    draw_rectangle(_ox + facing * 2, _oy - 9, _ox + facing * 7, _oy - 5, false);
} else {
    // --- Em pé (Escala Wild Bunch ~56px: y-56 .. y) --------------------------
    var _bob = (visual_pose == "run") ? round(sin(current_time * 0.025) * 2) : 0;

    draw_set_color(_c_tail);
    draw_line_width(_ox - facing * 10, _oy - 16, _ox - facing * 24, _oy - 22 + _bob, 3);
    draw_line_width(_ox - facing * 24, _oy - 22 + _bob, _ox - facing * 28, _oy - 30 + _bob, 2);

    draw_set_color(make_color_rgb(56, 40, 32));
    draw_rectangle(_ox - 11, _oy - 10, _ox - 3, _oy, false);
    draw_rectangle(_ox + 3,  _oy - 10, _ox + 11, _oy, false);

    draw_set_color(_c_union);
    draw_rectangle(_ox - 14, _oy - 38 + _bob, _ox + 14, _oy - 12 + _bob, false);

    draw_set_color(_c_overalls);
    draw_rectangle(_ox - 13, _oy - 32 + _bob, _ox + 13, _oy - 8 + _bob, false);
    draw_rectangle(_ox - 9,  _oy - 38 + _bob, _ox - 5,  _oy - 31 + _bob, false);
    draw_rectangle(_ox + 5,  _oy - 38 + _bob, _ox + 9,  _oy - 31 + _bob, false);
    draw_set_color(make_color_rgb(230, 184, 62));
    draw_point(_ox - 7, _oy - 31 + _bob);
    draw_point(_ox + 7, _oy - 31 + _bob);

    draw_set_color(_c_fur);
    draw_rectangle(_ox - 11, _oy - 50 + _bob, _ox + 11, _oy - 36 + _bob, false);
    draw_rectangle(_ox + facing * 10, _oy - 45 + _bob, _ox + facing * 17, _oy - 39 + _bob, false);
    draw_line(_ox - 12, _oy - 46 + _bob, _ox - 16, _oy - 48 + _bob);
    draw_line(_ox + 12, _oy - 46 + _bob, _ox + 16, _oy - 48 + _bob);

    draw_set_color((phase == 2) ? make_color_rgb(255, 214, 48) : make_color_rgb(255, 128, 48));
    draw_rectangle(_ox + facing * 3, _oy - 47 + _bob, _ox + facing * 8, _oy - 43 + _bob, false);
    draw_set_color(c_black);
    draw_point(_ox + facing * 6, _oy - 45 + _bob);

    draw_set_color(_c_hat);
    draw_rectangle(_ox - 16, _oy - 52 + _bob, _ox + 16, _oy - 49 + _bob, false);
    draw_rectangle(_ox - 10, _oy - 59 + _bob, _ox + 10, _oy - 51 + _bob, false);
    draw_set_color(make_color_rgb(76, 46, 28));
    draw_rectangle(_ox - 10, _oy - 53 + _bob, _ox + 10, _oy - 51 + _bob, false);

    if (visual_pose == "windup" || visual_pose == "throw") {
        var _dx = _ox + facing * 16;
        var _dy = _oy - 44 + _bob;
        draw_set_color(make_color_rgb(220, 42, 34));
        draw_rectangle(_dx - 2, _dy - 6, _dx + 2, _dy + 4, false);
        draw_set_color(((current_time div 50) mod 2 == 0) ? c_yellow : c_white);
        draw_circle(_dx, _dy - 8, 3, false);
    }

    if (visual_pose == "turn_telegraph") {
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(c_yellow);
        draw_text(_ox, _oy - 68, "TURN!");
    }
}

draw_set_color(_prev_c);
draw_set_alpha(_prev_a);
draw_set_halign(_prev_ha);
draw_set_valign(_prev_va);
