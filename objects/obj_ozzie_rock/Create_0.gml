// --- Pedra de Desabamento do Ozzie (Estilo Guts Man) -------------------------
// is_shard = false -> Rocha grande (36x36) que cai do buraco no teto e se quebra em 4 fragmentos.
// is_shard = true  -> Fragmento menor (12x12) em arco curto na região de impacto que fere a Catslinger.
if (!variable_global_exists("cfg")) config_load();
combat_init();

if (!variable_instance_exists(id, "is_shard"))       is_shard       = false;
if (!variable_instance_exists(id, "rock_size"))      rock_size      = 36;
if (!variable_instance_exists(id, "hitbox_size"))    hitbox_size    = 32;
if (!variable_instance_exists(id, "grav"))           grav           = 0.26;
if (!variable_instance_exists(id, "max_fall"))       max_fall       = 6.4;
if (!variable_instance_exists(id, "dmg"))            dmg            = 18;
if (!variable_instance_exists(id, "vx"))             vx             = 0;
if (!variable_instance_exists(id, "vy"))             vy             = 1.2;
if (!variable_instance_exists(id, "life"))           life           = 55;

if (!variable_instance_exists(id, "shard_damage"))   shard_damage   = 10;
if (!variable_instance_exists(id, "shard_gravity"))  shard_gravity  = 0.28;
if (!variable_instance_exists(id, "shard_inner_vx")) shard_inner_vx = 1.15;
if (!variable_instance_exists(id, "shard_inner_vy")) shard_inner_vy = -4.2;
if (!variable_instance_exists(id, "shard_outer_vx")) shard_outer_vx = 2.25;
if (!variable_instance_exists(id, "shard_outer_vy")) shard_outer_vy = -3.1;
if (!variable_instance_exists(id, "shard_max_life")) shard_max_life = 55;

start_y       = y;
age           = 0;
spin_angle    = 0;
shattering    = false;
shatter_timer = 0;

var _layer = layer_get_id("Tiles_Solid");
var _tm    = (_layer != -1) ? layer_tilemap_get_id(_layer) : -1;
solids     = (_tm != -1) ? [_tm] : [];

spawn_shards = function() {
    // 4 fragmentos estilo Guts Man em arcos curtos apenas na região de colisão
    var _arcs = [
        { svx: -shard_inner_vx, svy: shard_inner_vy },
        { svx:  shard_inner_vx, svy: shard_inner_vy },
        { svx: -shard_outer_vx, svy: shard_outer_vy },
        { svx:  shard_outer_vx, svy: shard_outer_vy }
    ];

    for (var _i = 0; _i < array_length(_arcs); _i++) {
        var _a = _arcs[_i];
        instance_create_layer(x + sign(_a.svx) * 6, y - 6, layer, obj_ozzie_rock, {
            is_shard: true,
            vx:       _a.svx,
            vy:       _a.svy,
            grav:     shard_gravity,
            max_fall: 6.5,
            dmg:      shard_damage,
            life:     shard_max_life
        });
    }
};

shatter = function() {
    if (shattering) return;
    shattering    = true;
    shatter_timer = is_shard ? 8 : 12;
    vx            = 0;
    vy            = 0;
    if (is_struct(hitbox)) hitbox.active = false;

    if (!is_shard) {
        if (instance_exists(obj_game_controller)) {
            instance_find(obj_game_controller, 0).screen_shake(6, 2);
        }
        spawn_shards();
    }
};

on_hit_confirm = function(_self, _hurtbox) {
    if (instance_exists(_self)) {
        _self.shatter();
    }
};

var _hb = is_shard ? 10 : hitbox_size;
hitbox = global.combat.register_hitbox(
    new Hitbox(id, CombatTeam.ENEMY, 0, 0, _hb, _hb, dmg, 0, 0, true, on_hit_confirm)
);
