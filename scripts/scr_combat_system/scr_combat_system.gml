/// @description Sistema de Combate desacoplado da máscara física (Hitbox / Hurtbox).
///
/// Princípio arquitetural:
///   A máscara física (mask_index) cuida APENAS de colisão de terreno via move_and_collide.
///   Detecção de dano usa exclusivamente structs Hurtbox (vulnerável) e Hitbox (ofensivo),
///   gerenciados pelo CombatManager (global.combat) em coordenadas de mundo AABB.
///
/// Fluxo no frame:
///   1. Begin Step (obj_game_controller): global.input.update()
///   2. Step (entidades):                 FSM + movimento + move_and_collide
///   3. End Step (obj_game_controller):   global.combat.update() -> resolve colisões de dano
///   4. Draw End (obj_game_controller):   global.combat.debug_draw() quando F3 está ativo

enum CombatTeam {
    PLAYER,
    ENEMY,
    NEUTRAL
}

function combat_init() {
    if (!variable_global_exists("combat") || !is_struct(global.combat)) {
        global.combat = new CombatManager();
    }
    return global.combat;
}

// =============================================================================
// HURTBOX — área vulnerável de uma entidade (desacoplada da máscara física)
// =============================================================================
/// @param {Id.Instance} _owner
/// @param {Real} _team          CombatTeam.*
/// @param {Real} _off_x         Deslocamento X do centro relativo a owner.x (espelha por facing)
/// @param {Real} _off_y         Deslocamento Y do centro relativo a owner.y
/// @param {Real} _w             Largura em pixels
/// @param {Real} _h             Altura em pixels
/// @param {Function} _on_hit    Callback function(_owner, _hitbox)
function Hurtbox(_owner, _team, _off_x, _off_y, _w, _h, _on_hit) constructor {
    owner        = _owner;
    team         = _team;
    off_x        = _off_x;
    off_y        = _off_y;
    w            = _w;
    h            = _h;
    on_hit       = _on_hit;

    active       = true;
    removed      = false;
    invuln_timer = 0;

    // Coordenadas de mundo atualizadas in-place (zero alocação por frame)
    x1 = 0;
    y1 = 0;
    x2 = 0;
    y2 = 0;

    static update_bounds = function() {
        var _dir = variable_instance_exists(owner, "facing") ? owner.facing : 1;
        var _cx  = owner.x + off_x * _dir;
        var _cy  = owner.y + off_y;
        x1 = _cx - w * 0.5;
        y1 = _cy - h * 0.5;
        x2 = _cx + w * 0.5;
        y2 = _cy + h * 0.5;
    };

    static is_invulnerable = function() {
        return invuln_timer > 0;
    };

    static can_receive = function(_hitbox) {
        return active && invuln_timer <= 0 && team != _hitbox.team;
    };
}

