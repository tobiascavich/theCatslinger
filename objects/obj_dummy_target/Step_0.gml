// Gravidade simples para assentar no tilemap
var _on_ground = place_meeting(x, y + 1, solids);
if (_on_ground) {
    if (vsp > 0) { vsp = 0; y_rem = 0; }
} else {
    vsp = min(vsp + global.cfg.player.gravity, global.cfg.player.max_fall_speed);
}

y_rem += vsp;
var _my = (y_rem >= 0) ? floor(y_rem) : ceil(y_rem);
y_rem -= _my;
if (_my != 0) {
    var _hit = move_and_collide(0, _my, solids, abs(_my), undefined, undefined, 0, -1);
    if (array_length(_hit) > 0) { vsp = 0; y_rem = 0; }
}

if (hit_flash > 0)  hit_flash--;
if (heal_flash > 0) heal_flash--;

if (respawn_timer > 0) {
    respawn_timer--;
    if (respawn_timer <= 0) {
        hp                    = max_hp;
        hurtbox.active        = true;
        contact_hitbox.active = true;
    }
}
