var _prev_c = draw_get_color();
var _prev_a = draw_get_alpha();
var _rx     = round(x);
var _ry     = round(y);

// Feixe do farol frontal para máxima leitura durante a travessia
draw_set_alpha(0.28);
draw_set_color(make_color_rgb(255, 240, 140));
draw_triangle(
    _rx + facing * 16, _ry - 14,
    _rx + facing * 66, _ry - 26,
    _rx + facing * 66, _ry - 2,
    false
);

draw_set_alpha(1);

// Pilha de bananas de dinamite no carrinho
draw_set_color(make_color_rgb(220, 42, 34));
draw_rectangle(_rx - 10, _ry - 26, _rx + 10, _ry - 16, false);
draw_set_color(make_color_rgb(255, 198, 64));
draw_rectangle(_rx - 6, _ry - 28, _rx + 6, _ry - 23, false);

// Faísca intensa no topo
var _spark = ((current_time div 40) mod 2 == 0);
draw_set_color(_spark ? c_white : c_yellow);
draw_circle(_rx + facing * 6, _ry - 30, _spark ? 4 : 2.5, false);

// Caçamba metálica do carrinho de mineração
draw_set_color(make_color_rgb(64, 68, 78));
draw_rectangle(_rx - 17, _ry - 18, _rx + 17, _ry - 4, false);
draw_set_color(make_color_rgb(104, 112, 126));
draw_rectangle(_rx - 15, _ry - 16, _rx + 15, _ry - 6, false);
draw_set_color(make_color_rgb(235, 182, 48));
draw_rectangle(_rx - 15, _ry - 13, _rx + 15, _ry - 11, false);

// Farol aceso na dianteira
draw_set_color(c_white);
draw_circle(_rx + facing * 16, _ry - 13, 3, false);

// Rodas
draw_set_color(make_color_rgb(36, 36, 42));
draw_circle(_rx - 10, _ry - 3, 4, false);
draw_circle(_rx + 10, _ry - 3, 4, false);
draw_set_color(c_ltgray);
draw_point(_rx - 10 + lengthdir_x(2, wheel_rot), _ry - 3 + lengthdir_y(2, wheel_rot));
draw_point(_rx + 10 + lengthdir_x(2, wheel_rot), _ry - 3 + lengthdir_y(2, wheel_rot));

draw_set_color(_prev_c);
draw_set_alpha(_prev_a);
