/// @description Carrega /datafiles/config/balanceamento_base.json com fallbacks seguros para protótipo.

function config_load(_filepath = "config/balanceamento_base.json") {
    var _raw = {};

    if (file_exists(_filepath)) {
        var _buf = buffer_load(_filepath);
        var _json_str = buffer_read(_buf, buffer_string);
        buffer_delete(_buf);

        try {
            _raw = json_parse(_json_str);
        } catch (_err) {
            show_debug_message("ERRO ao ler JSON de balanceamento: " + string(_err.message));
        }
    } else {
        show_debug_message("AVISO: Arquivo não encontrado em " + _filepath + ". Usando padrões.");
    }

    // Helper: substitui "TBD" ou undefined por um valor jogável de partida (480x270 @ 60fps)
    var _val = function(_struct, _key, _default) {
        if (!is_struct(_struct) || !struct_exists(_struct, _key)) return _default;
        var _v = _struct[$ _key];
        return (is_numeric(_v)) ? real(_v) : _default;
    };

    var _meta = _raw[$ "meta"];
    var _pm   = _raw[$ "player_movement"];
    var _pc   = _raw[$ "player_combat"];
    var _rv   = is_struct(_raw[$ "weapons_ranged"]) ? _raw.weapons_ranged[$ "revolver_base"] : undefined;

    global.cfg = {
        meta: {
            resolution_w: _val(_meta, "resolution_w", 480),
            resolution_h: _val(_meta, "resolution_h", 270),
            tile_size:    _val(_meta, "tile_size", 16),
            target_fps:   _val(_meta, "target_fps", 60)
        },
        player: {
            run_speed:            _val(_pm, "run_speed", 2.8),
            gravity:              _val(_pm, "gravity", 0.35),
            max_fall_speed:       _val(_pm, "max_fall_speed", 7.5),
            jump_force:           _val(_pm, "jump_force", -6.8),
            jump_cut_multiplier:  _val(_pm, "jump_cut_multiplier", 0.5),
            dash_speed:           _val(_pm, "dash_speed", 6.2),
            dash_duration_frames: _val(_pm, "dash_duration_frames", 14),
            dash_cooldown_frames: _val(_pm, "dash_cooldown_frames", 18),
            air_dash_max:         _val(_pm, "air_dash_max", 1),
            wall_slide_speed:     _val(_pm, "wall_slide_speed", 1.2),
            wall_jump_hspeed:     _val(_pm, "wall_jump_hspeed", 3.0),
            wall_jump_lock_frames: _val(_pm, "wall_jump_lock_frames", 8),
            coyote_time_frames:   _val(_pm, "coyote_time_frames", 6),
            input_buffer_frames:  _val(_pm, "input_buffer_frames", 6)
        },
        player_combat: {
            max_hp:               _val(_pc, "max_hp", 100),
            hurt_stun_frames:     _val(_pc, "hurt_stun_frames", 18),
            invuln_frames:        _val(_pc, "invuln_frames", 60),
            hurt_kb_x:            _val(_pc, "hurt_kb_x", 2.4),
            hurt_kb_y:            _val(_pc, "hurt_kb_y", -3.2),
            death_restart_frames: _val(_pc, "death_restart_frames", 65)
        },
        revolver: {
            damage:                 _val(_rv, "damage", 10),
            ammo_capacity:          _val(_rv, "ammo_capacity", 6),
            fire_rate_frames:       _val(_rv, "fire_rate_frames", 8),
            reload_cooldown_frames: _val(_rv, "reload_cooldown_frames", 45)
        }
    };

    return global.cfg;
};
