/// @description Sistema de Armas e Rotação de Slots (100% Data-Driven via config/armas.json).
///
/// Regras do GDD (docs/02_mecanicas_e_sistemas.md):
///   - Slot Ranged (arma de fogo): carrega dinamicamente todas as entradas de armas.json["ranged"].
///     Novas armas de chefes podem ser cadastradas apenas no JSON e desbloqueadas via unlock_ranged(id).
///   - Slot Melee (corpo-a-corpo): carrega dinamicamente todas as entradas de armas.json["melee"],
///     gerenciado independentemente do slot Ranged.
///
/// Uso:
///   weapons_init();                 // Garante global.weapons (persistente entre rooms)
///   global.weapons.update();        // Cooldowns + toast no Step do obj_game_controller
///   global.weapons.get_ranged();    // Retorna a RangedWeaponDef equipada
///   global.weapons.next_ranged();   // Rotaciona para a próxima arma desbloqueada
///   global.weapons.unlock_ranged("boss_shotgun"); // Desbloqueia arma de chefe

function weapons_init() {
    if (!variable_global_exists("weapons") || !is_struct(global.weapons)) {
        global.weapons = new WeaponManager();
    }
    return global.weapons;
}

// =============================================================================
// DEFINIÇÃO DE ARMA DE FOGO (Ranged)
// =============================================================================
function RangedWeaponDef(_id, _cfg) constructor {
    weapon_id   = _id;
    label       = _cfg.label;
    damage_type = _cfg.damage_type;
    cfg         = _cfg;
    hud_color   = make_color_rgb(_cfg.hud_color[0], _cfg.hud_color[1], _cfg.hud_color[2]);
    bullet_tint = make_color_rgb(_cfg.bullet_tint[0], _cfg.bullet_tint[1], _cfg.bullet_tint[2]);

    ammo_max     = max(1, _cfg.ammo_capacity);
    ammo         = ammo_max;
    fire_cd      = 0;
    reload_timer = 0;

    static can_fire = function() {
        return (fire_cd <= 0 && reload_timer <= 0 && ammo > 0);
    };

    static refill = function() {
        ammo         = ammo_max;
        fire_cd      = 0;
        reload_timer = 0;
    };

    static tick = function() {
        if (fire_cd > 0) fire_cd--;
        if (reload_timer > 0) {
            reload_timer--;
            if (reload_timer <= 0) ammo = ammo_max;
        }
    };

    /// Dispara 1 ou N projéteis em leque simétrico ou arco explosivo (Dinamite).
    static fire = function(_owner) {
        var _pellets  = max(1, cfg.pellets);
        var _spread   = cfg.spread_deg;
        var _base_ang = (_owner.facing >= 0) ? 0 : 180;
        var _sx       = _owner.x + _owner.facing * 12;
        var _sy       = _owner.y - 16;
        var _is_arc   = (cfg.projectile_type == "arc_explosive");
        var _arc_vy   = cfg.arc_vy;
        // Segurar CIMA ao jogar Dinamite faz arremesso alto (alcança plataformas/chefes no teto)
        if (_is_arc && variable_instance_exists(_owner, "input_y") && _owner.input_y < 0) {
            _arc_vy = cfg.arc_vy * 1.65;
        }

        for (var _i = 0; _i < _pellets; _i++) {
            var _offset = 0;
            if (_pellets > 1) {
                var _t = (_i / (_pellets - 1)) * 2 - 1; // -1 .. +1
                _offset = _t * _spread;
            }
            instance_create_layer(_sx, _sy, _owner.layer, obj_bullet_revolver, {
                dir:              _owner.facing,
                angle:            _base_ang + _offset,
                spd:              cfg.bullet_speed,
                dmg:              cfg.damage,
                life:             cfg.bullet_life_frames,
                tint:             bullet_tint,
                is_explosive:     _is_arc,
                arc_vy:           _arc_vy,
                arc_gravity:      cfg.arc_gravity,
                explosion_radius: cfg.explosion_radius
            });
        }

        ammo--;
        if (ammo <= 0) {
            reload_timer = cfg.reload_cooldown_frames;
        } else {
            fire_cd = cfg.fire_rate_frames;
        }
    };
}

// =============================================================================
// DEFINIÇÃO DE ARMA CORPO-A-CORPO (Melee)
// =============================================================================
function MeleeWeaponDef(_id, _cfg) constructor {
    weapon_id   = _id;
    label       = _cfg.label;
    damage_type = _cfg.damage_type;
    cfg         = _cfg;
}

