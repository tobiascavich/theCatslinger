// --- Boss 01: Ozzie "Stinky" O'Possum (03_Enemies/Boss_Ozzie/Objects) --------
// Combate em 2 Atos (100%->50% Mina | Playing Possum | 50%->0% Subnível Egípcio).
if (!variable_global_exists("cfg")) config_load();
combat_init();
duel_init();
weapons_init();

cfg = global.cfg.bosses.ozzie;

// --- Terreno (Tilemap Tiles_Solid) -------------------------------------------
var _layer = layer_get_id("Tiles_Solid");
tilemap_id = (_layer != -1) ? layer_tilemap_get_id(_layer) : -1;
solids     = (tilemap_id != -1) ? [tilemap_id] : [];

// --- Dimensões & Limites dos 2 Atos (rm_test_boss: 480x544) ------------------
arena_left       = 16;
arena_right      = 464;
act1_ceiling_y   = 24;
act2_ceiling_y   = 294;
lever_x          = 240;
lever_y          = 480;
lever_state      = -1; // -1 inclinado esquerda | +1 direita

// 4 saídas de túneis (2 horizontais + 2 diagonais cruzando o centro da arena)
// Todas garantem cobertura sobre o piso escalonado (y=480 e y=496) sem pontos seguros no chão.
tunnel_routes = [
    { sx: 16,  sy: 482, ex: 464, ey: 482, label: "L-LOW"   },
    { sx: 464, sy: 482, ex: 16,  ey: 482, label: "R-LOW"   },
    { sx: 16,  sy: 468, ex: 464, ey: 488, label: "L-CROSS" },
    { sx: 464, sy: 468, ex: 16,  ey: 488, label: "R-CROSS" }
];

// Controle de câmera lido por obj_game_controller/Step_2.gml
cam_lock_min_y = 0;
cam_lock_max_y = 0;
floor_broken   = false;
floor_debris   = [];

// --- Física & Posição --------------------------------------------------------
mask_index = spr_boss_ozzie_mask;
hsp        = 0;
vsp        = 0;
x_rem      = 0;
y_rem      = 0;
facing     = -1;
on_ground  = false;
hanging    = false;
x          = round(x);
y          = round(y);

// --- Vida, Fases & Estado da IA ----------------------------------------------
boss_name           = cfg.name;
max_hp              = cfg.max_hp;
hp                  = max_hp;
phase               = 1;
phase2_hp           = ceil(max_hp * cfg.phase2_hp_pct);
minecart_used       = false;
last_attack         = "";
last_minecart_route = -1;

hit_flash           = 0;
heal_flash          = 0;
visual_pose         = "taunt";
fake_victory_banner = 0;
eye_glint_t         = 0;

// Variáveis auxiliares dos estados da FSM
state_duration         = 40;
sub_phase              = 0;
sub_timer              = 0;
shots_total            = 2;
shots_fired            = 0;
leap_start_x           = x;
leap_start_y           = y;
leap_target_x          = x;
track_y                = act1_ceiling_y;
plant_targets          = [];
plant_index            = 0;
plant_pause            = 0;
retreat_x              = 416;
tunnel_telegraph_id    = -1;
tunnel_telegraph_timer = 0;
tunnel_telegraph_max   = 42;

// --- Helpers de IA e Arena ---------------------------------------------------
face_player = function() {
    if (!instance_exists(obj_player)) return;
    var _p = instance_find(obj_player, 0);
    if (_p.x != x) facing = sign(_p.x - x);
};

is_cornered_facing_wall = function() {
    var _m = cfg.corner_margin_px;
    if (facing < 0 && (x - arena_left) < _m) return true;
    if (facing > 0 && (arena_right - x) < _m) return true;
    return false;
};

get_ceiling_track_y = function() {
    return (phase == 2 || floor_broken) ? act2_ceiling_y : act1_ceiling_y;
};

try_step_hop = function() {
    if (!on_ground || hsp == 0) return;
    var _dir = sign(hsp);
    // Pequeno salto para subir degraus de 1 tile (16px) do piso irregular na Fase 2
    if (place_meeting(x + _dir * 4, y, solids) && !place_meeting(x + _dir * 4, y - 18, solids)) {
        vsp = -4.3;
    }
};

/// Sorteia posições X no trilho garantindo 1 vão seguro >= _safe_gap px (Regra de Coluna Segura).
generate_ceiling_spots = function(_count, _safe_gap) {
    var _min_x     = arena_left + 28;
    var _max_x     = arena_right - 28;
    var _safe_x    = irandom_range(arena_left + 76, arena_right - 76);
    var _safe_half = (_safe_gap * 0.5) + 14; // +14px cobre metade da largura da pedra de 18px
    var _min_sep   = 44;

    var _spots = [];
    var _tries = 0;
    while (array_length(_spots) < _count && _tries < 140) {
        _tries++;
        var _cx = irandom_range(_min_x, _max_x);
        if (abs(_cx - _safe_x) < _safe_half) continue;

        var _ok = true;
        for (var _i = 0; _i < array_length(_spots); _i++) {
            if (abs(_cx - _spots[_i]) < _min_sep) {
                _ok = false;
                break;
            }
        }
        if (_ok) array_push(_spots, _cx);
    }

    // Fallback determinístico fora do vão seguro caso o sorteio aleatório aperte
    var _fallback = [56, 128, 200, 280, 352, 424];
    for (var _f = 0; _f < array_length(_fallback) && array_length(_spots) < _count; _f++) {
        var _fx = _fallback[_f];
        if (abs(_fx - _safe_x) < _safe_half) continue;
        var _dup = false;
        for (var _k = 0; _k < array_length(_spots); _k++) {
            if (abs(_fx - _spots[_k]) < 36) { _dup = true; break; }
        }
        if (!_dup) array_push(_spots, _fx);
    }

    // Embaralha a ordem de plantio para exigir leitura e memorização da sequência
    for (var _s = array_length(_spots) - 1; _s > 0; _s--) {
        var _r   = irandom(_s);
        var _tmp = _spots[_s];
        _spots[_s] = _spots[_r];
        _spots[_r] = _tmp;
    }

    return _spots;
};

