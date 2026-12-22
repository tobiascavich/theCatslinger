/// @description Gerenciador de Duelo do Velho Oeste (Quick Time Event finalizador e de transição).
///
/// Fluxo:
///   INACTIVE -> INTRO (letterbox + close nos olhos) -> WAIT (countdown aleatório)
///            -> DRAW (sinal + corrida contra CPU)   -> RESULT (vitória ou derrota)
///
/// Regras:
///   - Apertar "fire" durante WAIT = queimou a largada (FOUL -> derrota imediata).
///   - Apertar "fire" durante DRAW antes de cpu_reaction_frames = VITÓRIA.
///   - Deixar cpu_reaction_frames expirar = DERROTA (alvo recupera % do HP e combate retoma).
///   - Suporta modo intermediário (is_phase_transition = true) e override de cura (heal_pct_override).

enum DuelPhase {
    INACTIVE,
    INTRO,
    WAIT,
    DRAW,
    RESULT
}

enum DuelOutcome {
    NONE,
    WIN,
    LOSE_SLOW,
    LOSE_EARLY
}

function duel_init() {
    if (!variable_global_exists("duel") || !is_struct(global.duel)) {
        global.duel = new DuelManager();
    }
    return global.duel;
}

function DuelManager() constructor {
    phase               = DuelPhase.INACTIVE;
    outcome             = DuelOutcome.NONE;
    timer               = 0;
    wait_duration       = 120;
    cpu_reaction_frames = 45;
    reaction_frames     = 0;
    reaction_ms         = 0;
    flash_alpha         = 0;
    letterbox_t         = 0; // 0..1 animação das barras cinematográficas

    target              = noone;
    target_max_hp       = 60;
    on_win              = undefined;
    on_lose             = undefined;

    is_phase_transition = false;
    heal_pct_override   = -1;
    opponent_eye_color  = make_color_rgb(220, 48, 48);

    intro_duration      = 45; // 0.75s entrada dramática
    result_duration     = 75; // 1.25s exibição do desfecho

    static is_active = function() {
        return phase != DuelPhase.INACTIVE;
    };

    /// Inicia um Duelo QTE contra _target.
    /// _opts (struct opcional): { is_phase_transition, heal_pct_override, opponent_eye_color, result_duration }
    static start = function(_target, _target_max_hp, _on_win, _on_lose, _cpu_frames_override = -1, _opts = undefined) {
        if (is_active()) return false;

        var _cfg = global.cfg.duel_qte;
        var _min = max(30, _cfg.countdown_min_frames);
        var _max = max(_min, _cfg.countdown_max_frames);

        target              = _target;
        target_max_hp       = max(1, _target_max_hp);
        on_win              = _on_win;
        on_lose             = _on_lose;
        wait_duration       = irandom_range(_min, _max);
        cpu_reaction_frames = (_cpu_frames_override > 0) ? _cpu_frames_override : max(6, _cfg.cpu_reaction_frames_default);

        is_phase_transition = false;
        heal_pct_override   = -1;
        opponent_eye_color  = make_color_rgb(220, 48, 48);
        result_duration     = 75;

        if (is_struct(_opts)) {
            if (struct_exists(_opts, "is_phase_transition")) is_phase_transition = _opts.is_phase_transition;
            if (struct_exists(_opts, "heal_pct_override"))   heal_pct_override   = _opts.heal_pct_override;
            if (struct_exists(_opts, "opponent_eye_color"))  opponent_eye_color  = _opts.opponent_eye_color;
            if (struct_exists(_opts, "result_duration"))     result_duration     = max(20, _opts.result_duration);
        }

        phase           = DuelPhase.INTRO;
        outcome         = DuelOutcome.NONE;
        timer           = 0;
        reaction_frames = 0;
        reaction_ms     = 0;
        flash_alpha     = 0.65;
        letterbox_t     = 0;

        // Limpa projéteis em voo e buffers pendentes para evitar dano/disparo acidental
        with (obj_bullet_revolver) instance_destroy();
        with (obj_ozzie_dynamite)  instance_destroy();
        with (obj_ozzie_rock)      instance_destroy();
        with (obj_ozzie_minecart)  instance_destroy();
        if (variable_global_exists("input") && is_struct(global.input)) {
            global.input.clear_buffers();
        }

        // Coloca a Catslinger no estado DuelQTE encarando o oponente
        if (instance_exists(obj_player)) {
            var _p = instance_find(obj_player, 0);
            if (instance_exists(target) && target.x != _p.x) {
                _p.facing = sign(target.x - _p.x);
            }
            _p.fsm.change("DuelQTE", true);
        }

        return true;
    };

    /// Cancela o duelo (ex.: ao reiniciar a room com R).
    static cancel = function() {
        phase               = DuelPhase.INACTIVE;
        outcome             = DuelOutcome.NONE;
        target              = noone;
        on_win              = undefined;
        on_lose             = undefined;
        is_phase_transition = false;
        heal_pct_override   = -1;
        flash_alpha         = 0;
        letterbox_t         = 0;
    };

    static _finish_result = function(_outcome) {
        outcome     = _outcome;
        phase       = DuelPhase.RESULT;
        timer       = 0;
        flash_alpha = 1.0;

        if (instance_exists(obj_player)) {
            var _p = instance_find(obj_player, 0);
            if (_outcome == DuelOutcome.WIN) {
                _p.anim_play(spr_player_shoot_idle, false, true);
            } else {
                _p.anim_play(spr_player_hurt, false, true);
            }
        }
    };

    /// Atualiza a máquina de fases do Duelo QTE (chamar no Step do obj_game_controller).
    static update = function() {
        if (!is_active()) return;

        if (flash_alpha > 0) flash_alpha = max(0, flash_alpha - 0.08);
        letterbox_t = min(1, letterbox_t + 0.08);

        // Se o alvo sumiu externamente, aborta com segurança
        if (!instance_exists(target)) {
            _exit_duel_to_combat();
            return;
        }

        timer++;
        var _fire = global.input.pressed("fire");

        switch (phase) {
            case DuelPhase.INTRO:
                if (timer >= intro_duration) {
                    phase = DuelPhase.WAIT;
                    timer = 0;
                    global.input.clear_buffers();
                }
                break;

            case DuelPhase.WAIT:
                // Queimou a largada antes do sinal DRAW!
                if (_fire) {
                    global.input.consume("fire");
                    _finish_result(DuelOutcome.LOSE_EARLY);
                    break;
                }
                if (timer >= wait_duration) {
                    phase           = DuelPhase.DRAW;
                    timer           = 0;
                    reaction_frames = 0;
                    flash_alpha     = 0.40; // Flash sutil atrás do banner DRAW! (não ofusca a leitura)
                }
                break;

            case DuelPhase.DRAW:
                reaction_frames++;
                if (_fire) {
                    global.input.consume("fire");
                    var _fps = max(1, global.cfg.meta.target_fps);
                    reaction_ms = round((reaction_frames / _fps) * 1000);
                    _finish_result(DuelOutcome.WIN);
                } else if (reaction_frames >= cpu_reaction_frames) {
                    _finish_result(DuelOutcome.LOSE_SLOW);
                }
                break;

            case DuelPhase.RESULT:
                if (timer >= result_duration) {
                    var _res_target  = target;
                    var _res_outcome = outcome;
                    var _cb_win      = on_win;
                    var _cb_lose     = on_lose;
                    var _max_hp      = target_max_hp;
                    var _heal_ov     = heal_pct_override;

                    _exit_duel_to_combat();

                    if (instance_exists(_res_target)) {
                        if (_res_outcome == DuelOutcome.WIN) {
                            if (is_callable(_cb_win)) _cb_win(_res_target);
                        } else {
                            var _pct = (_heal_ov > 0) ? _heal_ov : global.cfg.duel_qte.boss_heal_pct_on_fail;
                            if (_pct > 1) _pct *= 0.01; // Aceita 0.35 ou 35 no JSON
                            var _heal = max(1, ceil(_max_hp * clamp(_pct, 0.05, 1.0)));
                            if (is_callable(_cb_lose)) _cb_lose(_res_target, _heal);
                        }
                    }
                }
                break;
        }
    };

    static _exit_duel_to_combat = function() {
        phase               = DuelPhase.INACTIVE;
        outcome             = DuelOutcome.NONE;
        target              = noone;
        on_win              = undefined;
        on_lose             = undefined;
        is_phase_transition = false;
        heal_pct_override   = -1;
        flash_alpha         = 0;
        letterbox_t         = 0;

        if (instance_exists(obj_player)) {
            var _p = instance_find(obj_player, 0);
            if (_p.fsm.is_in("DuelQTE")) {
                _p.fsm.change(_p.on_ground ? "Idle" : "Fall");
            }
        }
    };

    /// Renderiza o cinematográfico de Duelo na camada GUI (480x270).
    static draw_gui = function(_vw, _vh) {
        if (!is_active()) return;

        var _prev_c  = draw_get_color();
        var _prev_a  = draw_get_alpha();
        var _prev_ha = draw_get_halign();
        var _prev_va = draw_get_valign();

        // 1. Vinheta escura de tensão
        draw_set_color(c_black);
        draw_set_alpha(0.45 * letterbox_t);
        draw_rectangle(0, 0, _vw, _vh, false);

        // 2. Barras letterbox superior e inferior
        var _bar_h = round(42 * letterbox_t);
        draw_set_alpha(0.95);
        draw_rectangle(0, 0, _vw, _bar_h, false);
        draw_rectangle(0, _vh - _bar_h, _vw, _vh, false);

        // 3. Faixa dramática de close nos olhos (Catslinger vs Oponente)
        if (letterbox_t >= 0.7) {
            var _strip_y = 54;
            var _strip_h = 34;

            // Painel esquerdo: olhos da Catslinger (dourado/âmbar sob a aba do chapéu)
            draw_set_alpha(0.9);
            draw_set_color(make_color_rgb(38, 22, 18));
            draw_rectangle(16, _strip_y, _vw * 0.5 - 10, _strip_y + _strip_h, false);
            draw_set_color(make_color_rgb(92, 54, 34));
            draw_rectangle(16, _strip_y, _vw * 0.5 - 10, _strip_y + 10, false);
            draw_set_color(make_color_rgb(255, 206, 64));
            draw_rectangle(128, _strip_y + 15, 168, _strip_y + 24, false);
            draw_set_color(c_black);
            draw_rectangle(148, _strip_y + 15, 154, _strip_y + 24, false);
            draw_set_color(c_white);
            draw_rectangle(144, _strip_y + 17, 147, _strip_y + 19, false);

            // Painel direito: olhar do oponente
            draw_set_color(make_color_rgb(28, 18, 24));
            draw_rectangle(_vw * 0.5 + 10, _strip_y, _vw - 16, _strip_y + _strip_h, false);
            draw_set_color(opponent_eye_color);
            draw_rectangle(_vw - 168, _strip_y + 15, _vw - 128, _strip_y + 24, false);
            draw_set_color(c_white);
            draw_rectangle(_vw - 152, _strip_y + 18, _vw - 144, _strip_y + 21, false);

            // Molduras douradas dos painéis de close
            draw_set_alpha(1);
            draw_set_color(make_color_rgb(230, 178, 66));
            draw_rectangle(16, _strip_y, _vw * 0.5 - 10, _strip_y + _strip_h, true);
            draw_rectangle(_vw * 0.5 + 10, _strip_y, _vw - 16, _strip_y + _strip_h, true);
        }

        // 4. Flash branco (desenhado ANTES do banner DRAW! para nunca cobrir o texto)
        if (flash_alpha > 0) {
            draw_set_color(c_white);
            draw_set_alpha(flash_alpha);
            draw_rectangle(0, 0, _vw, _vh, false);
        }

        // 5. Prompt central conforme a fase
        draw_set_alpha(1);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);

        var _cx     = _vw * 0.5;
        var _cy     = _vh * 0.5 + 24;
        var _btn    = (global.input.last_device == "gamepad") ? "[X / RT]" : "[X]";
        var _fps    = max(1, global.cfg.meta.target_fps);
        var _cpu_ms = round((cpu_reaction_frames / _fps) * 1000);

        if (phase == DuelPhase.INTRO) {
            draw_set_color(make_color_rgb(255, 214, 92));
            draw_text(_cx, 21, "HIGH NOON SHOWDOWN");
            draw_set_color(c_ltgray);
            draw_text(_cx, _vh - 21, "HOLD YOUR NERVE...");
        } else if (phase == DuelPhase.WAIT) {
            draw_set_color(make_color_rgb(255, 214, 92));
            draw_text(_cx, 21, "STEADY...");
            draw_set_color(c_white);
            draw_text(_cx, _vh - 21, "WAIT FOR DRAW!  (DON'T PRESS " + _btn + " EARLY)");
        } else if (phase == DuelPhase.DRAW) {
            var _box_w = 164;
            var _box_h = 40;
            draw_set_color(make_color_rgb(210, 36, 36));
            draw_rectangle(_cx - _box_w * 0.5, _cy - _box_h * 0.5, _cx + _box_w * 0.5, _cy + _box_h * 0.5, false);
            draw_set_color(make_color_rgb(255, 232, 92));
            draw_rectangle(_cx - _box_w * 0.5, _cy - _box_h * 0.5, _cx + _box_w * 0.5, _cy + _box_h * 0.5, true);

            draw_set_color(c_white);
            draw_text(_cx, _cy - 7, "DRAW!");
            draw_set_color(make_color_rgb(255, 232, 92));
            draw_text(_cx, _cy + 8, "PRESS " + _btn + " NOW!");

            var _rem_pct = clamp(1 - (reaction_frames / max(1, cpu_reaction_frames)), 0, 1);
            var _bw = 160;
            draw_set_color(c_dkgray);
            draw_rectangle(_cx - _bw * 0.5, _vh - 26, _cx + _bw * 0.5, _vh - 18, false);
            draw_set_color(make_color_rgb(255, 208, 64));
            if (_rem_pct > 0) {
                draw_rectangle(_cx - _bw * 0.5 + 1, _vh - 25, _cx - _bw * 0.5 + 1 + round((_bw - 2) * _rem_pct), _vh - 19, false);
            }
        } else if (phase == DuelPhase.RESULT) {
            if (outcome == DuelOutcome.WIN) {
                draw_set_color(make_color_rgb(120, 255, 140));
                draw_text(_cx, 21, "QUICK DRAW VICTORY!");
                draw_set_color(c_white);
                draw_text(_cx, _cy, "YOU: " + string(reaction_ms) + " ms  |  CPU: " + string(_cpu_ms) + " ms");
            } else if (outcome == DuelOutcome.LOSE_EARLY) {
                draw_set_color(make_color_rgb(255, 96, 96));
                draw_text(_cx, 21, "FOUL! TOO EARLY!");
                draw_set_color(c_white);
                draw_text(_cx, _cy, "TARGET RECOVERED HP!");
            } else {
                draw_set_color(make_color_rgb(255, 96, 96));
                draw_text(_cx, 21, "TOO SLOW! OUTDRAWN!");
                draw_set_color(c_white);
                draw_text(_cx, _cy, "CPU LIMIT: " + string(_cpu_ms) + " ms  |  TARGET HEALED");
            }
        }

        draw_set_color(_prev_c);
        draw_set_alpha(_prev_a);
        draw_set_halign(_prev_ha);
        draw_set_valign(_prev_va);
    };
}
