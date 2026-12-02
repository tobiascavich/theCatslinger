/// @description State Machine genérica baseada em Structs/Constructors.
///
/// Uso:
///   fsm = new StateMachine(id);
///   fsm.add("Idle", new PlayerStateIdle()).add("Run", new PlayerStateRun());
///   fsm.change("Idle");
///   fsm.step(); // no Step Event
///
/// Desacoplada de herança entre scripts: cada domínio (Player, Enemy, Boss, DuelQTE)
/// define sua própria base no seu script. Hooks opcionais: enter(owner), step(owner),
/// leave(owner) — garantidos uma única vez em add() (zero checagens no Step).
/// Obs.: "exit" é palavra reservada em GML — o hook de saída se chama "leave".

function StateMachine(_owner) constructor {
    owner         = _owner;
    states        = {};
    current_state = undefined;
    current_name  = "";
    previous_name = "";
    time_in_state = 0; // Frames desde a última troca (substitui timers locais)

    static _noop = function(_owner) {};

    /// Verifica se _key existe no struct ou na sua cadeia de statics (herança).
    static _has_member = function(_struct, _key) {
        var _cur = _struct;
        while (is_struct(_cur)) {
            if (struct_exists(_cur, _key)) return true;
            var _parent = static_get(_cur);
            if (_parent == _cur) break;
            _cur = _parent;
        }
        return false;
    };

    /// @param {String} _name
    /// @param {Struct} _state
    static add = function(_name, _state) {
        if (!is_struct(_state)) {
            show_debug_message("FSM ERRO: '" + _name + "' não é um struct.");
            return self;
        }
        if (!_has_member(_state, "enter")) _state.enter = _noop;
        if (!_has_member(_state, "step"))  _state.step  = _noop;
        if (!_has_member(_state, "leave")) _state.leave = _noop;

        _state.name     = _name;
        states[$ _name] = _state;
        return self;
    };

    /// @param {String} _name
    /// @param {Bool} _force  Reentra no estado mesmo se já estiver nele (ex.: wall jump encadeado)
    /// @returns {Bool} true se a troca ocorreu
    static change = function(_name, _force = false) {
        var _next = states[$ _name];
        if (is_undefined(_next)) {
            show_debug_message("FSM ERRO: Estado inexistente -> " + _name);
            return false;
        }
        if (!_force && _next == current_state) return false;

        if (!is_undefined(current_state)) current_state.leave(owner);

        previous_name = current_name;
        current_name  = _name;
        current_state = _next;
        time_in_state = 0;

        _next.enter(owner);
        return true;
    };

    static step = function() {
        if (is_undefined(current_state)) return;
        time_in_state++;
        current_state.step(owner);
    };

    /// @param {String} _name
    static is_in = function(_name) {
        return current_name == _name;
    };
}
