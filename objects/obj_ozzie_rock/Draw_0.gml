var _prev_c = draw_get_color();
var _prev_a = draw_get_alpha();
var _rx     = round(x);
var _ry     = round(y);

if (shattering) {
    var _max_t = is_shard ? 8 : 12;
    var _t     = 1 - (shatter_timer / _max_t);
    var _d     = round(_t * (is_shard ? 9 : 18));
    draw_set_alpha(1 - _t);
    draw_set_color(make_color_rgb(166, 144, 118));
    var _sz = is_shard ? 3 : 6;
    draw_rectangle(_rx - _sz - _d, _ry - _sz - _d * 0.5, _rx - _d, _ry - _d * 0.5, false);
    draw_rectangle(_rx + _d, _ry - _sz - _d * 0.5, _rx + _sz + _d, _ry - _d * 0.5, false);
    draw_rectangle(_rx - _sz * 0.5, _ry - _sz - _d, _rx + _sz * 0.5, _ry - _d, false);
} else if (!is_shard) {
    // Rocha grande estilo Guts Man (36x36) facetada com rachaduras e veios de ouro
    var _h = round(rock_size * 0.5);
    draw_set_alpha(1);

    // Contorno / sombra da rocha
    draw_set_color(make_color_rgb(56, 44, 38));
    draw_rectangle(_rx - _h, _ry - _h, _rx + _h, _ry + _h, false);

    // Corpo principal
    draw_set_color(make_color_rgb(128, 104, 84));
    draw_rectangle(_rx - _h + 2, _ry - _h + 2, _rx + _h - 2, _ry + _h - 2, false);

    // Face iluminada superior-esquerda
    draw_set_color(make_color_rgb(176, 150, 120));
    draw_rectangle(_rx - _h + 4, _ry - _h + 4, _rx + 4, _ry - 2, false);

    // Face sombreada inferior-direita
    draw_set_color(make_color_rgb(92, 74, 60));
    draw_rectangle(_rx - 2, _ry + 2, _rx + _h - 3, _ry + _h - 3, false);

    // Rachaduras transversais (indicando que vai se partir em 4!)
    draw_set_color(make_color_rgb(44, 34, 28));
    draw_line_width(_rx - _h + 4, _ry - 2, _rx + _h - 4, _ry + 3, 2);
    draw_line_width(_rx - 1, _ry - _h + 4, _rx + 2, _ry + _h - 4, 2);

    // Veios de minério dourado
    draw_set_color(make_color_rgb(244, 202, 74));
    draw_rectangle(_rx + 4, _ry - 8, _rx + 9, _ry - 4, false);
    draw_rectangle(_rx - 10, _ry + 5, _rx - 5, _ry + 9, false);
} else {
    // Fragmento menor (12x12) girando no arco curto
    var _ca = dcos(spin_angle);
    var _sa = dsin(spin_angle);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(64, 50, 42));
    draw_rectangle(_rx - 6, _ry - 6, _rx + 6, _ry + 6, false);
    draw_set_color(make_color_rgb(154, 128, 102));
    draw_rectangle(_rx - 4, _ry - 4, _rx + 4, _ry + 4, false);
    draw_set_color(make_color_rgb(240, 198, 72));
    draw_rectangle(_rx + round(_ca * 2) - 1, _ry + round(_sa * 2) - 1, _rx + round(_ca * 2) + 1, _ry + round(_sa * 2) + 1, false);
}

draw_set_color(_prev_c);
draw_set_alpha(_prev_a);
