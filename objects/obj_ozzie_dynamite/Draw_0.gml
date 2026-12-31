var _prev_c  = draw_get_color();
var _prev_a  = draw_get_alpha();
var _prev_ha = draw_get_halign();
var _prev_va = draw_get_valign();

var _rx = round(x);
var _ry = round(y);

if (exploding) {
    if (mode == "chain_bomb") {
        // Coluna de fogo vertical (Chain Blast) — sobe rápido, queima intenso e dissipa limpo
        var _age  = explosion_frames - explode_timer;
        var _rise = clamp(_age / 3, 0, 1);
        var _fade = (_age > pillar_active_frames)
                  ? clamp(1 - ((_age - pillar_active_frames) / max(1, explosion_frames - pillar_active_frames)), 0, 1)
                  : 1;
        var _cur_h  = round(pillar_height * _rise);
        var _half_w = round(pillar_width * 0.5 * (0.7 + 0.3 * _fade));
        var _wobble = irandom_range(-1, 1);

        // Chama externa vermelha/laranja
        draw_set_alpha(0.88 * _fade);
        draw_set_color(make_color_rgb(235, 62, 28));
        draw_rectangle(_rx - _half_w + _wobble, _ry - _cur_h, _rx + _half_w + _wobble, _ry, false);

        // Núcleo laranja-dourado
        var _mid_w = max(2, round(_half_w * 0.68));
        draw_set_alpha(0.95 * _fade);
        draw_set_color(make_color_rgb(255, 168, 42));
        draw_rectangle(_rx - _mid_w, _ry - _cur_h + 6, _rx + _mid_w, _ry, false);

        // Miolo branco-amarelo quente (ativo enquanto hitbox dá dano)
        if (_age <= pillar_active_frames) {
            var _core_w = max(2, round(_half_w * 0.34));
            draw_set_alpha(0.95);
            draw_set_color(make_color_rgb(255, 246, 170));
            draw_rectangle(_rx - _core_w, _ry - _cur_h + 12, _rx + _core_w, _ry, false);
        }

        // Base incandescente no piso
        draw_set_alpha(0.9 * _fade);
        draw_set_color(c_yellow);
        draw_circle(_rx, _ry - 4, _half_w * 0.85, false);
    } else {
        var _t  = 1 - (explode_timer / max(1, explosion_frames));
        var _r  = lerp(explosion_radius * 0.45, explosion_radius, _t);
        var _ey = (mode == "straight") ? (_ry - round(_r * 0.35)) : _ry;

        draw_set_alpha(1 - _t * 0.72);
        draw_set_color(make_color_rgb(255, 96, 32));
        draw_circle(_rx, _ey, _r, false);
        draw_set_color(make_color_rgb(255, 224, 96));
        draw_circle(_rx, _ey, _r * 0.65, false);
        draw_set_color(c_white);
        draw_circle(_rx, _ey, _r * 0.30, false);

        if (mode == "straight") {
            draw_set_alpha(1 - _t);
            draw_set_color(make_color_rgb(255, 214, 72));
            draw_rectangle(_rx - _r, _ry - 6, _rx + _r, _ry + 2, false);
        }
    }
} else if (mode == "chain_bomb") {
    var _urgent = (fuse_timer <= 16);
    var _blink  = ((fuse_timer div (_urgent ? 2 : 4)) mod 2 == 0);
    var _hw     = round(pillar_width * 0.5);

    // Telegraph vertical claro da coluna de fogo antes de explodir (mostra vãos seguros!)
    if (fuse_timer <= 24) {
        draw_set_alpha(_urgent ? 0.30 : 0.14);
        draw_set_color(_urgent ? make_color_rgb(255, 76, 38) : make_color_rgb(255, 198, 64));
        draw_rectangle(_rx - _hw, target_y - pillar_height, _rx + _hw, target_y, false);
        draw_set_alpha(_urgent ? 0.75 : 0.35);
        draw_set_color(c_yellow);
        draw_line(_rx - _hw, target_y - pillar_height, _rx - _hw, target_y);
        draw_line(_rx + _hw, target_y - pillar_height, _rx + _hw, target_y);
    }

    // Marcação discreta na base indicando exatamente a largura da coluna
    draw_set_alpha(0.65);
    draw_set_color(_urgent ? make_color_rgb(255, 86, 42) : make_color_rgb(255, 186, 64));
    draw_rectangle(_rx - _hw, target_y - 3, _rx + _hw, target_y, false);

    // Feixe de dinamite no chão (ou caindo até o chão)
    draw_set_alpha(1);
    var _by = grounded ? (target_y - 5) : _ry;
    draw_set_color(_blink ? make_color_rgb(255, 96, 52) : make_color_rgb(212, 40, 34));
    draw_rectangle(_rx - 6, _by - 5, _rx + 6, _by + 4, false);
    draw_set_color(make_color_rgb(48, 32, 28));
    draw_rectangle(_rx - 6, _by - 1, _rx + 6, _by + 1, false);

    // Faísca quente no topo + ordem numérica
    draw_set_color(_blink ? c_white : c_yellow);
    draw_circle(_rx, _by - 7, _urgent ? 3.2 : 2.2, false);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text(_rx, _by - 16, string(order_num));
} else if (mode == "ceiling") {
    var _urgent = (fuse_timer <= 26);
    var _blink  = ((fuse_timer div (_urgent ? 2 : 5)) mod 2 == 0);
    var _half_w = round(rock_size * 0.45);

    if (fuse_timer <= 38) {
        draw_set_alpha(_urgent ? 0.30 : 0.14);
        draw_set_color(_urgent ? make_color_rgb(255, 76, 48) : make_color_rgb(255, 210, 72));
        draw_rectangle(_rx - _half_w, _ry + 8, _rx + _half_w, _ry + 216, false);
    }

    draw_set_alpha(1);
    draw_set_color(_blink ? make_color_rgb(255, 90, 52) : make_color_rgb(200, 36, 32));
    draw_rectangle(_rx - 6, _ry - 4, _rx + 6, _ry + 6, false);
    draw_set_color(make_color_rgb(56, 36, 28));
    draw_rectangle(_rx - 6, _ry, _rx + 6, _ry + 2, false);

    draw_set_color(_blink ? c_white : c_yellow);
    draw_circle(_rx, _ry + 8, _urgent ? 3 : 2, false);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text(_rx, _ry - 10, string(order_num));
} else {
    if (mode == "straight") {
        var _blink_s = ((life div 3) mod 2 == 0);
        draw_set_alpha(_blink_s ? 0.34 : 0.18);
        draw_set_color(make_color_rgb(255, 76, 48));
        draw_rectangle(target_x - explosion_radius, target_y - 5, target_x + explosion_radius, target_y + 1, false);
        draw_set_alpha(0.75);
        draw_set_color(c_yellow);
        draw_line(_rx, _ry, target_x, target_y);
    }

    var _dx = lengthdir_x(5, spin_angle);
    var _dy = lengthdir_y(5, spin_angle);

    draw_set_alpha(1);
    draw_set_color(make_color_rgb(218, 42, 34));
    draw_line_width(_rx - _dx, _ry - _dy, _rx + _dx, _ry + _dy, 4);
    draw_set_color(make_color_rgb(48, 32, 28));
    draw_line_width(_rx - _dx * 0.25, _ry - _dy * 0.25, _rx + _dx * 0.25, _ry + _dy * 0.25, 4);

    var _fx = _rx + _dx * 1.4;
    var _fy = _ry + _dy * 1.4;
    draw_set_color(((current_time div 40) mod 2 == 0) ? c_yellow : c_white);
    draw_circle(_fx, _fy, 2.4, false);
}

draw_set_color(_prev_c);
draw_set_alpha(_prev_a);
draw_set_halign(_prev_ha);
draw_set_valign(_prev_va);
