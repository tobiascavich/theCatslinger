var _prev_c  = draw_get_color();
var _prev_a  = draw_get_alpha();
var _prev_ha = draw_get_halign();
var _prev_va = draw_get_valign();

var _rx = round(x);
var _ry = round(y);

if (exploding) {
    var _t = 1 - (explode_timer / max(1, explosion_frames));
    var _r = lerp(explosion_radius * 0.45, explosion_radius, _t);
    draw_set_alpha(1 - _t * 0.75);
    draw_set_color(make_color_rgb(255, 112, 32));
    draw_circle(_rx, _ry, _r, false);
    draw_set_color(make_color_rgb(255, 224, 96));
    draw_circle(_rx, _ry, _r * 0.62, false);
    draw_set_color(c_white);
    draw_circle(_rx, _ry, _r * 0.28, false);
} else if (mode == "ceiling") {
    var _urgent = (fuse_timer <= 24);
    var _blink  = ((fuse_timer div (_urgent ? 2 : 5)) mod 2 == 0);

    // Linha vertical de aviso sutil na coluna de queda quando o pavio está quase zerando
    if (fuse_timer <= 34) {
        draw_set_alpha(_urgent ? 0.32 : 0.14);
        draw_set_color(_urgent ? make_color_rgb(255, 80, 48) : make_color_rgb(255, 210, 72));
        draw_rectangle(_rx - 8, _ry + 8, _rx + 8, _ry + 212, false);
    }

    // Feixe de dinamite encaixado no trilho do teto
    draw_set_alpha(1);
    draw_set_color(_blink ? make_color_rgb(255, 90, 52) : make_color_rgb(200, 36, 32));
    draw_rectangle(_rx - 5, _ry - 4, _rx + 5, _ry + 6, false);
    draw_set_color(make_color_rgb(56, 36, 28));
    draw_rectangle(_rx - 5, _ry, _rx + 5, _ry + 2, false);

    // Faísca + número de ordem para leitura/memorização da sequência
    draw_set_color(_blink ? c_white : c_yellow);
    draw_circle(_rx, _ry + 8, _urgent ? 3 : 2, false);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text(_rx, _ry - 10, string(order_num));
} else {
    // Dinamite arremessada (Pavio Curto / Floor Breaker)
    var _dx = lengthdir_x(5, spin_angle);
    var _dy = lengthdir_y(5, spin_angle);

    draw_set_alpha(1);
    draw_set_color(make_color_rgb(218, 42, 34));
    draw_line_width(_rx - _dx, _ry - _dy, _rx + _dx, _ry + _dy, 4);
    draw_set_color(make_color_rgb(48, 32, 28));
    draw_line_width(_rx - _dx * 0.25, _ry - _dy * 0.25, _rx + _dx * 0.25, _ry + _dy * 0.25, 4);

    // Faísca quente no pavio
    var _fx = _rx + _dx * 1.4;
    var _fy = _ry + _dy * 1.4;
    draw_set_color(((life div 2) mod 2 == 0) ? c_yellow : c_white);
    draw_circle(_fx, _fy, 2.2, false);
}

draw_set_color(_prev_c);
draw_set_alpha(_prev_a);
draw_set_halign(_prev_ha);
draw_set_valign(_prev_va);
