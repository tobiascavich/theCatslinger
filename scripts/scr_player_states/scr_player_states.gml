/// @description Estados da FSM de movimentação da Catslinger (Checkpoint 1).
///
/// Pilar "Mobilidade Precisa": toda troca de estado aplica a velocidade já no
/// próprio frame (via enter) — nenhum estado espera o próximo Step para reagir.
///
/// Fluxo:
///   Idle <-> Run -> Jump -> Fall -> WallSlide -> WallJump
///     \______\_____\______\__________\___________-> Dash (chão / ar, limitado)
///
/// Contrato com o dono (_p = obj_player):
///   Inputs:   input_x, jump_pressed, jump_held, dash_pressed, dash_held
///   Sensores: on_ground, on_wall (-1 esquerda | 0 | 1 direita)
///   Físicos:  hsp, vsp, facing, air_speed, dash_cd, air_dashes_left, fsm
///   Visual:   anim_play(_sprite, _loop = true, _force = false)

// =============================================================================
// BASE COMPARTILHADA
// =============================================================================
function PlayerState() constructor {
    name          = "";    // Preenchido por StateMachine.add()
    uses_gravity  = true;  // Lido por obj_player para decidir se aplica gravidade
    jump_cut_done = false; // Usado por apply_jump_cut() nos estados de pulo

    static enter = function(_p) {};
    static step  = function(_p) {};
    static leave = function(_p) {};

    /// Controle horizontal no ar. air_speed = run_speed, ou dash_speed após dash-jump.
    static air_control = function(_p) {
        _p.hsp = _p.input_x * _p.air_speed;
        if (_p.input_x != 0) _p.facing = _p.input_x;
    };

    /// Controle horizontal no chão.
    static ground_control = function(_p) {
        _p.hsp = _p.input_x * global.cfg.player.run_speed;
        if (_p.input_x != 0) _p.facing = _p.input_x;
    };

    /// Pulo variável: corta a subida UMA vez ao soltar o botão.
    static apply_jump_cut = function(_p) {
        if (!jump_cut_done && !_p.jump_held && _p.vsp < 0) {
            _p.vsp *= global.cfg.player.jump_cut_multiplier;
            jump_cut_done = true;
        }
    };

    // --- Transições reutilizáveis (retornam true se trocaram de estado) -------

    static try_dash = function(_p) {
        if (!_p.dash_pressed || _p.dash_cd > 0) return false;
        if (!_p.on_ground && _p.air_dashes_left <= 0) return false;
        return _p.fsm.change("Dash");
    };

    /// Wall jump a partir de qualquer estado aéreo encostado na parede (estilo Mega Man X).
    static try_wall_jump = function(_p) {
        if (!_p.jump_pressed || _p.on_ground || _p.on_wall == 0) return false;
        return _p.fsm.change("WallJump", true);
    };

    static try_wall_slide = function(_p) {
        if (_p.on_ground || _p.vsp < 0 || _p.on_wall == 0 || _p.input_x != _p.on_wall) return false;
        return _p.fsm.change("WallSlide");
    };

    static land = function(_p) {
        return _p.fsm.change((_p.input_x != 0) ? "Run" : "Idle");
    };
}

// =============================================================================
// CHÃO
// =============================================================================
function PlayerStateIdle() : PlayerState() constructor {
    static enter = function(_p) {
        _p.hsp       = 0;
        _p.air_speed = global.cfg.player.run_speed;
        _p.anim_play(spr_player_idle, true);
    };

    static step = function(_p) {
        if (!_p.on_ground)    { _p.fsm.change("Fall"); return; }
        if (_p.jump_pressed)  { _p.fsm.change("Jump"); return; }
        if (try_dash(_p))     return;
        if (_p.input_x != 0)  { _p.fsm.change("Run");  return; }
    };
}

function PlayerStateRun() : PlayerState() constructor {
    static enter = function(_p) {
        _p.air_speed = global.cfg.player.run_speed;
        ground_control(_p); // Move já no frame da troca
        _p.anim_play(spr_player_run, true);
    };

    static step = function(_p) {
        ground_control(_p);

        if (!_p.on_ground)    { _p.fsm.change("Fall"); return; }
        if (_p.jump_pressed)  { _p.fsm.change("Jump"); return; }
        if (try_dash(_p))     return;
        if (_p.input_x == 0)  { _p.fsm.change("Idle"); return; }
    };
}

// =============================================================================
// AR
// =============================================================================
function PlayerStateJump() : PlayerState() constructor {
    jump_cut_done = false;

    static enter = function(_p) {
        jump_cut_done = false;
        _p.vsp = global.cfg.player.jump_force;
        air_control(_p); // air_speed é preservado (dash-jump mantém dash_speed)
        _p.anim_play(spr_player_jump, false);
    };

    static step = function(_p) {
        air_control(_p);
        apply_jump_cut(_p);

        if (try_wall_jump(_p)) return;
        if (try_dash(_p))      return;
        if (_p.vsp >= 0)       { _p.fsm.change("Fall"); return; }
    };
}

