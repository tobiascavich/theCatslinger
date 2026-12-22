var _prev_c = draw_get_color();
var _prev_a = draw_get_alpha();
var _rx     = round(x);
var _ry     = round(y);

if (shattering) {
    var _t = 1 - (shatter_timer / 10);
    var _d = round(_t * 14);
    draw_set_alpha(1 - _t);
    draw_set_color(make_color_rgb(156, 134, 108));
    draw_rectangle(_rx - 8 - _d, _ry - 4 - _d * 0.5, _rx - 3 - _d, _ry + 1 - _d * 0.5, false);
    draw_rectangle(_rx + 3 + _d, _ry - 4 - _d * 0.5, _rx + 8 + _d, _ry + 1 - _d * 0.5, false);
    draw_rectangle(_rx - 3, _ry - 8 - _d, _rx + 3, _ry - 3 - _d, false);
} else {
    // Rocha de mina facetada com brilho de minério/ouro
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(76, 62, 54));
    draw_rectangle(_rx - 9, _ry - 9, _rx + 9, _ry + 9, false);
    draw_set_color(make_color_rgb(138, 114, 92));
    draw_rectangle(_rx - 7, _ry - 7, _rx + 7, _ry + 7, false);
    draw_set_color(make_color_rgb(184, 158, 126));
    draw_rectangle(_rx - 6, _ry - 6, _rx + 2, _ry - 2, false);
    draw_set_color(make_color_rgb(236, 194, 72));
    draw_rectangle(_rx + 2, _ry + 1, _rx + 5, _ry + 4, false);
}

draw_set_color(_prev_c);
draw_set_alpha(_prev_a);