/// Explode o piso da Fase 1 (linhas 15 e 16 de Tiles_Solid) para abrir a queda ao Subnível Egípcio.
break_act1_floor = function() {
    if (floor_broken) return;
    floor_broken   = true;
    cam_lock_min_y = 0;
    cam_lock_max_y = 274;

    if (tilemap_id != -1) {
        for (var _c = 1; _c <= 28; _c++) {
            tilemap_set(tilemap_id, 0, _c, 15);
            tilemap_set(tilemap_id, 0, _c, 16);
        }
    }

    // Estilhaços de madeira e pedra da explosão do piso
    for (var _d = 0; _d < 28; _d++) {
        array_push(floor_debris, {
            px:   24 + _d * 16 + irandom_range(-4, 4),
            py:   246 + irandom_range(-6, 8),
            vx:   random_range(-2.2, 2.2),
            vy:   random_range(-5.2, -1.2),
            sz:   irandom_range(4, 9),
            life: irandom_range(34, 56),
            col:  (_d mod 3 == 0) ? make_color_rgb(166, 120, 68) : make_color_rgb(122, 108, 96)
        });
    }

    if (instance_exists(obj_game_controller)) {
        instance_find(obj_game_controller, 0).screen_shake(24, 5);
    }
};

// --- Callbacks de Duelo QTE e Dano -------------------------------------------
on_phase1_duel_win = function(_self) {
    if (!instance_exists(_self)) return;
    // Jogador venceu o duelo intermediário -> inicia a farsa "Fingindo de Morto"
    _self.sub_phase = 2;
    _self.sub_timer = 0;
};

on_phase1_duel_lose = function(_self, _heal_amount) {
    if (!instance_exists(_self)) return;
    // Derrota no duelo intermediário: recupera +25% do HP máximo (50% -> 75%) e retoma Fase 1
    _self.hp                    = min(_self.max_hp, _self.hp + _heal_amount);
    _self.heal_flash            = 20;
    _self.hurtbox.active        = true;
    _self.contact_hitbox.active = true;
    _self.fsm.change("Idle", true);
};

on_final_duel_win = function(_self) {
    if (variable_global_exists("weapons") && is_struct(global.weapons)) {
        global.weapons.unlock_ranged(_self.cfg.reward_weapon_id, true);
    }
    if (instance_exists(obj_game_controller)) {
        instance_find(obj_game_controller, 0).screen_shake(16, 4);
    }
    if (instance_exists(_self)) {
        instance_destroy(_self);
    }
};

on_final_duel_lose = function(_self, _heal_amount) {
    if (!instance_exists(_self)) return;
    _self.hp                    = min(_self.max_hp, _heal_amount);
    _self.heal_flash            = 20;
    _self.hurtbox.active        = true;
    _self.contact_hitbox.active = true;
    _self.fsm.change("Idle", true);
};

on_hurt = function(_self, _hitbox) {
    _self.hp        = max(0, _self.hp - _hitbox.damage);
    _self.hit_flash = 7;
    _self.hurtbox.invuln_timer = _self.cfg.hurt_invuln_frames;

    if (_self.phase == 1 && _self.hp <= _self.phase2_hp) {
        // Trava em 50% HP e dispara a transição Playing Possum
        _self.hp = _self.phase2_hp;
        _self.fsm.change("PlayingPossum", true);
        return;
    }

    if (_self.phase == 2 && _self.hp <= 0) {
        _self.hp = 0;
        _self.fsm.change("Defeated", true);
    }
};

// Hurtbox e Hitbox de contato separadas da máscara física (padrão Wild Bunch ~54px)
hurtbox = global.combat.register_hurtbox(
    new Hurtbox(id, CombatTeam.ENEMY, 0, -27, 26, 50, on_hurt)
);
contact_hitbox = global.combat.register_hitbox(
    new Hitbox(id, CombatTeam.ENEMY, 0, -26, 20, 44, cfg.contact_damage, 0, 0, false)
);

// --- FSM do Ozzie ------------------------------------------------------------
fsm = new StateMachine(id);
fsm.add("Intro",         new OzzieStateIntro())
   .add("Idle",          new OzzieStateIdle())
   .add("TurnTelegraph", new OzzieStateTurnTelegraph())
   .add("ShortFuse",     new OzzieStateShortFuse())
   .add("CeilingTrack",  new OzzieStateCeilingTrack())
   .add("MinecartLever", new OzzieStateMinecartLever())
   .add("PlayingPossum", new OzzieStatePlayingPossum())
   .add("Defeated",      new OzzieStateDefeated());

fsm.change("Intro");
