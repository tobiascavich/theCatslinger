if (!is_explosive) {
    draw_self();
    exit;
}

var _prev_c = draw_get_color();
var _prev_a = draw_get_alpha();

if (exploding) {
    var _t = 1 - (explode_timer / max(1, explode_max));
    var _r = lerp(explosion_radius * 0.45, explosion_radius, _t);
    draw_set_alpha(1 - _t * 0.75);
    draw_set_color(make_color_rgb(255, 112, 32));
    draw_circle(round(x), round(y), _r, false);
    draw_set_color(make_color_rgb(255, 224, 96));
    draw_circle(round(x), round(y), _r * 0.62, false);
    draw_set_color(c_white);
    draw_circle(round(x), round(y), _r * 0.28, false);
} else {
    // Banana de dinamite girando + faísca no pavio
    var _rx = round(x);
    var _ry = round(y);
    var _dx = lengthdir_x(5, spin_angle);
    var _dy = lengthdir_y(5, spin_angle);

    draw_set_alpha(1);
    draw_set_color(make_color_rgb(214, 42, 36));
    draw_line_width(_rx - _dx, _ry - _dy, _rx + _dx, _ry + _dy, 4);
    draw_set_color(make_color_rgb(48, 32, 28));
    draw_line_width(_rx - _dx * 0.2, _ry - _dy * 0.2, _rx + _dx * 0.2, _ry + _dy * 0.2, 4);

    // Faísca pulsante na ponta do pavio
    var _fx = _rx + _dx * 1.4;
    var _fy = _ry + _dy * 1.4;
    draw_set_color(((life div 2) mod 2 == 0) ? c_yellow : c_white);
    draw_circle(_fx, _fy, 2.2, false);
}

draw_set_color(_prev_c);
draw_set_alpha(_prev_a);
