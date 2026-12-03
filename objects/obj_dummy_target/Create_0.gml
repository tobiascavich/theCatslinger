// --- Alvo de teste de combate (03_Enemies/Dummy_Target) ----------------------
if (!variable_global_exists("cfg")) config_load();
combat_init();

// Colisão de terreno (apenas para assentar no chão)
var _layer = layer_get_id("Tiles_Solid");
var _tm    = (_layer != -1) ? layer_tilemap_get_id(_layer) : -1;
solids     = (_tm != -1) ? [_tm] : [];

vsp    = 0;
y_rem  = 0;
facing = -1;
x      = round(x);
y      = round(y);

// --- Combate -----------------------------------------------------------------
max_hp         = 60;
hp             = max_hp;
hit_flash      = 0;
respawn_timer  = 0;
contact_damage = 15;

on_hurt = function(_self, _hitbox) {
    _self.hp        = max(0, _self.hp - _hitbox.damage);
    _self.hit_flash = 8;

    if (_self.hp <= 0) {
        _self.hurtbox.active        = false;
        _self.contact_hitbox.active = false;
        _self.respawn_timer         = 60; // Restaura após 1s no greybox de treino
    }
};

// Hurtbox (recebe tiros/melee do player) e Hitbox de contato (aplica dano ao player)
hurtbox = global.combat.register_hurtbox(
    new Hurtbox(id, CombatTeam.ENEMY, 0, -12, 14, 24, on_hurt)
);
contact_hitbox = global.combat.register_hitbox(
    new Hitbox(id, CombatTeam.ENEMY, 0, -12, 12, 20, contact_damage, 0, 0, false)
);
