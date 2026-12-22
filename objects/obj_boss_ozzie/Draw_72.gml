// --- Draw Begin: elementos de cenário dos 2 Atos (desenhados atrás do Player e do Ozzie) ---
var _prev_c  = draw_get_color();
var _prev_a  = draw_get_alpha();
var _prev_ha = draw_get_halign();
var _prev_va = draw_get_valign();

draw_set_alpha(1);

// --- Ato 1: Viga/Trilho Superior + indícios egípcios discretos + piso frágil -
draw_set_color(make_color_rgb(92, 68, 48));
draw_rectangle(16, act1_ceiling_y - 4, 464, act1_ceiling_y + 2, false);
draw_set_color(make_color_rgb(160, 166, 178));
draw_rectangle(16, act1_ceiling_y + 2, 464, act1_ceiling_y + 4, false);
draw_set_color(make_color_rgb(66, 48, 34));
for (var _bx = 48; _bx <= 432; _bx += 64) {
    draw_rectangle(_bx - 3, 16, _bx + 3, act1_ceiling_y + 2, false);
}

// Indícios discretos egípcios nas rochas de fundo (Ato 1)
draw_set_alpha(0.22);
draw_set_color(make_color_rgb(218, 178, 72));
draw_rectangle(64, 150, 88, 210, true);
draw_rectangle(392, 150, 416, 210, true);
draw_set_alpha(1);

// Rachaduras visuais no piso destrutível da Fase 1
if (!floor_broken) {
    draw_set_color(make_color_rgb(142, 102, 58));
    draw_rectangle(16, 240, 464, 244, false);
    draw_set_color(make_color_rgb(56, 38, 24));
    for (var _cx = 40; _cx <= 440; _cx += 40) {
        draw_line(_cx, 241, _cx + 6, 250);
        draw_line(_cx + 6, 250, _cx - 2, 255);
    }
}

// --- Ato 2: Subnível Egípcio (Pilares, Relevos Dourados, Trilhos Cruzados, Alavanca) ---
draw_set_alpha(0.32);
draw_set_color(make_color_rgb(186, 148, 78));
draw_rectangle(52,  320, 82,  480, false);
draw_rectangle(398, 320, 428, 480, false);
draw_set_color(make_color_rgb(240, 198, 74));
draw_rectangle(56,  330, 78,  340, false);
draw_rectangle(402, 330, 424, 340, false);
draw_rectangle(196, 348, 284, 392, true);
draw_circle(240, 370, 12, true);
draw_set_alpha(1);

// Viga/trilho superior do Ato 2
draw_set_color(make_color_rgb(104, 78, 44));
draw_rectangle(16, act2_ceiling_y - 4, 464, act2_ceiling_y + 2, false);
draw_set_color(make_color_rgb(220, 182, 74));
draw_rectangle(16, act2_ceiling_y + 2, 464, act2_ceiling_y + 4, false);

// Trilhos cruzados passando pelo meio da tela (conectando as 4 saídas de túneis)
draw_set_alpha(0.55);
draw_set_color(make_color_rgb(138, 148, 162));
for (var _ri = 0; _ri < array_length(tunnel_routes); _ri++) {
    var _rt = tunnel_routes[_ri];
    draw_line_width(_rt.sx, _rt.sy, _rt.ex, _rt.ey, 2);
}
draw_set_alpha(1);

// 4 Bocas de Túneis (2 esquerda, 2 direita) + sinalizador luminoso de Telegraph
var _mouths = [
    { mx: 16,  my: 482, side: -1, route_id: 0 },
    { mx: 464, my: 482, side:  1, route_id: 1 },
    { mx: 16,  my: 468, side: -1, route_id: 2 },
    { mx: 464, my: 468, side:  1, route_id: 3 }
];

for (var _m = 0; _m < array_length(_mouths); _m++) {
    var _tm   = _mouths[_m];
    var _is_t = (tunnel_telegraph_id == _tm.route_id && tunnel_telegraph_timer > 0);
    var _x1   = (_tm.side < 0) ? 4 : 460;
    var _x2   = (_tm.side < 0) ? 20 : 476;

    draw_set_color(make_color_rgb(16, 12, 18));
    draw_rectangle(_x1, _tm.my - 26, _x2, _tm.my + 2, false);
    draw_set_color(_is_t ? make_color_rgb(255, 206, 64) : make_color_rgb(112, 92, 68));
    draw_rectangle(_x1, _tm.my - 26, _x2, _tm.my + 2, true);

    if (_is_t) {
        var _blink = ((tunnel_telegraph_timer div 3) mod 2 == 0);
        var _ar    = tunnel_routes[_tm.route_id];

        draw_set_alpha(_blink ? 0.55 : 0.22);
        draw_set_color(make_color_rgb(255, 76, 48));
        draw_line_width(_ar.sx, _ar.sy - 12, _ar.ex, _ar.ey - 12, 6);

        draw_set_alpha(1);
        draw_set_color(_blink ? c_yellow : c_red);
        var _lx = (_tm.side < 0) ? 24 : 456;
        draw_circle(_lx, _tm.my - 22, _blink ? 6 : 4, false);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(c_white);
        draw_text((_tm.side < 0) ? 40 : 440, _tm.my - 32, "!");
    }
}

// Alavanca Central do Subnível (x = 240, y = 480)
draw_set_alpha(1);
draw_set_color(make_color_rgb(82, 86, 98));
draw_rectangle(lever_x - 10, lever_y - 6, lever_x + 10, lever_y, false);
draw_set_color(make_color_rgb(206, 212, 224));
draw_line_width(lever_x, lever_y - 5, lever_x + lever_state * 9, lever_y - 20, 2);
draw_set_color(make_color_rgb(220, 48, 42));
draw_circle(lever_x + lever_state * 9, lever_y - 21, 3, false);

draw_set_color(_prev_c);
draw_set_alpha(_prev_a);
draw_set_halign(_prev_ha);
draw_set_valign(_prev_va);
