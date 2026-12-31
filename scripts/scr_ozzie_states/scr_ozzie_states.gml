/// @description Estados da FSM do Boss 01 — Ozzie "Stinky" O'Possum.
///
/// Base autocontida (OzzieState) — zero herança entre scripts (evita GM1054).
/// Todos os tempos, velocidades, danos e regras vêm de global.cfg.bosses.ozzie.

function OzzieState() constructor {
    uses_gravity = true;
    static enter = function(_b) {};
    static step  = function(_b) {};
    static leave = function(_b) {};
}

// =============================================================================
// WAIT ENTRANCE — Antessala clássica estilo Mega Man X + transição de porta
//   0 = Aguardando Catslinger encostar na porta do chefão (x >= 460)
//   1 = Porta metálica abrindo para cima (18f)
//   2 = Câmera desliza 0->480 enquanto Catslinger atravessa a porta (40f)
//   3 = Porta bate fechada selando a arena (16f) -> inicia Intro do Ozzie
// =============================================================================
function OzzieStateWaitEntrance() : OzzieState() constructor {
    static enter = function(_b) {
        _b.hsp                   = 0;
        _b.vsp                   = 0;
        _b.visual_pose           = "idle";
        _b.facing                = -1;
        _b.hurtbox.active        = false;
        _b.contact_hitbox.active = false;
        _b.fight_started         = false;
        _b.door_phase            = 0;
        _b.door_timer            = 0;
        _b.door_open_t           = 0;
        _b.door_walk_start_x     = 460;
        _b.cam_lock_min_x        = 0;
        _b.cam_lock_max_x        = 0;
        _b.cam_lock_min_y        = 0;
        _b.cam_lock_max_y        = 0;
        _b.set_boss_door_solid(true);
    };

    static step = function(_b) {
        if (!instance_exists(obj_player)) return;
        var _p = instance_find(obj_player, 0);

        if (_b.door_phase == 0) {
            // Aguarda jogador encostar na porta do chefão (x = 464)
            if (_p.x >= _b.door_x - 16 && _p.y <= 242) {
                _b.door_phase        = 1;
                _b.door_timer        = 0;
                _b.door_walk_start_x = min(_p.x, _b.door_x - 14);
                _b.set_boss_door_solid(false);

                with (obj_bullet_revolver) instance_destroy();
                _p.facing = 1;
                _p.fsm.change("DuelQTE", true);

                if (instance_exists(obj_game_controller)) {
                    instance_find(obj_game_controller, 0).screen_shake(5, 1);
                }
            }
        } else if (_b.door_phase == 1) {
            // 1. Porta desliza para cima abrindo passagem
            _b.door_timer++;
            _b.door_open_t = clamp(_b.door_timer / 18, 0, 1);
            if (_b.door_timer >= 18) {
                _b.door_phase = 2;
                _b.door_timer = 0;
                _p.anim_play(spr_player_run, true);
            }
        } else if (_b.door_phase == 2) {
            // 2. Câmera desliza para a arena enquanto Catslinger entra caminhando
            _b.door_timer++;
            var _t    = clamp(_b.door_timer / 40, 0, 1);
            var _ease = _t * _t * (3 - 2 * _t);
            var _cx   = round(lerp(0, _b.arena_x0, _ease));

            _b.cam_lock_min_x = _cx;
            _b.cam_lock_max_x = _cx;
            _p.facing         = 1;
            _p.x              = round(lerp(_b.door_walk_start_x, _b.arena_left + 52, _t));

            if (_t >= 1) {
                _b.door_phase = 3;
                _b.door_timer = 0;
                _p.anim_play(spr_player_idle, true);
            }
        } else {
            // 3. Porta bate fechada selando a arena e dispara a luta
            _b.door_timer++;
            _b.door_open_t = clamp(1 - (_b.door_timer / 16), 0, 1);

            if (_b.door_timer >= 16) {
                _b.door_open_t    = 0;
                _b.cam_lock_min_x = _b.arena_x0;
                _b.cam_lock_max_x = _b.arena_x0;
                _b.set_boss_door_solid(true);
                _b.fight_started  = true;

                if (instance_exists(obj_game_controller)) {
                    instance_find(obj_game_controller, 0).screen_shake(7, 2);
                }

                if (_p.fsm.is_in("DuelQTE")) {
                    _p.fsm.change("Idle", true);
                }
                _b.fsm.change("Intro");
            }
        }
    };
}

// =============================================================================
// INTRO — apresentação breve antes do combate começar
// =============================================================================
function OzzieStateIntro() : OzzieState() constructor {
    static enter = function(_b) {
        _b.hsp                   = 0;
        _b.visual_pose           = "taunt";
        _b.hurtbox.active        = false;
        _b.contact_hitbox.active = false;
        _b.face_player();
    };

    static step = function(_b) {
        _b.face_player();
        if (_b.fsm.time_in_state >= _b.cfg.intro_frames) {
            _b.hurtbox.active        = true;
            _b.contact_hitbox.active = true;
            _b.fsm.change("Idle");
        }
    };
}

