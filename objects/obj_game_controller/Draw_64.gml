if (!show_debug) exit;

var _prev_color = draw_get_color();
var _prev_alpha = draw_get_alpha();
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// Painel superior esquerdo: telemetria da FSM, física, combate e Game Feel
draw_set_color(c_black);
draw_set_alpha(0.55);
draw_rectangle(4, 4, 276, 72, false);

draw_set_alpha(1);
draw_set_color(c_white);

var _dev = (global.input.last_device == "gamepad")
         ? ("GP#" + string(global.input.gamepad_slot))
         : "KB";

if (instance_exists(obj_player)) {
    var _p = instance_find(obj_player, 0);
    draw_text(8,  6, "STATE: " + _p.fsm.current_name + "  |  FPS: " + string(fps) + "  |  " + _dev);
    draw_text(8, 19, "HP: " + string(_p.hp) + "/" + string(_p.max_hp)
                   + "  IFR: " + string(_p.hurtbox.invuln_timer)
                   + "  GND:" + string(_p.on_ground) + " WALL:" + string(_p.on_wall));
    draw_text(8, 32, "SPD: " + string_format(_p.hsp, 1, 2) + ", " + string_format(_p.vsp, 1, 2)
                   + "  ADASH:" + string(_p.air_dashes_left) + " CD:" + string(_p.dash_cd));
    draw_text(8, 45, "COYOTE: " + string(_p.coyote_timer) + "  WCOY: " + string(_p.wall_coyote_timer)
                   + "  BUF J:" + string(global.input.buffer_time("jump"))
                   + " D:" + string(global.input.buffer_time("dash")));
    draw_set_color(c_ltgray);
    draw_text(8, 58, "BOX: Green=Phys  Cyan=Hurt  Yellow=iFr  Red=Hit");
} else {
    draw_text(8, 6, "obj_player ausente na room | FPS: " + string(fps) + " | " + _dev);
}

// Barra inferior: controles do protótipo
draw_set_color(c_black);
draw_set_alpha(0.55);
draw_rectangle(4, view_h - 18, view_w - 4, view_h - 4, false);

draw_set_alpha(1);
draw_set_color(c_ltgray);
draw_text(8, view_h - 17, "Move:WASD/Arrows  Jump:J/Space/Z  Dash:K/Shift/C  Gamepad:OK  R:Reset  F3:HUD");

draw_set_color(_prev_color);
draw_set_alpha(_prev_alpha);
