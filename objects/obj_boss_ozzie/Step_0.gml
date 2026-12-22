// Atualiza estilhaços visuais do piso destruído
for (var _i = array_length(floor_debris) - 1; _i >= 0; _i--) {
    var _d = floor_debris[_i];
    _d.vy += 0.28;
    _d.px += _d.vx;
    _d.py += _d.vy;
    _d.life--;
    if (_d.life <= 0) array_delete(floor_debris, _i, 1);
}

if (hit_flash  > 0) hit_flash--;
if (heal_flash > 0) heal_flash--;
if (tunnel_telegraph_timer > 0) tunnel_telegraph_timer--;

// Pausa IA e física durante o Duelo QTE
if (global.duel.is_active()) exit;

// 1. Sensor de chão
on_ground = !hanging && place_meeting(x, y + 1, solids);

// 2. Gravidade controlada por estado
if (on_ground) {
    if (vsp > 0) { vsp = 0; y_rem = 0; }
} else if (fsm.current_state.uses_gravity) {
    vsp = min(vsp + cfg.gravity, cfg.max_fall_speed);
}

// 3. Executa estado atual da FSM
fsm.step();

// 4. Movimento sub-pixel com move_and_collide (desligado enquanto pendurado no trilho)
if (!hanging) {
    x_rem += hsp;
    var _mx = (x_rem >= 0) ? floor(x_rem) : ceil(x_rem);
    x_rem -= _mx;
    if (_mx != 0) {
        var _hx = move_and_collide(_mx, 0, solids, abs(_mx), undefined, undefined, -1, 0);
        if (array_length(_hx) > 0) x_rem = 0;
    }

    y_rem += vsp;
    var _my = (y_rem >= 0) ? floor(y_rem) : ceil(y_rem);
    y_rem -= _my;
    if (_my != 0) {
        var _hy = move_and_collide(0, _my, solids, abs(_my), undefined, undefined, 0, -1);
        if (array_length(_hy) > 0) { vsp = 0; y_rem = 0; }
    }
}