// =============================================================================
// IDLE — espaçamento breve e seletor de ataque ponderado com anti-repetição
// =============================================================================
function OzzieStateIdle() : OzzieState() constructor {
    static enter = function(_b) {
        _b.hsp         = 0;
        _b.hanging     = false;
        _b.visual_pose = "idle";
        _b.face_player();

        var _min = (_b.phase == 2) ? _b.cfg.idle_phase2_min_frames : _b.cfg.idle_min_frames;
        var _max = (_b.phase == 2) ? _b.cfg.idle_phase2_max_frames : _b.cfg.idle_max_frames;
        _b.state_duration = irandom_range(_min, max(_min, _max));
    };

    static step = function(_b) {
        _b.face_player();

        if (_b.fsm.time_in_state < _b.state_duration) return;

        // 1. Garantia da FSM na Fase 2: Chain Blast obrigatório logo na 1ª rotação
        if (_b.phase == 2 && !_b.chain_blast_used) {
            _b.chain_blast_used = true;
            _b.last_attack      = "ChainBlast";
            _b.fsm.change("ChainBlast");
            return;
        }

        // 2. Seletor ponderado com anti-repetição
        var _pool    = [];
        var _weights = [];

        if (_b.phase == 1) {
            // Fase 1: Pavio Curto (40), Pulo + 2 Dinamites Retas (25), Gancho no Teto (35)
            if (_b.last_attack != "ShortFuse")    { array_push(_pool, "ShortFuse");    array_push(_weights, 40); }
            if (_b.last_attack != "JumpBomb")     { array_push(_pool, "JumpBomb");     array_push(_weights, 25); }
            if (_b.last_attack != "CeilingSwing") { array_push(_pool, "CeilingSwing"); array_push(_weights, 35); }
        } else {
            // Fase 2 (teto já colapsado -> ChainBlast substitui CeilingSwing):
            // ShortFuse (35), JumpBomb (25), ChainBlast (40)
            if (_b.last_attack != "ShortFuse")  { array_push(_pool, "ShortFuse");  array_push(_weights, 35); }
            if (_b.last_attack != "JumpBomb")   { array_push(_pool, "JumpBomb");   array_push(_weights, 25); }
            if (_b.last_attack != "ChainBlast") { array_push(_pool, "ChainBlast"); array_push(_weights, 40); }
        }

        var _chosen = "ShortFuse";
        var _total  = 0;
        for (var _i = 0; _i < array_length(_weights); _i++) _total += _weights[_i];
        if (_total > 0) {
            var _roll = irandom(_total - 1);
            var _acc  = 0;
            for (var _j = 0; _j < array_length(_pool); _j++) {
                _acc += _weights[_j];
                if (_roll < _acc) {
                    _chosen = _pool[_j];
                    break;
                }
            }
        }

        _b.last_attack = _chosen;

        // 3. Regra Anti-Corner antes de Pavio Curto: se perto da parede virado para ela, gira com telegraph
        if (_chosen == "ShortFuse" && _b.is_cornered_facing_wall()) {
            _b.fsm.change("TurnTelegraph");
        } else {
            _b.fsm.change(_chosen);
        }
    };
}

// =============================================================================
// TURN TELEGRAPH — anti-corner (~12-15 frames antes de girar e arremessar)
// =============================================================================
function OzzieStateTurnTelegraph() : OzzieState() constructor {
    static enter = function(_b) {
        _b.hsp         = 0;
        _b.visual_pose = "turn_telegraph";
        var _mid = (_b.arena_left + _b.arena_right) * 0.5;
        _b.facing = (_b.x < _mid) ? 1 : -1;
    };

    static step = function(_b) {
        if (_b.fsm.time_in_state >= _b.cfg.turn_telegraph_frames) {
            _b.fsm.change("ShortFuse");
        }
    };
}

// =============================================================================
// ATAQUE 1A — PAVIO CURTO (Parábola horizontal de 2-3 dinamites com vx escalonado)
// =============================================================================
function OzzieStateShortFuse() : OzzieState() constructor {
    static enter = function(_b) {
        var _sf = _b.cfg.short_fuse;
        _b.hsp         = 0;
        _b.visual_pose = "windup";
        _b.sub_phase   = 0; // 0 = startup | 1 = arremessando | 2 = recovery
        _b.sub_timer   = 0;
        _b.shots_total = (_b.phase == 2) ? _sf.count_phase2 : _sf.count_phase1;
        _b.shots_fired = 0;

        if (_b.is_cornered_facing_wall()) {
            var _mid = (_b.arena_left + _b.arena_right) * 0.5;
            _b.facing = (_b.x < _mid) ? 1 : -1;
        }
    };

    static step = function(_b) {
        var _sf = _b.cfg.short_fuse;
        _b.sub_timer++;

        if (_b.sub_phase == 0) {
            if (_b.sub_timer >= _sf.startup_frames) {
                _b.sub_phase   = 1;
                _b.sub_timer   = _sf.throw_interval_frames;
                _b.visual_pose = "throw";
            }
        } else if (_b.sub_phase == 1) {
            if (_b.sub_timer >= _sf.throw_interval_frames) {
                _b.sub_timer = 0;

                var _tiers = _sf.vx_tiers;
                var _t_len = array_length(_tiers);
                var _idx   = clamp(_b.shots_fired, 0, max(0, _t_len - 1));
                var _vx    = (_t_len > 0) ? _tiers[_idx] : 3.2;

                instance_create_layer(_b.x + _b.facing * 14, _b.y - 34, _b.layer, obj_ozzie_dynamite, {
                    mode:             "thrown",
                    dir:              _b.facing,
                    vx:               _b.facing * _vx,
                    vy:               _sf.vy_launch - (_b.shots_fired * 0.25),
                    grav:             _sf.gravity,
                    bounce_damp:      _sf.bounce_damp,
                    roll_speed:       _sf.roll_speed,
                    life:             _sf.max_life_frames,
                    dmg:              _sf.damage,
                    explosion_radius: _sf.explosion_radius,
                    explosion_frames: _sf.explosion_frames,
                    arena_left:       _b.arena_left,
                    arena_right:      _b.arena_right
                });

                _b.shots_fired++;
                if (_b.shots_fired >= _b.shots_total) {
                    _b.sub_phase   = 2;
                    _b.sub_timer   = 0;
                    _b.visual_pose = "idle";
                }
            }
        } else {
            if (_b.sub_timer >= _sf.recovery_frames) {
                _b.fsm.change("Idle");
            }
        }
    };
}

