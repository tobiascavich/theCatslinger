// --- Carrinho Explosivo do Ozzie (Ataque 3 — Exclusivo Fase 2) ---------------
if (!variable_global_exists("cfg")) config_load();
combat_init();

if (!variable_instance_exists(id, "route_id"))     route_id     = 0;
if (!variable_instance_exists(id, "sx"))           sx           = -20;
if (!variable_instance_exists(id, "sy"))           sy           = 482;
if (!variable_instance_exists(id, "ex"))           ex           = 500;
if (!variable_instance_exists(id, "ey"))           ey           = 482;
if (!variable_instance_exists(id, "start_spd"))    start_spd    = 2.6;
if (!variable_instance_exists(id, "spd"))          spd          = 5.0;
if (!variable_instance_exists(id, "accel_frames")) accel_frames = 18;
if (!variable_instance_exists(id, "dmg"))          dmg          = 24;
if (!variable_instance_exists(id, "kb_x"))         kb_x         = 3.6;
if (!variable_instance_exists(id, "kb_y"))         kb_y         = -4.2;

x          = sx;
y          = sy;
total_dist = max(1, point_distance(sx, sy, ex, ey));
dist_done  = 0;
age        = 0;
facing     = (ex >= sx) ? 1 : -1;
wheel_rot  = 0;

if (instance_exists(obj_game_controller)) {
    instance_find(obj_game_controller, 0).screen_shake(8, 2);
}

// Hitbox de alto dano cobrindo a faixa de colisão do piso irregular
hitbox = global.combat.register_hitbox(
    new Hitbox(id, CombatTeam.ENEMY, 0, -13, 30, 26, dmg, kb_x, kb_y, true)
);
