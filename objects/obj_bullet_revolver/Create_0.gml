// --- Projétil de Arma de Fogo do Player (01_Player/Objects) ------------------
// Suporta disparo linear (Revólver / Scattergun) e arco explosivo AOE (Dinamite).
if (!variable_global_exists("cfg")) config_load();
combat_init();

var _rv = global.cfg.revolver;

// Parâmetros opcionais vindos do instance_create_layer(..., struct)
if (!variable_instance_exists(id, "dir"))              dir              = 1;
if (!variable_instance_exists(id, "angle"))            angle            = (dir >= 0) ? 0 : 180;
if (!variable_instance_exists(id, "spd"))              spd              = _rv.bullet_speed;
if (!variable_instance_exists(id, "dmg"))              dmg              = _rv.damage;
if (!variable_instance_exists(id, "life"))             life             = _rv.bullet_life_frames;
if (!variable_instance_exists(id, "tint"))             tint             = c_white;
if (!variable_instance_exists(id, "is_explosive"))     is_explosive     = false;
if (!variable_instance_exists(id, "arc_vy"))           arc_vy           = -4.6;
if (!variable_instance_exists(id, "arc_gravity"))      arc_gravity      = 0.24;
if (!variable_instance_exists(id, "explosion_radius")) explosion_radius = 34;

facing       = dir;
image_xscale = 1;
image_blend  = tint;

if (is_explosive) {
    vx = dir * spd;
    vy = arc_vy;
    image_angle = 0;
} else {
    vx = lengthdir_x(spd, angle);
    vy = lengthdir_y(spd, angle);
    image_angle = angle;
}

exploding     = false;
explode_timer = 0;
explode_max   = 10;
bounced       = false;
spin_angle    = 0;

var _layer = layer_get_id("Tiles_Solid");
var _tm    = (_layer != -1) ? layer_tilemap_get_id(_layer) : -1;
solids     = (_tm != -1) ? [_tm] : [];

detonate = function() {
    if (exploding) return;
    exploding     = true;
    explode_timer = explode_max;
    vx            = 0;
    vy            = 0;
    hitbox.w      = explosion_radius * 2;
    hitbox.h      = explosion_radius * 2;
    hitbox.active = true;
    hitbox.reset_hits();

    if (instance_exists(obj_game_controller)) {
        var _gc = instance_find(obj_game_controller, 0);
        _gc.screen_shake(6, 2);
    }
};

on_hit_confirm = function(_self, _hurtbox) {
    if (!instance_exists(_self)) return;
    if (_self.is_explosive) {
        if (!_self.exploding) {
            _self.detonate();
            // Evita acertar o mesmo alvo duas vezes na transição de impacto -> explosão AOE
            _self.hitbox.mark_hit(_hurtbox);
        }
    } else {
        _self.hitbox.active = false;
        instance_destroy(_self);
    }
};

// Hitbox dedicada do projétil (CombatTeam.PLAYER, single_hit = true)
hitbox = global.combat.register_hitbox(
    new Hitbox(id, CombatTeam.PLAYER, 0, 0, is_explosive ? 12 : 10, is_explosive ? 10 : 6, dmg, 0, 0, true, on_hit_confirm)
);