// =============================================================================
// ATAQUE 1B — SALTO DINAMITE (Pulo alto + 2 dinamites retas cobrindo 2/3 da sala)
// Deixa sempre 1/3 da arena seguro para o jogador se posicionar.
// =============================================================================
function OzzieStateJumpBomb() : OzzieState() constructor {
    uses_gravity = false; // Controla gravidade manualmente para pausa limpa no ápice

    static enter = function(_b) {
        _b.hsp              = 0;
        _b.vsp              = 0;
        _b.sub_phase        = 0; // 0 = agachamento | 1 = subindo | 2 = ápice + arremesso | 3 = queda | 4 = recovery
        _b.sub_timer        = 0;
        _b.visual_pose      = "jump_windup";
        _b.jump_bomb_thrown = false;
        _b.face_player();

        // Sorteia qual dos 3 terços será a zona segura (sem repetir a última)
        var _safe = irandom(2);
        if (_safe == _b.last_safe_third) {
            _safe = (_safe + 1 + irandom(1)) mod 3;
        }
        _b.last_safe_third = _safe;

        var _w       = _b.arena_right - _b.arena_left;
        var _centers = [
            round(_b.arena_left + _w * (1 / 6)),
            round(_b.arena_left + _w * (3 / 6)),
            round(_b.arena_left + _w * (5 / 6))
        ];

        _b.jump_bomb_targets = [];
        for (var _i = 0; _i < 3; _i++) {
            if (_i != _safe) {
                array_push(_b.jump_bomb_targets, _centers[_i]);
            }
        }

        // Leve deslocamento para o interior da arena se estiver muito colado na parede
        if (_b.x < _b.arena_left + 72) {
            _b.jump_drift_hsp = 1.4;
        } else if (_b.x > _b.arena_right - 72) {
            _b.jump_drift_hsp = -1.4;
        } else {
            _b.jump_drift_hsp = 0;
        }
    };

    static step = function(_b) {
        var _jb = _b.cfg.jump_bomb;

        if (_b.sub_phase == 0) {
            // 0. Agachamento curto de telegraph no chão
            _b.hsp = 0;
            _b.sub_timer++;
            if (_b.sub_timer >= _jb.windup_frames) {
                _b.vsp         = _jb.jump_vy;
                _b.hsp         = _b.jump_drift_hsp;
                _b.visual_pose = "jump";
                _b.sub_phase   = 1;
                _b.sub_timer   = 0;
            }
        } else if (_b.sub_phase == 1) {
            // 1. Subida até o ponto mais alto do pulo
            _b.vsp = min(_b.vsp + _b.cfg.gravity, _b.cfg.max_fall_speed);
            _b.sub_timer++;

            if (_b.vsp >= -0.35 || _b.sub_timer >= 36) {
                _b.hsp         = 0;
                _b.vsp         = 0;
                _b.x_rem       = 0;
                _b.y_rem       = 0;
                _b.visual_pose = "air_aim";
                _b.sub_phase   = 2;
                _b.sub_timer   = 0;
            }
        } else if (_b.sub_phase == 2) {
            // 2. Hang time no ápice: mira breve e arremessa 2 dinamites em linha reta nos 2 terços
            _b.hsp = 0;
            _b.vsp = 0;
            _b.sub_timer++;

            if (!_b.jump_bomb_thrown && _b.sub_timer >= _jb.throw_at_hang_frame) {
                _b.jump_bomb_thrown = true;
                _b.visual_pose      = "throw";

                var _sy      = _b.y - 30;
                var _floor_y = _b.get_arena_floor_y();

                for (var _k = 0; _k < array_length(_b.jump_bomb_targets); _k++) {
                    var _tx   = _b.jump_bomb_targets[_k];
                    var _dx   = _tx - _b.x;
                    var _dy   = _floor_y - _sy;
                    var _dist = max(1, sqrt(_dx * _dx + _dy * _dy));
                    var _vx   = (_dx / _dist) * _jb.projectile_speed;
                    var _vy   = (_dy / _dist) * _jb.projectile_speed;

                    instance_create_layer(_b.x, _sy, _b.layer, obj_ozzie_dynamite, {
                        mode:             "straight",
                        dir:              (_dx >= 0) ? 1 : -1,
                        vx:               _vx,
                        vy:               _vy,
                        grav:             0,
                        target_x:         _tx,
                        target_y:         _floor_y,
                        life:             120,
                        dmg:              _jb.damage,
                        explosion_radius: _jb.explosion_radius,
                        explosion_frames: _jb.explosion_frames,
                        arena_left:       _b.arena_left,
                        arena_right:      _b.arena_right
                    });
                }
            }

            if (_b.sub_timer >= _jb.apex_hang_frames) {
                _b.sub_phase   = 3;
                _b.sub_timer   = 0;
                _b.visual_pose = "fall";
            }
        } else if (_b.sub_phase == 3) {
            // 3. Queda de volta ao piso
            _b.vsp = min(_b.vsp + _b.cfg.gravity, _b.cfg.max_fall_speed);
            if (_b.on_ground && _b.vsp >= 0) {
                _b.vsp         = 0;
                _b.hsp         = 0;
                _b.sub_phase   = 4;
                _b.sub_timer   = 0;
                _b.visual_pose = "idle";
            }
        } else {
            // 4. Recovery curto
            _b.sub_timer++;
            if (_b.sub_timer >= _jb.recovery_frames) {
                _b.fsm.change("Idle");
            }
        }
    };

    static leave = function(_b) {
        _b.jump_bomb_targets = [];
        _b.jump_bomb_thrown  = false;
    };
}

