// --- Alvo de teste de combate (03_Enemies/Dummy_Target) ----------------------
// Em rm_test_greybox: alvo de treino (respawn após 1s, sem Duelo QTE).
// Em rm_test_boss:    Boss Dummy maior (100 HP, dispara Duelo QTE ao zerar HP).
if (!variable_global_exists("cfg")) config_load();
combat_init();
duel_init();

var _layer = layer_get_id("Tiles_Solid");
var _tm    = (_layer != -1) ? layer_tilemap_get_id(_layer) : -1;
solids     = (_tm != -1) ? [_tm] : [];

vsp    = 0;
y_rem  = 0;
facing = -1;
x      = round(x);
y      = round(y);

// --- Modo Treino vs Modo Boss ------------------------------------------------
is_boss_dummy = (room == rm_test_boss);
triggers_duel = is_boss_dummy;

var _scale   = is_boss_dummy ? 1.5 : 1.0;
image_xscale = _scale;
image_yscale = _scale;

max_hp         = is_boss_dummy ? 100 : 60;
hp             = max_hp;
hit_flash      = 0;
heal_flash     = 0;
respawn_timer  = 0;
contact_damage = 15;

on_duel_win = function(_self) {
    // Vitória no Duelo QTE: boss derrotado definitivamente e desbloqueia a 1ª Arma de Chefe!
    if (variable_global_exists("weapons") && is_struct(global.weapons)) {
        global.weapons.unlock_ranged("boss_shotgun", true);
    }
    if (instance_exists(_self)) {
        instance_destroy(_self);
    }
};

on_duel_lose = function(_self, _heal_amount) {
    // Derrota no Duelo QTE: boss recupera % do HP e retoma o combate!
    if (!instance_exists(_self)) return;
    _self.hp                    = min(_self.max_hp, _heal_amount);
    _self.heal_flash            = 18;
    _self.hurtbox.active        = true;
    _self.contact_hitbox.active = true;
};

on_hurt = function(_self, _hitbox) {
    _self.hp        = max(0, _self.hp - _hitbox.damage);
    _self.hit_flash = 8;

    if (_self.hp <= 0) {
        _self.hurtbox.active        = false;
        _self.contact_hitbox.active = false;

        if (_self.triggers_duel) {
            global.duel.start(_self, _self.max_hp, _self.on_duel_win, _self.on_duel_lose);
        } else {
            _self.respawn_timer = 60; // Alvo de treino restaura após 1s
        }
    }
};

// Hurtbox e Hitbox de contato proporcionais à escala (treino 1x | boss 1.5x)
hurtbox = global.combat.register_hurtbox(
    new Hurtbox(id, CombatTeam.ENEMY, 0, -12 * _scale, 14 * _scale, 24 * _scale, on_hurt)
);
contact_hitbox = global.combat.register_hitbox(
    new Hitbox(id, CombatTeam.ENEMY, 0, -12 * _scale, 12 * _scale, 20 * _scale, contact_damage, 0, 0, false)
);
