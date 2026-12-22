// --- Pedra de Desabamento do Ozzie (Ataque 2 — Trilho Aéreo) -----------------
if (!variable_global_exists("cfg")) config_load();
combat_init();

if (!variable_instance_exists(id, "grav"))     grav     = 0.28;
if (!variable_instance_exists(id, "max_fall")) max_fall = 6.5;
if (!variable_instance_exists(id, "dmg"))      dmg      = 16;

start_y       = y;
vsp           = 1.2;
shattering    = false;
shatter_timer = 0;

var _layer = layer_get_id("Tiles_Solid");
var _tm    = (_layer != -1) ? layer_tilemap_get_id(_layer) : -1;
solids     = (_tm != -1) ? [_tm] : [];

shatter = function() {
    if (shattering) return;
    shattering    = true;
    shatter_timer = 10;
    vsp           = 0;
    hitbox.active = false;
};

on_hit_confirm = function(_self, _hurtbox) {
    if (instance_exists(_self)) {
        _self.shatter();
    }
};

hitbox = global.combat.register_hitbox(
    new Hitbox(id, CombatTeam.ENEMY, 0, 0, 18, 18, dmg, 0, 0, true, on_hit_confirm)
);