// =============================================================================
// ATAQUE 2 — GANCHO NO TETO / DESABAMENTO ESTILO GUTS MAN
// Ozzie se pendura pelo rabo no gancho central, balança de lado a lado e
// arremessa bombas nos buracos do teto. Cada explosão derruba uma rocha grande
// que se parte em 4 pedras menores em arcos curtos na região de impacto.
// =============================================================================
function OzzieStateCeilingSwing() : OzzieState() constructor {
    uses_gravity = false;

    static enter = function(_b) {
        var _cs = _b.cfg.ceiling_swing;
        _b.hsp          = 0;
        _b.vsp          = 0;
        _b.sub_phase    = 0; // 0 = salto para o gancho | 1 = balançando e arremessando | 2 = queda | 3 = recovery
        _b.sub_timer    = 0;
        _b.hanging      = false;
        _b.visual_pose  = "jump";

        _b.leap_start_x = _b.x;
        _b.leap_start_y = _b.y;
        _b.track_y      = _b.get_ceiling_track_y();
        _b.hook_x       = _b.get_ceiling_hook_x();
        _b.hook_y       = _b.track_y + 4;

        var _count       = (_b.phase == 2) ? _cs.count_phase2 : _cs.count_phase1;
        _b.plant_targets = _b.pick_ceiling_holes(_count);
        _b.plant_index   = 0;
        _b.swing_timer   = 0;
        _b.swing_angle   = 0;
        _b.throw_cd      = floor(_cs.throw_interval_frames * 0.55);
    };

    static step = function(_b) {
        var _cs = _b.cfg.ceiling_swing;

        if (_b.sub_phase == 0) {
            // 0. Salto parabólico até o gancho central do teto
            _b.sub_timer++;
            var _t      = clamp(_b.sub_timer / max(1, _cs.jump_frames), 0, 1);
            var _e      = 1 - power(1 - _t, 2);
            var _dest_y = _b.hook_y + _cs.swing_rope_len + 42;
            _b.x = round(lerp(_b.leap_start_x, _b.hook_x, _e));
            _b.y = round(lerp(_b.leap_start_y, _dest_y, _e));

            if (_t >= 1) {
                _b.sub_phase   = 1;
                _b.sub_timer   = 0;
                _b.hanging     = true;
                _b.visual_pose = "hang";
            }
        } else if (_b.sub_phase == 1) {
            // 1. Pendurado pela cauda no gancho central, balançando em pêndulo
            _b.swing_timer++;
            _b.swing_angle = sin(_b.swing_timer * _cs.swing_speed) * _cs.swing_max_deg;

            var _rad     = degtorad(_b.swing_angle);
            var _pivot_x = _b.hook_x + sin(_rad) * _cs.swing_rope_len;
            var _pivot_y = _b.hook_y + cos(_rad) * _cs.swing_rope_len;
            _b.x = round(_pivot_x);
            _b.y = round(_pivot_y + 42);

            if (_b.plant_index < array_length(_b.plant_targets)) {
                var _next_hx = _b.plant_targets[_b.plant_index];
                if (_next_hx != _b.x) _b.facing = sign(_next_hx - _b.x);
            }

            if (_b.throw_cd > 0) {
                _b.throw_cd--;
                if (_b.throw_cd == _cs.throw_interval_frames - 6) {
                    _b.visual_pose = "hang";
                }
            } else {
                if (_b.plant_index >= array_length(_b.plant_targets)) {
                    // Solta do gancho mantendo um pequeno embalo do balanço
                    _b.sub_phase   = 2;
                    _b.sub_timer   = 0;
                    _b.hanging     = false;
                    _b.hsp         = clamp(cos(_b.swing_timer * _cs.swing_speed) * 2.0, -2.0, 2.0);
                    _b.vsp         = 0;
                    _b.visual_pose = "fall";
                    return;
                }

                // Arremessa dinamite da mão direto para o buraco sorteado no teto
                var _hx   = _b.plant_targets[_b.plant_index];
                var _hy   = _b.track_y + 2;
                var _fuse = _cs.fuse_base_frames + (_b.plant_index * _cs.fuse_step_frames);

                instance_create_layer(_b.x + _b.facing * 10, _b.y - 16, _b.layer, obj_ozzie_dynamite, {
                    mode:             "ceiling_flight",
                    dir:              _b.facing,
                    start_x:          _b.x + _b.facing * 10,
                    start_y:          _b.y - 16,
                    target_x:         _hx,
                    target_y:         _hy,
                    flight_frames:    _cs.bomb_flight_frames,
                    fuse_timer:       _fuse,
                    fuse_max:         _fuse,
                    order_num:        _b.plant_index + 1,
                    rock_size:        _cs.rock_size,
                    rock_hitbox_size: _cs.rock_hitbox_size,
                    rock_gravity:     _cs.rock_gravity,
                    rock_max_fall:    _cs.rock_max_fall,
                    rock_damage:      _cs.rock_damage,
                    shard_damage:     _cs.shard_damage,
                    shard_gravity:    _cs.shard_gravity,
                    shard_inner_vx:   _cs.shard_inner_vx,
                    shard_inner_vy:   _cs.shard_inner_vy,
                    shard_outer_vx:   _cs.shard_outer_vx,
                    shard_outer_vy:   _cs.shard_outer_vy,
                    shard_max_life:   _cs.shard_max_life
                });

                _b.plant_index++;
                _b.throw_cd    = _cs.throw_interval_frames;
                _b.visual_pose = "hang_throw";
            }
        } else if (_b.sub_phase == 2) {
            // 2. Queda de volta ao chão
            _b.vsp = min(_b.vsp + _b.cfg.gravity, _b.cfg.max_fall_speed);
            _b.hsp *= 0.96;
            if (_b.on_ground && _b.vsp >= 0) {
                _b.hsp         = 0;
                _b.vsp         = 0;
                _b.sub_phase   = 3;
                _b.sub_timer   = 0;
                _b.visual_pose = "idle";
            }
        } else {
            // 3. Recovery
            _b.sub_timer++;
            if (_b.sub_timer >= _cs.recovery_frames) {
                _b.fsm.change("Idle");
            }
        }
    };

    static leave = function(_b) {
        _b.hanging     = false;
        _b.swing_angle = 0;
    };
}

