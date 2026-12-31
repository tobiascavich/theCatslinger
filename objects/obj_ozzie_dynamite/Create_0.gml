// --- Dinamite do Ozzie (03_Enemies/Boss_Ozzie/Objects) -----------------------
// Modos:
//   "thrown"         -> Ataque 1A (Pavio Curto): arco parabólico + rola no piso
//   "straight"       -> Ataque 1B (Salto Dinamite): linha reta do ápice do pulo (cobre 2/3 da sala)
//   "ceiling_flight" -> Ataque 2 (Gancho no Teto): voando da mão do Ozzie até o buraco do teto
//   "ceiling"        -> Ataque 2 (Gancho no Teto): encaixada no buraco, explode e derruba rocha grande
//   "chain_bomb"     -> Ataque 3 (Chain Blast — Fase 2): cai no piso e explode em coluna de fogo sequencial
//   "floor_breaker"  -> Transição Playing Possum: quebra o piso da Fase 1
if (!variable_global_exists("cfg")) config_load();
combat_init();

if (!variable_instance_exists(id, "mode"))                 mode                 = "thrown";
if (!variable_instance_exists(id, "dir"))                  dir                  = -1;
if (!variable_instance_exists(id, "vx"))                   vx                   = -3.0;
if (!variable_instance_exists(id, "vy"))                   vy                   = -5.4;
if (!variable_instance_exists(id, "grav"))                 grav                 = 0.24;
if (!variable_instance_exists(id, "bounce_damp"))          bounce_damp          = 0.45;
if (!variable_instance_exists(id, "roll_speed"))           roll_speed           = 2.4;
if (!variable_instance_exists(id, "life"))                 life                 = 180;
if (!variable_instance_exists(id, "dmg"))                  dmg                  = 15;
if (!variable_instance_exists(id, "kb_x"))                 kb_x                 = 0;
if (!variable_instance_exists(id, "kb_y"))                 kb_y                 = 0;
if (!variable_instance_exists(id, "explosion_radius"))     explosion_radius     = 24;
if (!variable_instance_exists(id, "explosion_frames"))     explosion_frames     = 10;
if (!variable_instance_exists(id, "arena_left"))           arena_left           = 16;
if (!variable_instance_exists(id, "arena_right"))          arena_right          = 464;

if (!variable_instance_exists(id, "start_x"))              start_x              = x;
if (!variable_instance_exists(id, "start_y"))              start_y              = y;
if (!variable_instance_exists(id, "target_x"))             target_x             = x;
if (!variable_instance_exists(id, "target_y"))             target_y             = y;
if (!variable_instance_exists(id, "flight_frames"))        flight_frames        = 14;

if (!variable_instance_exists(id, "fuse_timer"))           fuse_timer           = 60;
if (!variable_instance_exists(id, "fuse_max"))             fuse_max             = 60;
if (!variable_instance_exists(id, "order_num"))            order_num            = 1;

if (!variable_instance_exists(id, "pillar_width"))         pillar_width         = 34;
if (!variable_instance_exists(id, "pillar_hitbox_width"))  pillar_hitbox_width  = 28;
if (!variable_instance_exists(id, "pillar_height"))        pillar_height        = 168;
if (!variable_instance_exists(id, "pillar_active_frames")) pillar_active_frames = 14;

if (!variable_instance_exists(id, "rock_size"))            rock_size            = 36;
if (!variable_instance_exists(id, "rock_hitbox_size"))     rock_hitbox_size     = 32;
if (!variable_instance_exists(id, "rock_gravity"))         rock_gravity         = 0.26;
if (!variable_instance_exists(id, "rock_max_fall"))        rock_max_fall        = 6.4;
if (!variable_instance_exists(id, "rock_damage"))          rock_damage          = 18;
if (!variable_instance_exists(id, "shard_damage"))         shard_damage         = 10;
if (!variable_instance_exists(id, "shard_gravity"))        shard_gravity        = 0.28;
if (!variable_instance_exists(id, "shard_inner_vx"))       shard_inner_vx       = 1.15;
if (!variable_instance_exists(id, "shard_inner_vy"))       shard_inner_vy       = -4.2;
if (!variable_instance_exists(id, "shard_outer_vx"))       shard_outer_vx       = 2.25;
if (!variable_instance_exists(id, "shard_outer_vy"))       shard_outer_vy       = -3.1;
if (!variable_instance_exists(id, "shard_max_life"))       shard_max_life       = 55;

var _layer = layer_get_id("Tiles_Solid");
var _tm    = (_layer != -1) ? layer_tilemap_get_id(_layer) : -1;
solids     = (_tm != -1) ? [_tm] : [];

facing        = dir;
spin_angle    = 0;
flight_t      = 0;
rolling       = false;
grounded      = false;
exploding     = false;
explode_timer = 0;
hitbox        = undefined;

if (mode == "chain_bomb") {
    vx = 0;
    vy = 1.6;
}

detonate = function() {
    if (exploding) return;
    exploding     = true;
    explode_timer = explosion_frames;
    vx            = 0;
    vy            = 0;

    if (mode == "chain_bomb") {
        y = target_y;
        if (is_struct(hitbox)) {
            hitbox.w      = pillar_hitbox_width;
            hitbox.h      = pillar_height;
            hitbox.off_y  = -round(pillar_height * 0.5);
            hitbox.active = true;
            hitbox.reset_hits();
        }
        if (instance_exists(obj_game_controller)) {
            instance_find(obj_game_controller, 0).screen_shake(6, 2);
        }
        return;
    }

    if (is_struct(hitbox)) {
        if (mode == "straight") {
            hitbox.w     = explosion_radius * 2;
            hitbox.h     = round(explosion_radius * 1.25);
            hitbox.off_y = -round(explosion_radius * 0.45);
        } else {
            hitbox.w = explosion_radius * 2;
            hitbox.h = explosion_radius * 2;
        }
        hitbox.active = true;
    }

    if (instance_exists(obj_game_controller)) {
        var _mag = (mode == "straight") ? 3 : 2;
        instance_find(obj_game_controller, 0).screen_shake(7, _mag);
    }
};

on_hit_confirm = function(_self, _hurtbox) {
    if (!instance_exists(_self)) return;
    if (!_self.exploding) {
        _self.detonate();
    }
};

if (mode == "thrown" || mode == "straight") {
    hitbox = global.combat.register_hitbox(
        new Hitbox(id, CombatTeam.ENEMY, 0, 0, 12, 12, dmg, 0, 0, true, on_hit_confirm)
    );
} else if (mode == "chain_bomb") {
    hitbox = global.combat.register_hitbox(
        new Hitbox(id, CombatTeam.ENEMY, 0, -round(pillar_height * 0.5), pillar_hitbox_width, pillar_height, dmg, kb_x, kb_y, true)
    );
    hitbox.active = false;
}
