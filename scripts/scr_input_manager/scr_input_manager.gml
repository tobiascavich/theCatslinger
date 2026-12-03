/// @description Gerenciador centralizado de inputs (Teclado + Gamepad) com Input Buffering.
///
/// Uso:
///   input_init();            // Garante global.input (Create do obj_game_controller)
///   global.input.update();   // 1x por frame no Begin Step do obj_game_controller
///
/// Leitura (ex.: obj_player):
///   global.input.move_x                // -1 | 0 | 1
///   global.input.move_y                // -1 | 0 | 1
///   global.input.held("jump")          // Segurado neste frame
///   global.input.pressed("jump")       // Pressionado exatamente neste frame
///   global.input.released("jump")      // Solto exatamente neste frame
///   global.input.buffered("jump")      // Pressionado há <= input_buffer_frames
///   global.input.consume("jump")       // Consome o buffer ao executar a ação

function input_init() {
    if (!variable_global_exists("input") || !is_struct(global.input)) {
        global.input = new InputManager();
    }
    return global.input;
}

function InputManager() constructor {
    // --- Eixos direcionais normalizados (-1, 0, 1) ---------------------------
    move_x = 0;
    move_y = 0;

    // --- Estado do Gamepad (hot-plug automático) -----------------------------
    gamepad_slot = -1;
    deadzone     = 0.25;
    last_device  = "keyboard"; // "keyboard" | "gamepad"

    // --- Ações registradas (sem alocação de arrays no loop de update) --------
    actions      = {};
    action_names = [];

    static _register = function(_name, _keys, _gp_buttons) {
        actions[$ _name] = {
            keys:       _keys,
            gp_buttons: _gp_buttons,
            held:       false,
            pressed:    false,
            released:   false,
            buffer:     0
        };
        array_push(action_names, _name);
    };

    // Bindings padrão: Movimentação (Checkpoint 1) + Combate/Sistema preparados
    _register("jump",        [ord("J"), vk_space, ord("Z")],  [gp_face1]);
    _register("dash",        [ord("K"), vk_shift, ord("C")],  [gp_shoulderrb, gp_shoulderlb, gp_face2]);
    _register("fire",        [ord("U"), ord("X")],            [gp_face3, gp_shoulderr]);
    _register("melee",       [ord("I"), ord("V")],            [gp_face4]);
    _register("weapon_next", [ord("E"), ord("Q")],            [gp_shoulderl]);
    _register("pause",       [vk_escape, vk_enter],           [gp_start]);

    // --- Helpers internos ----------------------------------------------------
    static _get_buffer_frames = function() {
        if (variable_global_exists("cfg") && is_struct(global.cfg)) {
            return max(1, global.cfg.player.input_buffer_frames);
        }
        return 6;
    };

    static _refresh_gamepad = function() {
        if (gamepad_slot != -1 && gamepad_is_connected(gamepad_slot)) return;

        gamepad_slot = -1;
        var _count = gamepad_get_device_count();
        for (var _i = 0; _i < _count; _i++) {
            if (gamepad_is_connected(_i)) {
                gamepad_slot = _i;
                gamepad_set_axis_deadzone(_i, deadzone);
                break;
            }
        }
    };

    static _check_keys = function(_keys) {
        var _n = array_length(_keys);
        for (var _i = 0; _i < _n; _i++) {
            if (keyboard_check(_keys[_i])) return true;
        }
        return false;
    };

    static _check_gp_buttons = function(_buttons) {
        if (gamepad_slot == -1) return false;
        var _n = array_length(_buttons);
        for (var _i = 0; _i < _n; _i++) {
            if (gamepad_button_check(gamepad_slot, _buttons[_i])) return true;
        }
        return false;
    };

    // --- Atualização por frame (chamar no Begin Step do obj_game_controller) -
    static update = function() {
        _refresh_gamepad();

        // 1. Eixos direcionais (Teclado: WASD ou Setas | Gamepad: D-Pad ou Analógico E)
        var _kb_r = keyboard_check(ord("D")) || keyboard_check(vk_right);
        var _kb_l = keyboard_check(ord("A")) || keyboard_check(vk_left);
        var _kb_d = keyboard_check(ord("S")) || keyboard_check(vk_down);
        var _kb_u = keyboard_check(ord("W")) || keyboard_check(vk_up);

        var _kb_x = _kb_r - _kb_l;
        var _kb_y = _kb_d - _kb_u;
        if (_kb_x != 0 || _kb_y != 0) last_device = "keyboard";

        var _gp_x = 0;
        var _gp_y = 0;
        if (gamepad_slot != -1) {
            var _ax_h = gamepad_axis_value(gamepad_slot, gp_axislh);
            var _ax_v = gamepad_axis_value(gamepad_slot, gp_axislv);

            var _gp_r = gamepad_button_check(gamepad_slot, gp_padr) || (_ax_h >  deadzone);
            var _gp_l = gamepad_button_check(gamepad_slot, gp_padl) || (_ax_h < -deadzone);
            var _gp_d = gamepad_button_check(gamepad_slot, gp_padd) || (_ax_v >  deadzone);
            var _gp_u = gamepad_button_check(gamepad_slot, gp_padu) || (_ax_v < -deadzone);

            _gp_x = _gp_r - _gp_l;
            _gp_y = _gp_d - _gp_u;
            if (_gp_x != 0 || _gp_y != 0) last_device = "gamepad";
        }

        move_x = clamp(_kb_x + _gp_x, -1, 1);
        move_y = clamp(_kb_y + _gp_y, -1, 1);

        // 2. Ações + Input Buffering
        var _buf_max = _get_buffer_frames();
        var _count   = array_length(action_names);

        for (var _i = 0; _i < _count; _i++) {
            var _a = actions[$ action_names[_i]];

            var _kb_held = _check_keys(_a.keys);
            var _gp_held = _check_gp_buttons(_a.gp_buttons);
            if (_kb_held) last_device = "keyboard";
            else if (_gp_held) last_device = "gamepad";

            var _now_held = _kb_held || _gp_held;

            _a.pressed  = (_now_held && !_a.held);
            _a.released = (!_now_held && _a.held);
            _a.held     = _now_held;

            if (_a.pressed) {
                _a.buffer = _buf_max;
            } else if (_a.buffer > 0) {
                _a.buffer--;
            }
        }
    };

    // --- API pública de consulta e consumo -----------------------------------
    static held = function(_name) {
        var _a = actions[$ _name];
        return is_struct(_a) ? _a.held : false;
    };

    static pressed = function(_name) {
        var _a = actions[$ _name];
        return is_struct(_a) ? _a.pressed : false;
    };

    static released = function(_name) {
        var _a = actions[$ _name];
        return is_struct(_a) ? _a.released : false;
    };

    static buffered = function(_name) {
        var _a = actions[$ _name];
        return is_struct(_a) ? (_a.buffer > 0) : false;
    };

    static buffer_time = function(_name) {
        var _a = actions[$ _name];
        return is_struct(_a) ? _a.buffer : 0;
    };

    /// Consome o buffer da ação após executá-la (evita duplo disparo no mesmo toque).
    static consume = function(_name) {
        var _a = actions[$ _name];
        if (is_struct(_a)) _a.buffer = 0;
    };

    /// Limpa todos os buffers pendentes (ex.: ao reiniciar room ou trocar de cena).
    static clear_buffers = function() {
        var _count = array_length(action_names);
        for (var _i = 0; _i < _count; _i++) {
            actions[$ action_names[_i]].buffer = 0;
        }
    };
}