function PlayerStateFall() : PlayerState() constructor {
    static enter = function(_p) {
        _p.anim_play(spr_player_fall, false);
    };

    static step = function(_p) {
        air_control(_p);

        if (_p.on_ground)      { land(_p); return; }
        if (try_wall_jump(_p)) return;
        if (try_dash(_p))      return;
        if (try_wall_slide(_p)) return;
    };
}

// =============================================================================
// DASH — horizontal, sem gravidade. No chão permite dash-jump (mantém momentum).
// =============================================================================
function PlayerStateDash() : PlayerState() constructor {
    uses_gravity     = false;
    dir              = 1;
    started_grounded = false;

    static enter = function(_p) {
        // Encostado na parede no ar: dash sempre para longe dela.
        if (!_p.on_ground && _p.on_wall != 0) dir = -_p.on_wall;
        else dir = (_p.input_x != 0) ? _p.input_x : _p.facing;

        started_grounded = _p.on_ground;
        if (!started_grounded) _p.air_dashes_left--;

        _p.facing = dir;
        _p.vsp    = 0;
        _p.hsp    = dir * global.cfg.player.dash_speed;
        _p.anim_play(spr_player_dash, false, true);
    };

    static step = function(_p) {
        var _c = global.cfg.player;
        _p.vsp = 0;
        _p.hsp = dir * _c.dash_speed;

        // Dash-jump: pulo no chão durante o dash herda a velocidade do dash.
        if (_p.jump_pressed && _p.on_ground) {
            _p.air_speed = _c.dash_speed;
            _p.fsm.change("Jump");
            return;
        }
        if (try_wall_jump(_p)) return;

        // Saiu de uma borda durante dash no chão: cai mantendo o momentum.
        if (started_grounded && !_p.on_ground) {
            _p.air_speed = _c.dash_speed;
            _p.fsm.change("Fall");
            return;
        }

        if (_p.on_wall == dir || _p.fsm.time_in_state >= _c.dash_duration_frames) {
            if (_p.on_ground) {
                land(_p);
            } else {
                _p.air_speed = _c.run_speed;
                _p.fsm.change("Fall");
            }
        }
    };

    // Cooldown começa ao sair do dash, inclusive se cancelado por pulo.
    static leave = function(_p) {
        _p.dash_cd = global.cfg.player.dash_cooldown_frames;
    };
}

// =============================================================================
// PAREDE
// =============================================================================
function PlayerStateWallSlide() : PlayerState() constructor {
    static enter = function(_p) {
        var _c = global.cfg.player;
        _p.hsp             = 0;
        _p.air_speed       = _c.run_speed;
        _p.air_dashes_left = _c.air_dash_max; // Tocar a parede recarrega o dash aéreo
        _p.vsp             = min(_p.vsp, _c.wall_slide_speed);
        _p.facing          = -_p.on_wall;     // Vira para fora: pronta para atirar
        _p.anim_play(spr_player_wall_slide, false);
    };

    static step = function(_p) {
        if (_p.on_ground)                                 { _p.fsm.change("Idle"); return; }
        if (_p.on_wall == 0 || _p.input_x != _p.on_wall)  { _p.fsm.change("Fall"); return; }
        if (try_wall_jump(_p)) return;
        if (try_dash(_p))      return;

        _p.hsp    = 0;
        _p.vsp    = min(_p.vsp, global.cfg.player.wall_slide_speed);
        _p.facing = -_p.on_wall;
    };
}

function PlayerStateWallJump() : PlayerState() constructor {
    jump_cut_done = false;
    kick_dir      = 1;

    static enter = function(_p) {
        var _c = global.cfg.player;
        jump_cut_done = false;
        kick_dir      = -_p.on_wall;

        _p.facing          = kick_dir;
        _p.vsp             = _c.jump_force;
        _p.hsp             = kick_dir * _c.wall_jump_hspeed;
        _p.air_dashes_left = _c.air_dash_max;
        // Segurar dash no wall jump = dash-wall-jump (herda dash_speed no ar).
        _p.air_speed       = _p.dash_held ? _c.dash_speed : _c.run_speed;
        _p.anim_play(spr_player_jump, false, true);
    };

    static step = function(_p) {
        // Trava curta de input: garante o "chute" para fora da parede.
        // Depois dela, segurar na direção da parede permite escalar a mesma parede.
        if (_p.fsm.time_in_state < global.cfg.player.wall_jump_lock_frames) {
            _p.hsp = kick_dir * global.cfg.player.wall_jump_hspeed;
        } else {
            air_control(_p);
        }
        apply_jump_cut(_p);

        if (try_wall_jump(_p)) return;
        if (try_dash(_p))      return;
        if (_p.vsp >= 0)       { _p.fsm.change("Fall"); return; }
    };
}