// =============================================================================
// ATAQUE 3 — CHAIN BLAST (Exclusivo Fase 2 — Salto de canto a canto + colunas de fogo)
// Ozzie pula de um canto da arena ao outro deixando um rastro de 6 dinamites
// que detonam em sucessão criando colunas de fogo. Permite dois tipos de esquiva:
//   1) Posicionar-se com precisão nos vãos entre as colunas (42px livres)
//   2) Acertar o timing entre uma explosão e a próxima para atravessar a onda
// =============================================================================
function OzzieStateChainBlast() : OzzieState() constructor {
    uses_gravity = false;

    static enter = function(_b) {
        var _cb = _b.cfg.chain_blast;
        _b.hsp         = 0;
        _b.vsp         = 0;
        _b.hanging     = false;
        _b.sub_phase   = 0; // 0 = ir ao canto | 1 = windup | 2 = salto deixando rastro | 3 = esperar explosões + recovery
        _b.sub_timer   = 0;
        _b.visual_pose = "run";

        var _mid = (_b.arena_left + _b.arena_right) * 0.5;
        if (_b.x <= _mid) {
            _b.chain_start_x = _b.arena_left + 32;  // 48
            _b.chain_end_x   = _b.arena_right - 32; // 432
            _b.chain_dir     = 1;
        } else {
            _b.chain_start_x = _b.arena_right - 32; // 432
            _b.chain_end_x   = _b.arena_left + 32;  // 48
            _b.chain_dir     = -1;
        }

        // Prepara as posições X uniformes das colunas na direção do salto
        var _n    = max(2, _cb.bomb_count);
        var _minx = _b.arena_left + 48;  // 64
        var _maxx = _b.arena_right - 48; // 416
        _b.chain_spots = [];
        for (var _i = 0; _i < _n; _i++) {
            var _frac = (_n > 1) ? (_i / (_n - 1)) : 0.5;
            var _px   = (_b.chain_dir > 0) ? lerp(_minx, _maxx, _frac) : lerp(_maxx, _minx, _frac);
            array_push(_b.chain_spots, round(_px));
        }
        _b.chain_drop_index = 0;
        _b.chain_floor_y    = _b.get_arena_floor_y();
    };

    static step = function(_b) {
        var _cb = _b.cfg.chain_blast;

        if (_b.sub_phase == 0) {
            // 0. Corre até o canto inicial mais próximo
            var _dx = _b.chain_start_x - _b.x;
            if (abs(_dx) <= _cb.reposition_speed + 2) {
                _b.x           = _b.chain_start_x;
                _b.y           = _b.chain_floor_y;
                _b.hsp         = 0;
                _b.facing      = _b.chain_dir;
                _b.sub_phase   = 1;
                _b.sub_timer   = 0;
                _b.visual_pose = "chain_windup";
            } else {
                _b.facing = sign(_dx);
                _b.hsp    = _b.facing * _cb.reposition_speed;
            }
        } else if (_b.sub_phase == 1) {
            // 1. Agachamento de telegraph apontando para o outro lado da sala
            _b.hsp    = 0;
            _b.facing = _b.chain_dir;
            _b.sub_timer++;
            if (_b.sub_timer >= _cb.windup_frames) {
                _b.sub_phase   = 2;
                _b.sub_timer   = 0;
                _b.visual_pose = "jump";
                if (instance_exists(obj_game_controller)) {
                    instance_find(obj_game_controller, 0).screen_shake(6, 2);
                }
            }
        } else if (_b.sub_phase == 2) {
            // 2. Salto parabólico limpo de canto a canto soltando rastro de dinamites
            _b.sub_timer++;
            var _t = clamp(_b.sub_timer / max(1, _cb.leap_frames), 0, 1);
            _b.x   = round(lerp(_b.chain_start_x, _b.chain_end_x, _t));
            _b.y   = round(_b.chain_floor_y - sin(_t * pi) * _cb.leap_arc_height);

            // Solta cada dinamite assim que Ozzie passa pela sua coordenada X
            while (_b.chain_drop_index < array_length(_b.chain_spots)) {
                var _sx     = _b.chain_spots[_b.chain_drop_index];
                var _passed = (_b.chain_dir > 0) ? (_b.x >= _sx) : (_b.x <= _sx);
                if (!_passed) break;

                var _rem_leap = max(0, _cb.leap_frames - _b.sub_timer);
                var _fuse     = _rem_leap + _cb.fuse_base_frames + (_b.chain_drop_index * _cb.fuse_step_frames);

                instance_create_layer(_sx, _b.y - 16, _b.layer, obj_ozzie_dynamite, {
                    mode:                 "chain_bomb",
                    dir:                  _b.chain_dir,
                    target_x:             _sx,
                    target_y:             _b.chain_floor_y,
                    fuse_timer:           _fuse,
                    fuse_max:             _fuse,
                    order_num:            _b.chain_drop_index + 1,
                    pillar_width:         _cb.pillar_width,
                    pillar_hitbox_width:  _cb.pillar_hitbox_width,
                    pillar_height:        _cb.pillar_height,
                    pillar_active_frames: _cb.pillar_active_frames,
                    explosion_frames:     _cb.pillar_total_frames,
                    dmg:                  _cb.damage,
                    kb_x:                 _cb.kb_x,
                    kb_y:                 _cb.kb_y
                });

                _b.chain_drop_index++;
            }

            if (_t >= 1) {
                _b.x           = _b.chain_end_x;
                _b.y           = _b.chain_floor_y;
                _b.hsp         = 0;
                _b.vsp         = 0;
                _b.face_player();
                _b.sub_phase   = 3;
                _b.sub_timer   = 0;
                _b.visual_pose = "taunt";
            }
        } else {
            // 3. Aguarda a cadeia de colunas terminar antes do recovery (leitura limpa)
            _b.hsp = 0;
            _b.face_player();
            if (!instance_exists(obj_ozzie_dynamite)) {
                _b.visual_pose = "idle";
                _b.sub_timer++;
                if (_b.sub_timer >= _cb.recovery_frames) {
                    _b.fsm.change("Idle");
                }
            }
        }
    };
}

