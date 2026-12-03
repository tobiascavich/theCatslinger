if (!show_debug) exit;

var _prev_color = draw_get_color();
var _prev_alpha = draw_get_alpha();
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// Painel superior esquerdo: telemetria da FSM e física
draw_set_color(c_black);
draw_set_alpha(0.55);
draw_rectangle(4, 4, 240, 46, false);

draw_set_alpha(1);
draw_set_color(c_white);

if (instance_exists(obj_player)) {
    var _p = instance_find(obj_player, 0);
    draw_text(8,  6, "STATE: " + _p.fsm.current_name + "  |  FPS: " + string(fps));
    draw_text(8, 19, "SPD: " + string_format(_p.hsp, 1, 2) + ", " + string_format(_p.vsp, 1, 2)
                   + "  GND:" + string(_p.on_ground) + " WALL:" + string(_p.on_wall));
    draw_text(8, 32, "AIR DASH: " + string(_p.air_dashes_left)
                   + "  CD: " + string(_p.dash_cd)
                   + "  FACING: " + string(_p.facing));
} else {
    draw_text(8, 6, "obj_player ausente na room | FPS: " + string(fps));
}

// Barra inferior: controles do protótipo
draw_set_color(c_black);
draw_set_alpha(0.55);
draw_rectangle(4, view_h - 18, view_w - 4, view_h - 4, false);

draw_set_alpha(1);
draw_set_color(c_ltgray);
draw_text(8, view_h - 17, "Move:WASD  Jump:J/Space  Dash:K/Shift  Reset:R  HUD:F3");

draw_set_color(_prev_color);
draw_set_alpha(_prev_alpha);
