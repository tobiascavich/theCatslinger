/// @description Carrega /datafiles/config/balanceamento_base.json, armas.json e bosses.json
/// com fallbacks seguros para protótipo.

function config_load(
    _base_path    = "config/balanceamento_base.json",
    _weapons_path = "config/armas.json",
    _bosses_path  = "config/bosses.json"
) {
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

    var _num_arr = function(_struct, _key, _default_arr) {
        if (!is_struct(_struct) || !struct_exists(_struct, _key)) return _default_arr;
        var _a = _struct[$ _key];
        if (!is_array(_a) || array_length(_a) == 0) return _default_arr;
        var _out = [];
        for (var _k = 0; _k < array_length(_a); _k++) {
            array_push(_out, is_numeric(_a[_k]) ? real(_a[_k]) : 0);
        }
        return _out;
    };

    var _raw      = _read_json(_base_path);
    var _wpn_raw  = _read_json(_weapons_path);
    var _boss_raw = _read_json(_bosses_path);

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
            projectile_type:        _str(_d,  "projectile_type",        "linear"),
            damage:                 _val(_d,  "damage",                 10),
            ammo_capacity:          _val(_d,  "ammo_capacity",          6),
            fire_rate_frames:       _val(_d,  "fire_rate_frames",       8),
            reload_cooldown_frames: _val(_d,  "reload_cooldown_frames", 45),
            bullet_speed:           _val(_d,  "bullet_speed",           8.5),
            arc_vy:                 _val(_d,  "arc_vy",                 -4.6),
            arc_gravity:            _val(_d,  "arc_gravity",            0.24),
            explosion_radius:       _val(_d,  "explosion_radius",       32),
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
            label: "REVOLVER", unlocked_by_default: true, damage_type: "physical", projectile_type: "linear",
            damage: 10, ammo_capacity: 6, fire_rate_frames: 8, reload_cooldown_frames: 45,
            bullet_speed: 8.5, arc_vy: -4.6, arc_gravity: 0.24, explosion_radius: 32,
            bullet_life_frames: 45, pellets: 1, spread_deg: 0,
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

    // --- Chefões (carregamento data-driven a partir de config/bosses.json) ---
    var _oz    = is_struct(_boss_raw[$ "ozzie"]) ? _boss_raw.ozzie : {};
    var _oz_sf = is_struct(_oz[$ "short_fuse"])     ? _oz.short_fuse     : {};
    var _oz_jb = is_struct(_oz[$ "jump_bomb"])      ? _oz.jump_bomb      : {};
    var _oz_cs = is_struct(_oz[$ "ceiling_swing"])  ? _oz.ceiling_swing  : {};
    var _oz_cb = is_struct(_oz[$ "chain_blast"])    ? _oz.chain_blast    : {};
    var _oz_pp = is_struct(_oz[$ "playing_possum"]) ? _oz.playing_possum : {};

    var _bosses_map = {
        ozzie: {
            name:                   _str(_oz, "name",                   "OZZIE \"STINKY\" O'POSSUM"),
            max_hp:                 _val(_oz, "max_hp",                 480),
            phase2_hp_pct:          _val(_oz, "phase2_hp_pct",          0.5),
            phase1_fail_heal_pct:   _val(_oz, "phase1_fail_heal_pct",   0.25),
            duel_phase1_cpu_frames: _val(_oz, "duel_phase1_cpu_frames", 48),
            duel_final_cpu_frames:  _val(_oz, "duel_final_cpu_frames",  42),
            move_speed:             _val(_oz, "move_speed",             2.4),
            gravity:                _val(_oz, "gravity",                0.35),
            max_fall_speed:         _val(_oz, "max_fall_speed",         7.5),
            contact_damage:         _val(_oz, "contact_damage",         12),
            hurt_invuln_frames:     _val(_oz, "hurt_invuln_frames",     4),
            intro_frames:           _val(_oz, "intro_frames",           45),
            idle_min_frames:        _val(_oz, "idle_min_frames",        36),
            idle_max_frames:        _val(_oz, "idle_max_frames",        56),
            idle_phase2_min_frames: _val(_oz, "idle_phase2_min_frames", 26),
            idle_phase2_max_frames: _val(_oz, "idle_phase2_max_frames", 42),
            corner_margin_px:       _val(_oz, "corner_margin_px",       96),
            turn_telegraph_frames:  _val(_oz, "turn_telegraph_frames",  14),
            reward_weapon_id:       _str(_oz, "reward_weapon_id",       "boss_dynamite"),
            short_fuse: {
                startup_frames:        _val(_oz_sf,     "startup_frames",        16),
                throw_interval_frames: _val(_oz_sf,     "throw_interval_frames", 12),
                recovery_frames:       _val(_oz_sf,     "recovery_frames",       28),
                count_phase1:          _val(_oz_sf,     "count_phase1",          2),
                count_phase2:          _val(_oz_sf,     "count_phase2",          3),
                vx_tiers:              _num_arr(_oz_sf, "vx_tiers",              [2.2, 3.6, 5.0]),
                vy_launch:             _val(_oz_sf,     "vy_launch",             -5.6),
                gravity:               _val(_oz_sf,     "gravity",               0.24),
                bounce_damp:           _val(_oz_sf,     "bounce_damp",           0.45),
                roll_speed:            _val(_oz_sf,     "roll_speed",            2.4),
                max_life_frames:       _val(_oz_sf,     "max_life_frames",       180),
                damage:                _val(_oz_sf,     "damage",                15),
                explosion_radius:      _val(_oz_sf,     "explosion_radius",      24),
                explosion_frames:      _val(_oz_sf,     "explosion_frames",      10)
            },
            jump_bomb: {
                windup_frames:       _val(_oz_jb, "windup_frames",       14),
                jump_vy:             _val(_oz_jb, "jump_vy",             -8.6),
                apex_hang_frames:    _val(_oz_jb, "apex_hang_frames",    20),
                throw_at_hang_frame: _val(_oz_jb, "throw_at_hang_frame", 9),
                projectile_speed:    _val(_oz_jb, "projectile_speed",    5.4),
                damage:              _val(_oz_jb, "damage",              16),
                explosion_radius:    _val(_oz_jb, "explosion_radius",    56),
                explosion_frames:    _val(_oz_jb, "explosion_frames",    14),
                recovery_frames:     _val(_oz_jb, "recovery_frames",     24)
            },
            ceiling_swing: {
                jump_frames:           _val(_oz_cs, "jump_frames",           20),
                swing_rope_len:        _val(_oz_cs, "swing_rope_len",        32),
                swing_max_deg:         _val(_oz_cs, "swing_max_deg",         42),
                swing_speed:           _val(_oz_cs, "swing_speed",           0.11),
                throw_interval_frames: _val(_oz_cs, "throw_interval_frames", 22),
                bomb_flight_frames:    _val(_oz_cs, "bomb_flight_frames",    14),
                recovery_frames:       _val(_oz_cs, "recovery_frames",       28),
                count_phase1:          _val(_oz_cs, "count_phase1",          3),
                count_phase2:          _val(_oz_cs, "count_phase2",          4),
                fuse_base_frames:      _val(_oz_cs, "fuse_base_frames",      58),
                fuse_step_frames:      _val(_oz_cs, "fuse_step_frames",      24),
                rock_size:             _val(_oz_cs, "rock_size",             36),
                rock_hitbox_size:      _val(_oz_cs, "rock_hitbox_size",      32),
                rock_gravity:          _val(_oz_cs, "rock_gravity",          0.26),
                rock_max_fall:         _val(_oz_cs, "rock_max_fall",         6.4),
                rock_damage:           _val(_oz_cs, "rock_damage",           18),
                shard_damage:          _val(_oz_cs, "shard_damage",          10),
                shard_gravity:         _val(_oz_cs, "shard_gravity",         0.28),
                shard_inner_vx:        _val(_oz_cs, "shard_inner_vx",        1.15),
                shard_inner_vy:        _val(_oz_cs, "shard_inner_vy",        -4.2),
                shard_outer_vx:        _val(_oz_cs, "shard_outer_vx",        2.25),
                shard_outer_vy:        _val(_oz_cs, "shard_outer_vy",        -3.1),
                shard_max_life:        _val(_oz_cs, "shard_max_life",        55)
            },
            chain_blast: {
                reposition_speed:     _val(_oz_cb, "reposition_speed",     4.0),
                windup_frames:        _val(_oz_cb, "windup_frames",        22),
                leap_frames:          _val(_oz_cb, "leap_frames",          44),
                leap_arc_height:      _val(_oz_cb, "leap_arc_height",      118),
                bomb_count:           _val(_oz_cb, "bomb_count",           6),
                fuse_base_frames:     _val(_oz_cb, "fuse_base_frames",     36),
                fuse_step_frames:     _val(_oz_cb, "fuse_step_frames",     16),
                pillar_width:         _val(_oz_cb, "pillar_width",         34),
                pillar_hitbox_width:  _val(_oz_cb, "pillar_hitbox_width",  28),
                pillar_height:        _val(_oz_cb, "pillar_height",        168),
                pillar_active_frames: _val(_oz_cb, "pillar_active_frames", 14),
                pillar_total_frames:  _val(_oz_cb, "pillar_total_frames",  24),
                damage:               _val(_oz_cb, "damage",               22),
                kb_x:                 _val(_oz_cb, "kb_x",                 2.8),
                kb_y:                 _val(_oz_cb, "kb_y",                 -3.6),
                recovery_frames:      _val(_oz_cb, "recovery_frames",      22)
            },
            playing_possum: {
                trigger_slowmo_frames:    _val(_oz_pp, "trigger_slowmo_frames",    18),
                trigger_slowmo_fps:       _val(_oz_pp, "trigger_slowmo_fps",       20),
                stagger_frames:           _val(_oz_pp, "stagger_frames",           20),
                retreat_speed:            _val(_oz_pp, "retreat_speed",            3.2),
                pre_duel_pause_frames:    _val(_oz_pp, "pre_duel_pause_frames",    28),
                fake_fall_slowmo_frames:  _val(_oz_pp, "fake_fall_slowmo_frames",  18),
                fake_fall_slowmo_fps:     _val(_oz_pp, "fake_fall_slowmo_fps",     22),
                fake_fall_min_frames:     _val(_oz_pp, "fake_fall_min_frames",     22),
                fake_victory_frames:      _val(_oz_pp, "fake_victory_frames",      100),
                eye_glint_frames:         _val(_oz_pp, "eye_glint_frames",         32),
                laugh_jump_frames:        _val(_oz_pp, "laugh_jump_frames",        28),
                floor_break_delay_frames: _val(_oz_pp, "floor_break_delay_frames", 18),
                fall_settle_frames:       _val(_oz_pp, "fall_settle_frames",       36)
            }
        }
    };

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
        bosses:         _bosses_map,
        duel_qte: {
            countdown_min_frames:        _val(_dq, "countdown_min_frames", 90),
            countdown_max_frames:        _val(_dq, "countdown_max_frames", 195),
            cpu_reaction_frames_default: _val(_dq, "cpu_reaction_frames_default", 45),
            boss_heal_pct_on_fail:       _val(_dq, "boss_heal_pct_on_fail", 0.35)
        }
    };

    return global.cfg;
}
