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
// INTRO — apresentação breve antes do combate começar
// =============================================================================
function OzzieStateIntro() : OzzieState() constructor {
    static enter = function(_b) {
        _b.hsp               = 0;
        _b.visual_pose       = "taunt";
        _b.hurtbox.active    = false;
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

        // 1. Garantia da FSM na Fase 2: Carrinho Explosivo obrigatório logo na 1ª rotação
        if (_b.phase == 2 && !_b.minecart_used) {
            _b.minecart_used = true;
            _b.last_attack   = "MinecartLever";
            _b.fsm.change("MinecartLever");
            return;
        }

        // 2. Seletor ponderado com anti-repetição
        var _chosen = "ShortFuse";
        if (_b.phase == 1) {
            if (_b.last_attack == "ShortFuse") {
                _chosen = "CeilingTrack";
            } else if (_b.last_attack == "CeilingTrack") {
                _chosen = "ShortFuse";
            } else {
                _chosen = (irandom(99) < 60) ? "ShortFuse" : "CeilingTrack";
            }
        } else {
            // Fase 2: ShortFuse (40), CeilingTrack (30), MinecartLever (30) sem repetir o último
            var _pool    = [];
            var _weights = [];
            if (_b.last_attack != "ShortFuse")     { array_push(_pool, "ShortFuse");     array_push(_weights, 40); }
            if (_b.last_attack != "CeilingTrack")  { array_push(_pool, "CeilingTrack");  array_push(_weights, 30); }
            if (_b.last_attack != "MinecartLever") { array_push(_pool, "MinecartLever"); array_push(_weights, 30); }

            var _total = 0;
            for (var _i = 0; _i < array_length(_weights); _i++) _total += _weights[_i];
            var _roll = irandom(max(0, _total - 1));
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
        // Gira para o lado aberto da arena para cobrir mais tela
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
// ATAQUE 1 — PAVIO CURTO (Parábola de 2-3 dinamites com vx escalonado)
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

        // Se não veio do TurnTelegraph, confirma que não está virado para a parede colada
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
                _b.sub_timer   = _sf.throw_interval_frames; // Dispara 1ª banana já
                _b.visual_pose = "throw";
            }
        } else if (_b.sub_phase == 1) {
            if (_b.sub_timer >= _sf.throw_interval_frames) {
                _b.sub_timer = 0;

                // Escolhe vx escalonado (curto / médio / longo)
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
// ATAQUE 2 — TRILHO AÉREO / DESABAMENTO PROGRAMADO
// =============================================================================
function OzzieStateCeilingTrack() : OzzieState() constructor {
    uses_gravity = false;

    static enter = function(_b) {
        var _ct = _b.cfg.ceiling_track;
        _b.hsp         = 0;
        _b.vsp         = 0;
        _b.sub_phase   = 0; // 0 = salto para o trilho | 1 = pendurado plantando | 2 = queda | 3 = recovery
        _b.sub_timer   = 0;
        _b.hanging     = false;
        _b.visual_pose = "jump";

        _b.leap_start_x = _b.x;
        _b.leap_start_y = _b.y;
        _b.track_y      = _b.get_ceiling_track_y();

        // Sorteia posições com Regra de Coluna Segura (>= safe_gap_px livre)
        var _count       = (_b.phase == 2) ? _ct.count_phase2 : _ct.count_phase1;
        _b.plant_targets = _b.generate_ceiling_spots(_count, _ct.safe_gap_px);
        _b.plant_index   = 0;
        _b.plant_pause   = 0;
        _b.leap_target_x = (array_length(_b.plant_targets) > 0) ? _b.plant_targets[0] : 240;
    };

    static step = function(_b) {
        var _ct = _b.cfg.ceiling_track;

        if (_b.sub_phase == 0) {
            // Salto parabólico limpo até o trilho do teto
            _b.sub_timer++;
            var _t = clamp(_b.sub_timer / max(1, _ct.jump_frames), 0, 1);
            var _e = 1 - power(1 - _t, 2);
            _b.x = round(lerp(_b.leap_start_x, _b.leap_target_x, _e));
            // Pendurado no trilho: pés ficam em track_y + 52 (cauda presa em track_y)
            _b.y = round(lerp(_b.leap_start_y, _b.track_y + 52, _e));

            if (_t >= 1) {
                _b.sub_phase   = 1;
                _b.sub_timer   = 0;
                _b.hanging     = true;
                _b.visual_pose = "hang";
                _b.plant_pause = _ct.plant_pause_frames;
            }
        } else if (_b.sub_phase == 1) {
            // Desloca-se pelo trilho superior com a cauda e planta cargas em sequência
            if (_b.plant_index >= array_length(_b.plant_targets)) {
                _b.sub_phase   = 2;
                _b.sub_timer   = 0;
                _b.hanging     = false;
                _b.vsp         = 0;
                _b.visual_pose = "fall";
                return;
            }

            var _tx = _b.plant_targets[_b.plant_index];
            var _dx = _tx - _b.x;

            if (abs(_dx) > _ct.move_speed) {
                _b.facing = sign(_dx);
                _b.x += _b.facing * _ct.move_speed;
            } else {
                _b.x = round(_tx);
                if (_b.plant_pause > 0) {
                    _b.plant_pause--;
                } else {
                    // Encaixa dinamite no trilho com pavio sequencial (explode na ordem plantada)
                    var _fuse = _ct.fuse_base_frames + (_b.plant_index * _ct.fuse_step_frames);
                    instance_create_layer(_b.x, _b.track_y + 4, _b.layer, obj_ozzie_dynamite, {
                        mode:         "ceiling",
                        fuse_timer:   _fuse,
                        fuse_max:     _fuse,
                        order_num:    _b.plant_index + 1,
                        rock_gravity: _ct.rock_gravity,
                        rock_max_fall:_ct.rock_max_fall,
                        rock_damage:  _ct.rock_damage
                    });

                    _b.plant_index++;
                    _b.plant_pause = _ct.plant_pause_frames;
                }
            }
        } else if (_b.sub_phase == 2) {
            // Cai de volta ao chão usando gravidade manual e move_and_collide do Step
            _b.vsp = min(_b.vsp + _b.cfg.gravity, _b.cfg.max_fall_speed);
            if (_b.on_ground && _b.vsp >= 0) {
                _b.vsp         = 0;
                _b.sub_phase   = 3;
                _b.sub_timer   = 0;
                _b.visual_pose = "idle";
            }
        } else {
            _b.sub_timer++;
            if (_b.sub_timer >= _ct.recovery_frames) {
                _b.fsm.change("Idle");
            }
        }
    };

    static leave = function(_b) {
        _b.hanging = false;
    };
}

// =============================================================================
// ATAQUE 3 — CARRINHO EXPLOSIVO (Exclusivo Fase 2 — Alavanca Central + 4 Túneis)
// =============================================================================
function OzzieStateMinecartLever() : OzzieState() constructor {
    static enter = function(_b) {
        _b.hsp         = 0;
        _b.sub_phase   = 0; // 0 = ir até a alavanca | 1 = puxar alavanca | 2 = telegraph | 3 = recovery
        _b.sub_timer   = 0;
        _b.visual_pose = "run";
    };

    static step = function(_b) {
        var _mc = _b.cfg.minecart;

        if (_b.sub_phase == 0) {
            // Corre até a alavanca central (x = lever_x), saltando degraus de 16px se necessário
            var _dx = _b.lever_x - _b.x;
            if (abs(_dx) <= _mc.move_speed + 2) {
                _b.x           = _b.lever_x;
                _b.hsp         = 0;
                _b.sub_phase   = 1;
                _b.sub_timer   = 0;
                _b.visual_pose = "lever";
                _b.face_player();
            } else {
                _b.facing = sign(_dx);
                _b.hsp    = _b.facing * _mc.move_speed;
                _b.try_step_hop();
            }
        } else if (_b.sub_phase == 1) {
            _b.hsp = 0;
            _b.sub_timer++;
            if (_b.sub_timer >= _mc.lever_pull_frames) {
                // Aciona a alavanca e sorteia uma das 4 saídas de túneis (sem repetir a última)
                _b.lever_state = -_b.lever_state;
                var _route = irandom(3);
                if (_route == _b.last_minecart_route) {
                    _route = (_route + 1 + irandom(2)) mod 4;
                }
                _b.last_minecart_route   = _route;
                _b.tunnel_telegraph_id   = _route;
                _b.tunnel_telegraph_timer = _mc.telegraph_frames;
                _b.tunnel_telegraph_max   = _mc.telegraph_frames;

                if (instance_exists(obj_game_controller)) {
                    instance_find(obj_game_controller, 0).screen_shake(6, 2);
                }

                _b.sub_phase   = 2;
                _b.sub_timer   = 0;
                _b.visual_pose = "taunt";
            }
        } else if (_b.sub_phase == 2) {
            _b.hsp = 0;
            if (_b.tunnel_telegraph_timer <= 0) {
                // Dispara o Carrinho Explosivo pela rota telegrafada
                var _r = _b.tunnel_routes[_b.tunnel_telegraph_id];
                instance_create_layer(_r.sx, _r.sy, _b.layer, obj_ozzie_minecart, {
                    route_id:   _b.tunnel_telegraph_id,
                    sx:         _r.sx,
                    sy:         _r.sy,
                    ex:         _r.ex,
                    ey:         _r.ey,
                    spd:        _mc.cart_speed,
                    dmg:        _mc.damage,
                    kb_x:       _mc.kb_x,
                    kb_y:       _mc.kb_y
                });

                _b.tunnel_telegraph_id = -1;
                _b.sub_phase           = 3;
                _b.sub_timer           = 0;
                _b.visual_pose         = "idle";
            }
        } else {
            _b.hsp = 0;
            _b.sub_timer++;
            if (_b.sub_timer >= _mc.recovery_frames) {
                _b.fsm.change("Idle");
            }
        }
    };
}

// =============================================================================
// PLAYING POSSUM — Transição de 50% HP (Duelo Falso -> Olho Dourado -> Queda Fase 2)
// =============================================================================
function OzzieStatePlayingPossum() : OzzieState() constructor {
    static enter = function(_b) {
        _b.hsp                   = 0;
        _b.vsp                   = 0;
        _b.hanging               = false;
        _b.hurtbox.active        = false;
        _b.contact_hitbox.active = false;
        _b.sub_phase             = 0; // 0=recuar | 1=aguardando duelo | 2=falsa vitória | 3=brilho dourado | 4=salto+dinamite | 5=queda Fase 2
        _b.sub_timer             = 0;
        _b.visual_pose           = "run";
        _b.fake_victory_banner   = 0; // 0=off | 1=BOUNTY COLLECTED! | 2=PLAYING POSSUM!
        _b.eye_glint_t           = 0;

        // Limpa projéteis em andamento antes de recuar para o duelo
        with (obj_ozzie_dynamite) instance_destroy();
        with (obj_ozzie_rock)     instance_destroy();

        // Escolhe o canto oposto ao player para enquadrar bem o Duelo
        var _px = instance_exists(obj_player) ? instance_find(obj_player, 0).x : 96;
        _b.retreat_x = (_px < 240) ? (_b.arena_right - 48) : (_b.arena_left + 48);
    };

    static step = function(_b) {
        var _pp = _b.cfg.playing_possum;

        if (_b.sub_phase == 0) {
            // 0. Recua até o canto da tela e dispara o Duelo QTE intermediário
            var _dx = _b.retreat_x - _b.x;
            if (abs(_dx) <= _pp.retreat_speed + 2 && _b.on_ground) {
                _b.x           = _b.retreat_x;
                _b.hsp         = 0;
                _b.face_player();
                _b.visual_pose = "idle";
                _b.sub_phase   = 1;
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
            } else {
                _b.facing = (_dx != 0) ? sign(_dx) : _b.facing;
                _b.hsp    = _b.facing * _pp.retreat_speed;
            }
        } else if (_b.sub_phase == 1) {
            // 1. Aguardando resolução do DuelManager (callbacks mudam para sub_phase 2 ou voltam para Idle)
            _b.hsp = 0;
        } else if (_b.sub_phase == 2) {
            // 2. Jogador venceu o duelo intermediário: Ozzie finge de morto + falsa vitória (~1.75s)
            _b.hsp                 = 0;
            _b.visual_pose         = "playing_dead";
            _b.fake_victory_banner = 1;
            _b.sub_timer++;

            // Mantém a Catslinger em pose tranquila durante o fakeout
            if (instance_exists(obj_player)) {
                var _p = instance_find(obj_player, 0);
                if (!_p.fsm.is_in("DuelQTE")) _p.fsm.change("DuelQTE", true);
            }

            if (_b.sub_timer >= _pp.fake_victory_frames) {
                _b.sub_phase           = 3;
                _b.sub_timer           = 0;
                _b.fake_victory_banner = 2;
                _b.visual_pose         = "eye_glint";
            }
        } else if (_b.sub_phase == 3) {
            // 3. Olho brilha em DOURADO (prenúncio de Anubis!)
            _b.sub_timer++;
            _b.eye_glint_t = _b.sub_timer / max(1, _pp.eye_glint_frames);

            if (_b.sub_timer >= _pp.eye_glint_frames) {
                _b.sub_phase   = 4;
                _b.sub_timer   = 0;
                _b.visual_pose = "taunt";
                _b.vsp         = -5.8; // Salta rindo!

                // Arremessa a dinamite que vai explodir o piso da Fase 1
                instance_create_layer(_b.x, _b.y - 36, _b.layer, obj_ozzie_dynamite, {
                    mode: "floor_breaker",
                    vx:   (240 - _b.x) / max(1, _pp.floor_break_delay_frames),
                    vy:   -2.0,
                    grav: 0.35
                });
            }
        } else if (_b.sub_phase == 4) {
            // 4. Dinamite atinge o piso -> explode tudo -> ambos caem para o Subnível da Fase 2!
            _b.sub_timer++;
            if (_b.sub_timer == _pp.floor_break_delay_frames) {
                _b.break_act1_floor();
                _b.fake_victory_banner = 0;

                // Libera a Catslinger para cair naturalmente para o Subnível da Fase 2
                if (instance_exists(obj_player)) {
                    var _p2 = instance_find(obj_player, 0);
                    if (_p2.fsm.is_in("DuelQTE")) {
                        _p2.fsm.change("Fall", true);
                    }
                }

                _b.sub_phase = 5;
                _b.sub_timer = 0;
            }
        } else {
            // 5. Queda até o Subnível da Fase 2 e retomada do combate com 50% HP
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
                    _b.minecart_used         = false; // Garante Carrinho Explosivo logo na 1ª rotação!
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
    };
}

// =============================================================================
// DEFEATED — 0% HP na Fase 2 -> Duelo QTE definitivo
// =============================================================================
function OzzieStateDefeated() : OzzieState() constructor {
    static enter = function(_b) {
        _b.hsp                   = 0;
        _b.hanging               = false;
        _b.hurtbox.active        = false;
        _b.contact_hitbox.active = false;
        _b.visual_pose           = "kneel";

        with (obj_ozzie_dynamite) instance_destroy();
        with (obj_ozzie_rock)     instance_destroy();
        with (obj_ozzie_minecart) instance_destroy();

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
    };

    static step = function(_b) {
        _b.hsp = 0;
    };
}
