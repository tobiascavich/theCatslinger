// Desenha o alvo (transparente aguardando respawn; flash branco ao receber golpe)
var _prev_alpha = image_alpha;
image_alpha = (respawn_timer > 0) ? 0.25 : 1.0;

if (hit_flash > 0) {
    gpu_set_fog(true, c_white, 0, 0);
    draw_self();
    gpu_set_fog(false, c_white, 0, 0);
} else {
    draw_self();
}

image_alpha = _prev_alpha;

// Mini barra de HP acima do alvo quando ferido
if (hp < max_hp && respawn_timer <= 0) {
    var _bw = 16;
    var _bx = round(x - _bw * 0.5);
    var _by = round(y - 29);
    var _fill = round((_bw - 2) * (hp / max_hp));

    var _prev_c = draw_get_color();
    draw_set_color(c_black);
    draw_rectangle(_bx, _by, _bx + _bw - 1, _by + 3, false);
    draw_set_color(c_red);
    if (_fill > 0) draw_rectangle(_bx + 1, _by + 1, _bx + _fill, _by + 2, false);
    draw_set_color(_prev_c);
}
