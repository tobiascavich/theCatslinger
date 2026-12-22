// --- Dinamite do Ozzie (03_Enemies/Boss_Ozzie/Objects) -----------------------
// Modos:
//   "thrown"        -> Ataque 1 (Pavio Curto): arco parabólico + rola até parede ou detona no contato
//   "ceiling"       -> Ataque 2 (Trilho Aéreo): presa no teto, explode em sequência e derruba rocha
//   "floor_breaker" -> Transição Playing Possum: quebra visualmente o piso da Fase 1
if (!variable_global_exists("cfg")) config_load();
combat_init();

if (!variable_instance_exists(id, "mode"))             mode             = "thrown";
if (!variable_instance_exists(id, "dir"))              dir              = -1;
if (!variable_instance_exists(id, "vx"))               vx               = -3.0;
if (!variable_instance_exists(id, "vy"))               vy               = -5.4;
if (!variable_instance_exists(id, "grav"))             grav             = 0.24;
if (!variable_instance_exists(id, "bounce_damp"))      bounce_damp      = 0.45;
if (!variable_instance_exists(id, "roll_speed"))       roll_speed       = 2.4;
if (!variable_instance_exists(id, "life"))             life             = 180;
if (!variable_instance_exists(id, "dmg"))              dmg              = 15;
if (!variable_instance_exists(id, "explosion_radius")) explosion_radius = 24;
if (!variable_instance_exists(id, "explosion_frames")) explosion_frames = 10;
if (!variable_instance_exists(id, "arena_left"))       arena_left       = 16;
if (!variable_instance_exists(id, "arena_right"))      arena_right      = 464;

if (!variable_instance_exists(id, "fuse_timer"))       fuse_timer       = 60;
if (!variable_instance_exists(id, "fuse_max"))         fuse_max         = 60;
if (!variable_instance_exists(id, "order_num"))        order_num        = 1;
if (!variable_instance_exists(id, "rock_gravity"))     rock_gravity     = 0.28;
if (!variable_instance_exists(id, "rock_max_fall"))    rock_max_fall    = 6.5;
if (!variable_instance_exists(id, "rock_damage"))      rock_damage      = 16;

var _layer = layer_get_id("Tiles_Solid");
var _tm    = (_layer != -1) ? layer_tilemap_get_id(_layer) : -1;
solids     = (_tm != -1) ? [_tm] : [];

facing        = dir;
spin_angle    = 0;
rolling       = false;
exploding     = false;
explode_timer = 0;
hitbox        = undefined;

detonate = function() {
    if (exploding) return;
    exploding     = true;
    explode_timer = explosion_frames;
    vx            = 0;
    vy            = 0;

    if (is_struct(hitbox)) {
        hitbox.w      = explosion_radius * 2;
        hitbox.h      = explosion_radius * 2;
        hitbox.active = true;
    }

    if (instance_exists(obj_game_controller)) {
        instance_find(obj_game_controller, 0).screen_shake(6, 2);
    }
};

on_hit_confirm = function(_self, _hurtbox) {
    if (!instance_exists(_self)) return;
    if (!_self.exploding) {
        _self.detonate();
    }
};

if (mode == "thrown") {
    hitbox = global.combat.register_hitbox(
        new Hitbox(id, CombatTeam.ENEMY, 0, 0, 12, 12, dmg, 0, 0, true, on_hit_confirm)
    );
}