// =============================================================================
// HITBOX — área ofensiva (contato de inimigo, ataque melee, projétil, etc.)
// =============================================================================
/// @param {Id.Instance} _owner
/// @param {Real} _team          CombatTeam.*
/// @param {Real} _off_x         Deslocamento X do centro relativo a owner.x (espelha por facing)
/// @param {Real} _off_y         Deslocamento Y do centro relativo a owner.y
/// @param {Real} _w             Largura em pixels
/// @param {Real} _h             Altura em pixels
/// @param {Real} _damage        Dano aplicado
/// @param {Real} _kb_x          Multiplicador/impulso horizontal sugerido (0 = usa padrão do alvo)
/// @param {Real} _kb_y          Impulso vertical sugerido (0 = usa padrão do alvo)
/// @param {Bool} _single_hit    true para ataques únicos (melee/projétil); false para contato contínuo
/// @param {Function} _on_confirm Callback opcional function(_owner, _hurtbox) quando acertar
function Hitbox(_owner, _team, _off_x, _off_y, _w, _h, _damage, _kb_x = 0, _kb_y = 0, _single_hit = false, _on_confirm = undefined) constructor {
    owner      = _owner;
    team       = _team;
    off_x      = _off_x;
    off_y      = _off_y;
    w          = _w;
    h          = _h;
    damage     = _damage;
    kb_x       = _kb_x;
    kb_y       = _kb_y;
    single_hit = _single_hit;
    on_confirm = _on_confirm;

    active     = true;
    removed    = false;
    hit_list   = [];

    x1 = 0;
    y1 = 0;
    x2 = 0;
    y2 = 0;

    static update_bounds = function() {
        var _dir = variable_instance_exists(owner, "facing") ? owner.facing : 1;
        var _cx  = owner.x + off_x * _dir;
        var _cy  = owner.y + off_y;
        x1 = _cx - w * 0.5;
        y1 = _cy - h * 0.5;
        x2 = _cx + w * 0.5;
        y2 = _cy + h * 0.5;
    };

    static has_hit = function(_hurtbox) {
        var _n = array_length(hit_list);
        for (var _i = 0; _i < _n; _i++) {
            if (hit_list[_i] == _hurtbox) return true;
        }
        return false;
    };

    static mark_hit = function(_hurtbox) {
        array_push(hit_list, _hurtbox);
    };

    static reset_hits = function() {
        array_resize(hit_list, 0);
    };
}

