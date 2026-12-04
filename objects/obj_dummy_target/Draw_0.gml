// Transparente durante respawn de treino | Flash branco (dano) | Flash verde (cura pós-duelo)
var _prev_alpha = image_alpha;
image_alpha = (respawn_timer > 0) ? 0.25 : 1.0;

if (hit_flash > 0) {
    gpu_set_fog(true, c_white, 0, 0);
    draw_self();
    gpu_set_fog(false, c_white, 0, 0);
} else if (heal_flash > 0) {
    gpu_set_fog(true, make_color_rgb(80, 230, 120), 0, 0);
    draw_self();
    gpu_set_fog(false, c_white, 0, 0);
} else {
    draw_self();
}

image_alpha = _prev_alpha;

// Barra de HP acima do alvo (sempre visível no Boss Dummy; visível quando ferido no treino)
if ((is_boss_dummy || hp < max_hp) && respawn_timer <= 0) {
    var _bw   = is_boss_dummy ? 34 : 18;
    var _bx   = round(x - _bw * 0.5);
    var _by   = round(y - (is_boss_dummy ? 43 : 29));
    var _fill = round((_bw - 2) * clamp(hp / max(1, max_hp), 0, 1));

    var _prev_c = draw_get_color();
    draw_set_color(c_black);
    draw_rectangle(_bx, _by, _bx + _bw - 1, _by + 4, false);
    draw_set_color((heal_flash > 0) ? make_color_rgb(80, 230, 120) : c_red);
    if (_fill > 0) draw_rectangle(_bx + 1, _by + 1, _bx + _fill, _by + 3, false);
    draw_set_color(_prev_c);
}