// =============================================================================
// PLAYING POSSUM — Transição dramática de 50% HP
//   0 = Impacto em slow-mo + stagger
//   1 = Recuo cambaleante até o canto oposto
//   2 = Pausa tensa pré-duelo
//   3 = Aguardando Duelo QTE intermediário
//   4 = Vitória no duelo -> queda teatral girando em slow-mo até "cair duro"
//   5 = Falsa vitória (BOUNTY COLLECTED!)
//   6 = Brilho dourado no olho (HEH... PLAYING POSSUM!)
//   7 = Salto rindo + dinamite quebrando o piso da Fase 1
//   8 = Queda ao Subnível Egípcio e retomada da Fase 2
// =============================================================================
function OzzieStatePlayingPossum() : OzzieState() constructor {
    static enter = function(_b) {
        var _pp = _b.cfg.playing_possum;
        _b.hsp                   = 0;
        _b.vsp                   = 0;
        _b.hanging               = false;
        _b.hurtbox.active        = false;
        _b.contact_hitbox.active = false;
        _b.sub_phase             = 0;
        _b.sub_timer             = 0;
        _b.fake_victory_banner   = 0;
        _b.eye_glint_t           = 0;
        _b.dramatic_spin         = 0;
        _b.fall_landed           = false;

        // Limpa projéteis em andamento antes da transição dramática
        with (obj_ozzie_dynamite) instance_destroy();
        with (obj_ozzie_rock)     instance_destroy();

        // Escolhe o canto oposto ao player e empurra Ozzie num recuo dramático em slow-mo
        var _mid  = (_b.arena_left + _b.arena_right) * 0.5;
        var _px   = instance_exists(obj_player) ? instance_find(obj_player, 0).x : (_b.arena_left + 80);
        var _away = (_px <= _b.x) ? 1 : -1;
        _b.retreat_x   = (_px < _mid) ? (_b.arena_right - 48) : (_b.arena_left + 48);
        _b.facing      = -_away;
        _b.hsp         = _away * 2.2;
        _b.vsp         = -3.8;
        _b.visual_pose = "stagger";

        if (instance_exists(obj_game_controller)) {
            var _gc = instance_find(obj_game_controller, 0);
            _gc.screen_shake(12, 4);
            _gc.trigger_slowmo(_pp.trigger_slowmo_frames, _pp.trigger_slowmo_fps, 0.45);
        }
    };

    static step = function(_b) {
        var _pp = _b.cfg.playing_possum;

        if (_b.sub_phase == 0) {
            // 0. Cambaleada dramática em slow-mo ao atingir 50% HP
            _b.sub_timer++;
            _b.dramatic_spin += -_b.facing * 12;
            if (_b.on_ground && _b.vsp >= 0) {
                _b.hsp *= 0.80;
                if (abs(_b.hsp) < 0.15) _b.hsp = 0;
            }
            if (_b.sub_timer >= _pp.stagger_frames && _b.on_ground) {
                _b.hsp           = 0;
                _b.dramatic_spin = 0;
                _b.sub_phase     = 1;
                _b.sub_timer     = 0;
                _b.visual_pose   = "stagger_retreat";
            }
        } else if (_b.sub_phase == 1) {
            // 1. Recua cambaleando até o canto da tela
            var _dx = _b.retreat_x - _b.x;
            if (abs(_dx) <= _pp.retreat_speed + 2 && _b.on_ground) {
                _b.x           = _b.retreat_x;
                _b.hsp         = 0;
                _b.face_player();
                _b.visual_pose = "kneel_pant";
                _b.sub_phase   = 2;
                _b.sub_timer   = 0;
            } else {
                _b.facing = (_dx != 0) ? sign(_dx) : _b.facing;
                _b.hsp    = _b.facing * _pp.retreat_speed;
            }
        } else if (_b.sub_phase == 2) {
            // 2. Pausa breve de tensão antes de puxar o Duelo QTE
            _b.hsp = 0;
            _b.face_player();
            _b.sub_timer++;
            if (_b.sub_timer >= _pp.pre_duel_pause_frames) {
                _b.visual_pose = "idle";
                _b.sub_phase   = 3;
                _b.sub_timer   = 0;

                global.duel.start(
                    _b.id,
                    _b.max_hp,
                    _b.on_phase1_duel_win,
                    _b.on_phase1_duel_lose,
                    _b.cfg.duel_phase1_cpu_frames,
                    {
                        is_phase_transition: true,
                        heal_pct_override:   _b.cfg.phase1_fail_heal_pct,
                        opponent_eye_color:  make_color_rgb(255, 186, 48),
                        result_duration:     48
                    }
                );
            }
        } else if (_b.sub_phase == 3) {
            // 3. Aguardando resolução do DuelManager
            _b.hsp = 0;
        } else if (_b.sub_phase == 4) {
            // 4. Pós-vitória no Duelo: gira dramaticamente em slow-mo e "cai duro" no chão
            _b.sub_timer++;

            if (instance_exists(obj_player)) {
                var _p0 = instance_find(obj_player, 0);
                if (!_p0.fsm.is_in("DuelQTE")) _p0.fsm.change("DuelQTE", true);
            }

            if (!_b.fall_landed) {
                _b.dramatic_spin += -_b.facing * 22;
                if (_b.sub_timer >= 6 && _b.on_ground && _b.vsp >= 0) {
                    _b.fall_landed   = true;
                    _b.hsp           = 0;
                    _b.vsp           = 0;
                    _b.dramatic_spin = 0;
                    _b.visual_pose   = "playing_dead";
                    _b.spawn_thud_dust(_b.x, _b.y);
                    if (instance_exists(obj_game_controller)) {
                        instance_find(obj_game_controller, 0).screen_shake(9, 3);
                    }
                }
            } else {
                _b.hsp = 0;
                if (_b.sub_timer >= _pp.fake_fall_min_frames) {
                    if (instance_exists(obj_game_controller)) {
                        instance_find(obj_game_controller, 0).reset_slowmo();
                    }
                    _b.sub_phase           = 5;
                    _b.sub_timer           = 0;
                    _b.fake_victory_banner = 1;
                    _b.visual_pose         = "playing_dead";
                }
            }
        } else if (_b.sub_phase == 5) {
            // 5. Falsa vitória (~1.65s) com Ozzie estirado de costas
            _b.hsp                 = 0;
            _b.visual_pose         = "playing_dead";
            _b.fake_victory_banner = 1;
            _b.sub_timer++;

            if (instance_exists(obj_player)) {
                var _p = instance_find(obj_player, 0);
                if (!_p.fsm.is_in("DuelQTE")) _p.fsm.change("DuelQTE", true);
            }

            if (_b.sub_timer >= _pp.fake_victory_frames) {
                _b.sub_phase           = 6;
                _b.sub_timer           = 0;
                _b.fake_victory_banner = 2;
                _b.visual_pose         = "eye_glint";
            }
        } else if (_b.sub_phase == 6) {
            // 6. Olho brilha em DOURADO (prenúncio de Anubis!)
            _b.sub_timer++;
            _b.eye_glint_t = _b.sub_timer / max(1, _pp.eye_glint_frames);

            if (_b.sub_timer >= _pp.eye_glint_frames) {
                _b.sub_phase   = 7;
                _b.sub_timer   = 0;
                _b.visual_pose = "taunt";
                _b.vsp         = -5.8;

                var _mid2 = (_b.arena_left + _b.arena_right) * 0.5;
                instance_create_layer(_b.x, _b.y - 36, _b.layer, obj_ozzie_dynamite, {
                    mode: "floor_breaker",
                    vx:   (_mid2 - _b.x) / max(1, _pp.floor_break_delay_frames),
                    vy:   -2.0,
                    grav: 0.35
                });
            }
        } else if (_b.sub_phase == 7) {
            // 7. Dinamite explode o piso da Fase 1 -> ambos caem para o Subnível Egípcio
            _b.sub_timer++;
            if (_b.sub_timer == _pp.floor_break_delay_frames) {
                _b.break_act1_floor();
                _b.fake_victory_banner = 0;

                if (instance_exists(obj_player)) {
                    var _p2 = instance_find(obj_player, 0);
                    if (_p2.fsm.is_in("DuelQTE")) {
                        _p2.fsm.change("Fall", true);
                    }
                }

                _b.sub_phase = 8;
                _b.sub_timer = 0;
            }
        } else {
            // 8. Queda até o Subnível da Fase 2 e retomada do combate com 50% HP
            var _ozzie_in_act2  = (_b.y >= 460 && _b.on_ground);
            var _player_in_act2 = true;
            if (instance_exists(obj_player)) {
                var _p3 = instance_find(obj_player, 0);
                _player_in_act2 = (_p3.y >= 430);
            }

            if (_ozzie_in_act2 && _player_in_act2) {
                _b.cam_lock_min_y = 274;
                _b.cam_lock_max_y = 274;
                _b.sub_timer++;
                if (_b.sub_timer >= _pp.fall_settle_frames) {
                    _b.phase                 = 2;
                    _b.chain_blast_used      = false;
                    _b.last_attack           = "";
                    _b.hurtbox.active        = true;
                    _b.contact_hitbox.active = true;
                    _b.fsm.change("Idle");
                }
            }
        }
    };

    static leave = function(_b) {
        _b.fake_victory_banner = 0;
        _b.eye_glint_t         = 0;
        _b.dramatic_spin       = 0;
        if (instance_exists(obj_game_controller)) {
            instance_find(obj_game_controller, 0).reset_slowmo();
        }
    };
}

