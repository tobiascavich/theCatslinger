/// @description Carrega /datafiles/config/balanceamento_base.json e /datafiles/config/armas.json
/// com fallbacks seguros para protótipo.

function config_load(_base_path = "config/balanceamento_base.json", _weapons_path = "config/armas.json") {
    var _read_json = function(_path) {
        if (!file_exists(_path)) {
            show_debug_message("AVISO: Arquivo não encontrado em " + _path + ". Usando padrões.");
            return {};
        }
        var _buf      = buffer_load(_path);
        var _json_str = buffer_read(_buf, buffer_string);
        buffer_delete(_buf);
        try {
            var _parsed = json_parse(_json_str);
            return is_struct(_parsed) ? _parsed : {};
        } catch (_err) {
            show_debug_message("ERRO ao ler JSON (" + _path + "): " + string(_err.message));
            return {};
        }
    };

    var _val = function(_struct, _key, _default) {
        if (!is_struct(_struct) || !struct_exists(_struct, _key)) return _default;
        var _v = _struct[$ _key];
        return is_numeric(_v) ? real(_v) : _default;
    };

    var _str = function(_struct, _key, _default) {
        if (!is_struct(_struct) || !struct_exists(_struct, _key)) return _default;
        var _v = _struct[$ _key];
        return is_string(_v) ? _v : _default;
    };

    var _bool = function(_struct, _key, _default) {
        if (!is_struct(_struct) || !struct_exists(_struct, _key)) return _default;
        var _v = _struct[$ _key];
        return is_bool(_v) ? _v : (is_numeric(_v) ? (_v != 0) : _default);
    };

    var _rgb = function(_struct, _key, _default_arr) {
        if (!is_struct(_struct) || !struct_exists(_struct, _key)) return _default_arr;
        var _a = _struct[$ _key];
        if (is_array(_a) && array_length(_a) >= 3) {
            return [real(_a[0]), real(_a[1]), real(_a[2])];
        }
        return _default_arr;
    };

    var _raw     = _read_json(_base_path);
    var _wpn_raw = _read_json(_weapons_path);

    var _meta = _raw[$ "meta"];
    var _pm   = _raw[$ "player_movement"];
    var _pc   = _raw[$ "player_combat"];
    var _dq   = _raw[$ "duel_qte"];

    // --- Armas Ranged (carregamento dinâmico a partir de config/armas.json) --
    var _ranged_src = is_struct(_wpn_raw[$ "ranged"]) ? _wpn_raw.ranged : {};
    var _ranged_map = {};
    var _r_names    = struct_get_names(_ranged_src);
    var _r_count    = array_length(_r_names);

    for (var _i = 0; _i < _r_count; _i++) {
        var _id = _r_names[_i];
        var _d  = _ranged_src[$ _id];
        if (!is_struct(_d)) continue;
        _ranged_map[$ _id] = {
            label:                  _str(_d,  "label",                  string_upper(_id)),
            unlocked_by_default:    _bool(_d, "unlocked_by_default",    false),
            damage_type:            _str(_d,  "damage_type",            "physical"),
            damage:                 _val(_d,  "damage",                 10),
            ammo_capacity:          _val(_d,  "ammo_capacity",          6),
            fire_rate_frames:       _val(_d,  "fire_rate_frames",       8),
            reload_cooldown_frames: _val(_d,  "reload_cooldown_frames", 45),
            bullet_speed:           _val(_d,  "bullet_speed",           8.5),
            bullet_life_frames:     _val(_d,  "bullet_life_frames",     45),
            pellets:                _val(_d,  "pellets",                1),
            spread_deg:             _val(_d,  "spread_deg",             0),
            hud_color:              _rgb(_d,  "hud_color",              [255, 208, 64]),
            bullet_tint:            _rgb(_d,  "bullet_tint",            [255, 255, 255])
        };
    }

    // Fallback mínimo caso armas.json não contenha o revólver inicial
    if (!struct_exists(_ranged_map, "revolver_base")) {
        _ranged_map[$ "revolver_base"] = {
            label: "REVOLVER", unlocked_by_default: true, damage_type: "physical",
            damage: 10, ammo_capacity: 6, fire_rate_frames: 8, reload_cooldown_frames: 45,
            bullet_speed: 8.5, bullet_life_frames: 45, pellets: 1, spread_deg: 0,
            hud_color: [255, 208, 64], bullet_tint: [255, 255, 255]
        };
    }

    // --- Armas Melee (carregamento dinâmico a partir de config/armas.json) ---
    var _melee_src = is_struct(_wpn_raw[$ "melee"]) ? _wpn_raw.melee : {};
    var _melee_map = {};
    var _m_names   = struct_get_names(_melee_src);
    var _m_count   = array_length(_m_names);

    for (var _j = 0; _j < _m_count; _j++) {
        var _mid = _m_names[_j];
        var _md  = _melee_src[$ _mid];
        if (!is_struct(_md)) continue;
        _melee_map[$ _mid] = {
            label:               _str(_md,  "label",               string_upper(_mid)),
            unlocked_by_default: _bool(_md, "unlocked_by_default", false),
            damage_type:         _str(_md,  "damage_type",         "slash"),
            damage:              _val(_md,  "damage",              25),
            startup_frames:      _val(_md,  "startup_frames",      4),
            active_frames:       _val(_md,  "active_frames",       6),
            recovery_frames:     _val(_md,  "recovery_frames",     8),
            cooldown_frames:     _val(_md,  "cooldown_frames",     10),
            hitbox_off_x:        _val(_md,  "hitbox_off_x",        18),
            hitbox_off_y:        _val(_md,  "hitbox_off_y",        -16),
            hitbox_w:            _val(_md,  "hitbox_w",            26),
            hitbox_h:            _val(_md,  "hitbox_h",            26)
        };
    }

    if (!struct_exists(_melee_map, "melee_prototype")) {
        _melee_map[$ "melee_prototype"] = {
            label: "BLADE", unlocked_by_default: true, damage_type: "slash",
            damage: 25, startup_frames: 4, active_frames: 6, recovery_frames: 8, cooldown_frames: 10,
            hitbox_off_x: 18, hitbox_off_y: -16, hitbox_w: 26, hitbox_h: 26
        };
    }

    global.cfg = {
        meta: {
            resolution_w: _val(_meta, "resolution_w", 480),
            resolution_h: _val(_meta, "resolution_h", 270),
            tile_size:    _val(_meta, "tile_size", 16),
            target_fps:   _val(_meta, "target_fps", 60)
        },
        player: {
            run_speed:             _val(_pm, "run_speed", 2.8),
            gravity:               _val(_pm, "gravity", 0.35),
            max_fall_speed:        _val(_pm, "max_fall_speed", 7.5),
            jump_force:            _val(_pm, "jump_force", -6.8),
            jump_cut_multiplier:   _val(_pm, "jump_cut_multiplier", 0.5),
            dash_speed:            _val(_pm, "dash_speed", 6.2),
            dash_duration_frames:  _val(_pm, "dash_duration_frames", 14),
            dash_cooldown_frames:  _val(_pm, "dash_cooldown_frames", 18),
            air_dash_max:          _val(_pm, "air_dash_max", 1),
            wall_slide_speed:      _val(_pm, "wall_slide_speed", 1.2),
            wall_jump_hspeed:      _val(_pm, "wall_jump_hspeed", 3.0),
            wall_jump_lock_frames: _val(_pm, "wall_jump_lock_frames", 8),
            coyote_time_frames:    _val(_pm, "coyote_time_frames", 6),
            input_buffer_frames:   _val(_pm, "input_buffer_frames", 6)
        },
        player_combat: {
            max_hp:               _val(_pc, "max_hp", 100),
            hurt_stun_frames:     _val(_pc, "hurt_stun_frames", 18),
            invuln_frames:        _val(_pc, "invuln_frames", 60),
            hurt_kb_x:            _val(_pc, "hurt_kb_x", 2.4),
            hurt_kb_y:            _val(_pc, "hurt_kb_y", -3.2),
            death_restart_frames: _val(_pc, "death_restart_frames", 65)
        },
        weapons_ranged: _ranged_map,
        weapons_melee:  _melee_map,
        revolver:       _ranged_map[$ "revolver_base"], // Alias de conveniência para fallbacks
        duel_qte: {
            countdown_min_frames:        _val(_dq, "countdown_min_frames", 90),
            countdown_max_frames:        _val(_dq, "countdown_max_frames", 195),
            cpu_reaction_frames_default: _val(_dq, "cpu_reaction_frames_default", 45),
            boss_heal_pct_on_fail:       _val(_dq, "boss_heal_pct_on_fail", 0.35)
        }
    };

    return global.cfg;
}
