// --- Projétil de Arma de Fogo do Player (01_Player/Objects) ------------------
// Suporta disparo reto (Revólver) ou em leque/ângulo (Scattergun e futuras armas de chefe).
if (!variable_global_exists("cfg")) config_load();
combat_init();

var _rv = global.cfg.revolver;

// Parâmetros opcionais vindos do instance_create_layer(..., struct)
if (!variable_instance_exists(id, "dir"))   dir   = 1;
if (!variable_instance_exists(id, "angle")) angle = (dir >= 0) ? 0 : 180;
if (!variable_instance_exists(id, "spd"))   spd   = _rv.bullet_speed;
if (!variable_instance_exists(id, "dmg"))   dmg   = _rv.damage;
if (!variable_instance_exists(id, "life"))  life  = _rv.bullet_life_frames;
if (!variable_instance_exists(id, "tint"))  tint  = c_white;

vx           = lengthdir_x(spd, angle);
vy           = lengthdir_y(spd, angle);
facing       = dir;
image_xscale = 1;
image_angle  = angle;
image_blend  = tint;

var _layer = layer_get_id("Tiles_Solid");
var _tm    = (_layer != -1) ? layer_tilemap_get_id(_layer) : -1;
solids     = (_tm != -1) ? [_tm] : [];

on_hit_confirm = function(_self, _hurtbox) {
    if (instance_exists(_self)) {
        _self.hitbox.active = false;
        instance_destroy(_self);
    }
};

// Hitbox dedicada do projétil (CombatTeam.PLAYER, single_hit = true)
hitbox = global.combat.register_hitbox(
    new Hitbox(id, CombatTeam.PLAYER, 0, 0, 10, 6, dmg, 0, 0, true, on_hit_confirm)
);