// =============================================================================
// DEFEATED — 0% HP na Fase 2 -> Slow-mo breve de impacto + Duelo QTE definitivo
// =============================================================================
function OzzieStateDefeated() : OzzieState() constructor {
    static enter = function(_b) {
        _b.hsp                   = 0;
        _b.hanging               = false;
        _b.hurtbox.active        = false;
        _b.contact_hitbox.active = false;
        _b.sub_phase             = 0; // 0 = slow-mo stagger | 1 = aguardando duelo final
        _b.sub_timer             = 0;
        _b.visual_pose           = "kneel_pant";
        _b.dramatic_spin         = 0;

        with (obj_ozzie_dynamite) instance_destroy();
        with (obj_ozzie_rock)     instance_destroy();
        with (obj_ozzie_minecart) instance_destroy();

        if (instance_exists(obj_game_controller)) {
            var _gc = instance_find(obj_game_controller, 0);
            _gc.screen_shake(14, 4);
            _gc.trigger_slowmo(16, 20, 0.50);
        }
    };

    static step = function(_b) {
        _b.hsp = 0;
        if (_b.sub_phase == 0) {
            _b.sub_timer++;
            if (_b.sub_timer >= 18 && _b.on_ground) {
                if (instance_exists(obj_game_controller)) {
                    instance_find(obj_game_controller, 0).reset_slowmo();
                }
                _b.sub_phase = 1;
                global.duel.start(
                    _b.id,
                    _b.max_hp,
                    _b.on_final_duel_win,
                    _b.on_final_duel_lose,
                    _b.cfg.duel_final_cpu_frames,
                    {
                        is_phase_transition: false,
                        opponent_eye_color:  make_color_rgb(255, 210, 64)
                    }
                );
            }
        }
    };
}