// =============================================================================
// WEAPON MANAGER — inventário persistente dinâmico carregado de armas.json
// =============================================================================
function WeaponManager() constructor {
    if (!variable_global_exists("cfg")) config_load();

    // --- Carregamento dinâmico de armas Ranged -------------------------------
    ranged_catalog = {};
    ranged_slots   = [];
    ranged_index   = 0;

    var _r_src   = global.cfg.weapons_ranged;
    var _r_names = struct_get_names(_r_src);
    var _r_count = array_length(_r_names);

    for (var _i = 0; _i < _r_count; _i++) {
        var _id  = _r_names[_i];
        var _cfg = _r_src[$ _id];
        ranged_catalog[$ _id] = new RangedWeaponDef(_id, _cfg);
        if (_cfg.unlocked_by_default) {
            array_push(ranged_slots, _id);
        }
    }

    // Garante revólver base sempre desbloqueado e como arma inicial se presente
    if (array_length(ranged_slots) == 0 && struct_exists(ranged_catalog, "revolver_base")) {
        array_push(ranged_slots, "revolver_base");
    }
    for (var _k = 0; _k < array_length(ranged_slots); _k++) {
        if (ranged_slots[_k] == "revolver_base") {
            ranged_index = _k;
            break;
        }
    }

    // --- Carregamento dinâmico de armas Melee --------------------------------
    melee_catalog = {};
    melee_slots   = [];
    melee_index   = 0;

    var _m_src   = global.cfg.weapons_melee;
    var _m_names = struct_get_names(_m_src);
    var _m_count = array_length(_m_names);

    for (var _j = 0; _j < _m_count; _j++) {
        var _mid  = _m_names[_j];
        var _mcfg = _m_src[$ _mid];
        melee_catalog[$ _mid] = new MeleeWeaponDef(_mid, _mcfg);
        if (_mcfg.unlocked_by_default) {
            array_push(melee_slots, _mid);
        }
    }

    melee_enabled = (array_length(melee_slots) > 0);

    // Banner toast de aquisição/troca no HUD
    toast_text  = "";
    toast_timer = 0;

    static get_ranged = function() {
        return ranged_catalog[$ ranged_slots[ranged_index]];
    };

    static get_melee = function() {
        if (array_length(melee_slots) == 0) return undefined;
        return melee_catalog[$ melee_slots[melee_index]];
    };

    static ranged_count = function() {
        return array_length(ranged_slots);
    };

    static has_ranged = function(_id) {
        var _n = array_length(ranged_slots);
        for (var _i = 0; _i < _n; _i++) {
            if (ranged_slots[_i] == _id) return true;
        }
        return false;
    };

    static has_melee = function(_id) {
        var _n = array_length(melee_slots);
        for (var _i = 0; _i < _n; _i++) {
            if (melee_slots[_i] == _id) return true;
        }
        return false;
    };

    /// Rotaciona para a próxima arma de fogo desbloqueada.
    static next_ranged = function() {
        var _n = array_length(ranged_slots);
        if (_n <= 1) return false;
        ranged_index = (ranged_index + 1) mod _n;
        return true;
    };

    /// Rotaciona para a próxima arma corpo-a-corpo desbloqueada.
    static next_melee = function() {
        var _n = array_length(melee_slots);
        if (_n <= 1) return false;
        melee_index = (melee_index + 1) mod _n;
        return true;
    };

    /// Desbloqueia uma nova arma de chefe no slot Ranged (definida em armas.json).
    static unlock_ranged = function(_id, _auto_equip = true) {
        if (!struct_exists(ranged_catalog, _id)) return false;

        var _newly_unlocked = !has_ranged(_id);
        if (_newly_unlocked) {
            array_push(ranged_slots, _id);
        }

        if (_auto_equip) {
            var _n = array_length(ranged_slots);
            for (var _i = 0; _i < _n; _i++) {
                if (ranged_slots[_i] == _id) {
                    ranged_index = _i;
                    break;
                }
            }
        }

        var _w = ranged_catalog[$ _id];
        _w.refill();
        if (_newly_unlocked) {
            show_toast("WEAPON ACQUIRED: " + _w.label + "!  [B/S] TO SWITCH", 160);
        }
        return _newly_unlocked;
    };

    /// Desbloqueia uma nova arma corpo-a-corpo no slot Melee (definida em armas.json).
    static unlock_melee = function(_id, _auto_equip = true) {
        if (!struct_exists(melee_catalog, _id)) return false;

        var _newly_unlocked = !has_melee(_id);
        if (_newly_unlocked) {
            array_push(melee_slots, _id);
        }
        melee_enabled = true;

        if (_auto_equip) {
            var _n = array_length(melee_slots);
            for (var _i = 0; _i < _n; _i++) {
                if (melee_slots[_i] == _id) {
                    melee_index = _i;
                    break;
                }
            }
        }

        var _m = melee_catalog[$ _id];
        if (_newly_unlocked) {
            show_toast("MELEE ACQUIRED: " + _m.label + "!  [V] TO ATTACK", 160);
        }
        return _newly_unlocked;
    };

    static show_toast = function(_msg, _frames = 120) {
        toast_text  = _msg;
        toast_timer = _frames;
    };

    /// Recarrega todas as armas (ex.: entrada de Duelo QTE ou reset de room).
    static refill_all = function() {
        var _n = array_length(ranged_slots);
        for (var _i = 0; _i < _n; _i++) {
            ranged_catalog[$ ranged_slots[_i]].refill();
        }
    };

    /// Atualiza cooldown/recarga da arma equipada e timer do toast.
    static update = function() {
        get_ranged().tick();
        if (toast_timer > 0) toast_timer--;
    };
}
