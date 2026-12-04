var _c = global.cfg.player;

// 1. Leitura centralizada de inputs (teclado + gamepad + buffers atualizados no Begin Step)
input_x        = global.input.move_x;
input_y        = global.input.move_y;
jump_pressed   = global.input.pressed("jump");
jump_held      = global.input.held("jump");
jump_buffered  = global.input.buffered("jump");
dash_pressed   = global.input.pressed("dash");
dash_held      = global.input.held("dash");
dash_buffered  = global.input.buffered("dash");
fire_pressed   = global.input.pressed("fire");
fire_buffered  = global.input.buffered("fire");
melee_pressed  = global.input.pressed("melee");
melee_buffered = global.input.buffered("melee");

// 2. Sensores de ambiente (posição inteira => leitura exata de 1px) + timers de Game Feel
on_ground = place_meeting(x, y + 1, solids);
on_wall   = place_meeting(x + 1, y, solids) - place_meeting(x - 1, y, solids);

if (dash_cd > 0)          dash_cd--;
if (melee_cd > 0)         melee_cd--;
if (shoot_pose_timer > 0) shoot_pose_timer--;

// Rotação de arma de fogo no slot Ranged (B / S ou Gamepad LT)
if (global.input.pressed("weapon_next") && !fsm.is_in("Dead") && !fsm.is_in("DuelQTE")) {
    global.weapons.next_ranged();
}

if (on_ground) {
    coyote_timer      = _c.coyote_time_frames;
    wall_coyote_timer = 0;
    last_wall_dir     = 0;
    air_dashes_left   = _c.air_dash_max;
} else if (coyote_timer > 0) {
    coyote_timer--;
}

if (!on_ground && on_wall != 0) {
    wall_coyote_timer = _c.coyote_time_frames;
    last_wall_dir     = on_wall;
} else if (wall_coyote_timer > 0) {
    wall_coyote_timer--;
}

// 3. Gravidade — cada estado declara se usa (uses_gravity), sem depender do nome
if (on_ground) {
    if (vsp > 0) { vsp = 0; y_rem = 0; }
} else if (fsm.current_state.uses_gravity) {
    vsp = min(vsp + _c.gravity, _c.max_fall_speed);
}

// 4. FSM (estados definem hsp/vsp e transições; enter aplica no mesmo frame)
fsm.step();

// 4b. Disparo paralelo do Revólver (Run & Gun) e retorno suave da pose de disparo
try_fire();

if (shoot_pose_timer <= 0) {
    if (fsm.is_in("Idle") && sprite_index == spr_player_shoot_idle) {
        anim_play(spr_player_idle, true);
    } else if (fsm.is_in("Run") && sprite_index == spr_player_shoot_run) {
        sprite_index = spr_player_run;
        anim_loop    = true;
    }
}

// 5. Movimento sub-pixel + colisão nativa
//    Move só pixels inteiros (1 iteração por pixel) e guarda a fração para o próximo frame.
//    max_y_move/max_x_move = 0 impede o "deslize" perpendicular do move_and_collide.
x_rem += hsp;
var _mx = (x_rem >= 0) ? floor(x_rem) : ceil(x_rem);
x_rem -= _mx;
if (_mx != 0) {
    var _hit_x = move_and_collide(_mx, 0, solids, abs(_mx), undefined, undefined, -1, 0);
    if (array_length(_hit_x) > 0) x_rem = 0;
}

y_rem += vsp;
var _my = (y_rem >= 0) ? floor(y_rem) : ceil(y_rem);
y_rem -= _my;
if (_my != 0) {
    var _hit_y = move_and_collide(0, _my, solids, abs(_my), undefined, undefined, 0, -1);
    if (array_length(_hit_y) > 0) { vsp = 0; y_rem = 0; }
}

// 6. Espelhamento visual e feedback de i-frames (mask_index 14x30 é simétrica em xorigin=32)
image_xscale = facing;
if (hurtbox.is_invulnerable() && !fsm.is_in("Dead")) {
    image_alpha = ((hurtbox.invuln_timer div 3) mod 2 == 0) ? 0.35 : 1.0;
} else {
    image_alpha = 1.0;
}