// =============================================================================
// COMBAT MANAGER — gerencia registro, i-frames, interseção AABB e debug visual
// =============================================================================
function CombatManager() constructor {
    hurtboxes   = [];
    hitboxes    = [];
    is_updating = false;

    static register_hurtbox = function(_hb) {
        _hb.removed = false;
        array_push(hurtboxes, _hb);
        return _hb;
    };

    static unregister_hurtbox = function(_hb) {
        if (!is_struct(_hb)) return;
        _hb.active  = false;
        _hb.removed = true;
        if (is_updating) return; // Remoção adiada para o fim do update()

        var _n = array_length(hurtboxes);
        for (var _i = _n - 1; _i >= 0; _i--) {
            if (hurtboxes[_i] == _hb) {
                array_delete(hurtboxes, _i, 1);
                return;
            }
        }
    };

    static register_hitbox = function(_hb) {
        _hb.removed = false;
        array_push(hitboxes, _hb);
        return _hb;
    };

    static unregister_hitbox = function(_hb) {
        if (!is_struct(_hb)) return;
        _hb.active  = false;
        _hb.removed = true;
        if (is_updating) return; // Remoção adiada para o fim do update()

        var _n = array_length(hitboxes);
        for (var _i = _n - 1; _i >= 0; _i--) {
            if (hitboxes[_i] == _hb) {
                array_delete(hitboxes, _i, 1);
                return;
            }
        }
    };

    static _compact = function() {
        for (var _i = array_length(hurtboxes) - 1; _i >= 0; _i--) {
            var _hurt = hurtboxes[_i];
            if (_hurt.removed || !instance_exists(_hurt.owner)) {
                array_delete(hurtboxes, _i, 1);
            }
        }
        for (var _j = array_length(hitboxes) - 1; _j >= 0; _j--) {
            var _hit = hitboxes[_j];
            if (_hit.removed || !instance_exists(_hit.owner)) {
                array_delete(hitboxes, _j, 1);
            }
        }
    };

    /// Atualiza timers de invulnerabilidade, bounds AABB e resolve colisões Hitbox x Hurtbox.
    static update = function() {
        // 1. Limpa hurtboxes órfãs/removidas, decrementa i-frames e atualiza bounds
        for (var _i = array_length(hurtboxes) - 1; _i >= 0; _i--) {
            var _hurt = hurtboxes[_i];
            if (_hurt.removed || !instance_exists(_hurt.owner)) {
                array_delete(hurtboxes, _i, 1);
                continue;
            }
            if (_hurt.invuln_timer > 0) _hurt.invuln_timer--;
            if (_hurt.active) _hurt.update_bounds();
        }

        // 2. Limpa hitboxes órfãs/removidas e atualiza bounds
        for (var _j = array_length(hitboxes) - 1; _j >= 0; _j--) {
            var _hit = hitboxes[_j];
            if (_hit.removed || !instance_exists(_hit.owner)) {
                array_delete(hitboxes, _j, 1);
                continue;
            }
            if (_hit.active) _hit.update_bounds();
        }

        // 3. Testa interseção AABB com remoção adiada (evita mutação do array durante callbacks)
        is_updating = true;
        var _hit_count  = array_length(hitboxes);
        var _hurt_count = array_length(hurtboxes);

        for (var _j = 0; _j < _hit_count; _j++) {
            var _hit = hitboxes[_j];
            if (_hit.removed || !_hit.active || !instance_exists(_hit.owner)) continue;

            for (var _i = 0; _i < _hurt_count; _i++) {
                var _hurt = hurtboxes[_i];
                if (_hurt.removed || !instance_exists(_hurt.owner)) continue;
                if (!_hurt.can_receive(_hit)) continue;
                if (_hit.single_hit && _hit.has_hit(_hurt)) continue;

                // Interseção AABB pura (sem envolver mask_index de terreno)
                if (_hit.x1 < _hurt.x2 && _hit.x2 > _hurt.x1 &&
                    _hit.y1 < _hurt.y2 && _hit.y2 > _hurt.y1) {

                    if (_hit.single_hit) _hit.mark_hit(_hurt);
                    if (is_callable(_hurt.on_hit))    _hurt.on_hit(_hurt.owner, _hit);
                    if (is_callable(_hit.on_confirm)) _hit.on_confirm(_hit.owner, _hurt);

                    // Caso on_confirm tenha desativado/destruído a hitbox (ex.: projétil)
                    if (_hit.removed || !_hit.active || !instance_exists(_hit.owner)) break;
                }
            }
        }

        is_updating = false;
        _compact();
    };

    /// Overlay de debug (F3): Verde = Máscara Física | Ciano/Amarelo = Hurtbox | Vermelho = Hitbox.
    static debug_draw = function() {
        var _prev_color = draw_get_color();
        var _prev_alpha = draw_get_alpha();

        // 1. Máscara física (terreno) dos donos de hurtboxes — verde
        draw_set_alpha(0.75);
        draw_set_color(c_lime);
        var _hn = array_length(hurtboxes);
        for (var _i = 0; _i < _hn; _i++) {
            var _o = hurtboxes[_i].owner;
            if (!instance_exists(_o)) continue;
            draw_rectangle(_o.bbox_left, _o.bbox_top, _o.bbox_right, _o.bbox_bottom, true);
        }

        // 2. Hurtboxes — ciano (amarelo durante i-frames)
        for (var _i = 0; _i < _hn; _i++) {
            var _h = hurtboxes[_i];
            if (!_h.active || !instance_exists(_h.owner)) continue;
            var _col = _h.is_invulnerable() ? c_yellow : c_aqua;
            draw_set_color(_col);
            draw_set_alpha(0.18);
            draw_rectangle(_h.x1, _h.y1, _h.x2 - 1, _h.y2 - 1, false);
            draw_set_alpha(0.95);
            draw_rectangle(_h.x1, _h.y1, _h.x2 - 1, _h.y2 - 1, true);
        }

        // 3. Hitboxes — vermelho
        var _kn = array_length(hitboxes);
        for (var _j = 0; _j < _kn; _j++) {
            var _k = hitboxes[_j];
            if (!_k.active || !instance_exists(_k.owner)) continue;
            draw_set_color(c_red);
            draw_set_alpha(0.22);
            draw_rectangle(_k.x1, _k.y1, _k.x2 - 1, _k.y2 - 1, false);
            draw_set_alpha(0.95);
            draw_rectangle(_k.x1, _k.y1, _k.x2 - 1, _k.y2 - 1, true);
        }

        draw_set_color(_prev_color);
        draw_set_alpha(_prev_alpha);
    };
}
