// --- Draw Begin: Cenário da Arena do Ozzie em 2 Atos (atrás do Player e do Ozzie) ---
var _prev_c  = draw_get_color();
var _prev_a  = draw_get_alpha();
var _prev_ha = draw_get_halign();
var _prev_va = draw_get_valign();

draw_set_alpha(1);

// =============================================================================
// 1. ATO 1 (x = 480..960): Viga + 5 Buracos + Gancho Central + Piso Frágil
// =============================================================================
draw_set_color(make_color_rgb(92, 68, 48));
draw_rectangle(arena_left, act1_ceiling_y - 6, arena_right, act1_ceiling_y + 2, false);
draw_set_color(make_color_rgb(138, 120, 96));
draw_rectangle(arena_left, act1_ceiling_y + 2, arena_right, act1_ceiling_y + 4, false);

// 5 Buracos/fendas estruturais no teto do Ato 1 (alvos das bombas do gancho)
for (var _h1 = 0; _h1 < array_length(ceiling_holes); _h1++) {
    var _hx1 = ceiling_holes[_h1];
    draw_set_color(make_color_rgb(22, 16, 20));
    draw_rectangle(_hx1 - 14, 14, _hx1 + 14, act1_ceiling_y + 4, false);
    draw_set_color(make_color_rgb(112, 84, 56));
    draw_rectangle(_hx1 - 16, 16, _hx1 - 13, act1_ceiling_y + 5, false);
    draw_rectangle(_hx1 + 13, 16, _hx1 + 16, act1_ceiling_y + 5, false);
}

// Gancho metálico central no teto do Ato 1 (x = 720)
var _hkx = get_ceiling_hook_x();
draw_set_color(make_color_rgb(142, 150, 166));
draw_rectangle(_hkx - 3, act1_ceiling_y - 2, _hkx + 3, act1_ceiling_y + 5, false);
draw_set_color(make_color_rgb(220, 186, 84));
draw_circle(_hkx, act1_ceiling_y + 7, 5, true);
draw_circle(_hkx, act1_ceiling_y + 7, 4, true);

// Indícios discretos egípcios nas rochas de fundo (Ato 1)
draw_set_alpha(0.22);
draw_set_color(make_color_rgb(218, 178, 72));
draw_rectangle(arena_x0 + 64,  150, arena_x0 + 88,  210, true);
draw_rectangle(arena_x0 + 392, 150, arena_x0 + 416, 210, true);
draw_set_alpha(1);

// Rachaduras visuais no piso destrutível da Fase 1
if (!floor_broken) {
    draw_set_color(make_color_rgb(142, 102, 58));
    draw_rectangle(arena_left, 240, arena_right, 244, false);
    draw_set_color(make_color_rgb(56, 38, 24));
    for (var _cx = arena_left + 24; _cx <= arena_right - 24; _cx += 40) {
        draw_line(_cx, 241, _cx + 6, 250);
        draw_line(_cx + 6, 250, _cx - 2, 255);
    }
}

// =============================================================================
// 2. ATO 2 (x = 480..960): Subnível Egípcio Liso (teto já desabado — sem gancho/buracos)
// =============================================================================
draw_set_alpha(0.32);
draw_set_color(make_color_rgb(186, 148, 78));
draw_rectangle(arena_x0 + 52,  320, arena_x0 + 82,  480, false);
draw_rectangle(arena_x0 + 398, 320, arena_x0 + 428, 480, false);
draw_set_color(make_color_rgb(240, 198, 74));
draw_rectangle(arena_x0 + 56,  330, arena_x0 + 78,  340, false);
draw_rectangle(arena_x0 + 402, 330, arena_x0 + 424, 340, false);
draw_rectangle(arena_x0 + 196, 348, arena_x0 + 284, 392, true);
draw_circle(arena_x0 + 240, 370, 12, true);
draw_set_alpha(1);

// Bordas quebradas nas extremidades do teto do Ato 2 (mostra o rombo aberto pela explosão do Ato 1)
draw_set_color(make_color_rgb(104, 78, 52));
draw_rectangle(arena_left, 258, arena_left + 22, 272, false);
draw_rectangle(arena_left, 272, arena_left + 12, 280, false);
draw_rectangle(arena_right - 22, 258, arena_right, 272, false);
draw_rectangle(arena_right - 12, 272, arena_right, 280, false);

// Friso dourado no piso liso do Subnível Egípcio (y = 480)
draw_set_color(make_color_rgb(182, 142, 62));
draw_rectangle(arena_left, 480, arena_right, 483, false);
draw_set_color(make_color_rgb(96, 70, 34));
for (var _ex = arena_left + 16; _ex <= arena_right - 16; _ex += 32) {
    draw_rectangle(_ex - 2, 481, _ex + 2, 483, false);
}

draw_set_color(_prev_c);
draw_set_alpha(_prev_a);
draw_set_halign(_prev_ha);
draw_set_valign(_prev_va);
