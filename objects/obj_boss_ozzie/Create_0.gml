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

// --- Dimensões & Limites (rm_test_boss: 960x544 = Antessala 0..480 + Arena 480..960) ---
arena_x0         = 480;
arena_left       = 496;
arena_right      = 944;
act1_ceiling_y   = 24;
act2_ceiling_y   = 294;
ceiling_holes    = [544, 632, 720, 808, 896]; // 5 buracos estruturais no teto do Ato 1 (88px entre centros)

// Porta metálica dupla estilo Mega Man X (cols 29..30 = x 464..495, rows 11..14 = y 176..239)
door_col          = 29;
door_x            = 464;
door_top_y        = 176;
door_bot_y        = 240;
door_phase        = 0;
door_timer        = 0;
door_open_t       = 0;
door_walk_start_x = 446;
fight_started     = false;

// Controle de câmera lido por obj_game_controller/Step_2.gml
cam_lock_min_x = 0;
cam_lock_max_x = 0;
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
chain_blast_used    = false;
last_attack         = "";
last_safe_third     = -1;

hit_flash           = 0;
heal_flash          = 0;
visual_pose         = "taunt";
fake_victory_banner = 0;
eye_glint_t         = 0;
dramatic_spin       = 0;
fall_landed         = false;

// Variáveis auxiliares dos estados da FSM
state_duration    = 40;
sub_phase         = 0;
sub_timer         = 0;
shots_total       = 2;
shots_fired       = 0;
leap_start_x      = x;
leap_start_y      = y;
track_y           = act1_ceiling_y;
hook_x            = 720;
hook_y            = act1_ceiling_y + 4;
swing_timer       = 0;
swing_angle       = 0;
throw_cd          = 0;
plant_targets     = [];
plant_index       = 0;
jump_bomb_targets = [];
jump_bomb_thrown  = false;
jump_drift_hsp    = 0;
chain_start_x     = 528;
chain_end_x       = 912;
chain_dir         = 1;
chain_spots       = [];
chain_drop_index  = 0;
chain_floor_y     = 480;
retreat_x         = 896;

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

get_ceiling_hook_x = function() {
    return round((arena_left + arena_right) * 0.5);
};

get_arena_floor_y = function() {
    return (phase == 2 || floor_broken) ? 480 : 240;
};

try_step_hop = function() {
    if (!on_ground || hsp == 0) return;
    var _dir = sign(hsp);
    if (place_meeting(x + _dir * 4, y, solids) && !place_meeting(x + _dir * 4, y - 18, solids)) {
        vsp = -4.3;
    }
};

/// Sorteia _count buracos distintos dentre os 5 buracos do teto (sempre deixa ao menos 1 coluna inteira livre).
pick_ceiling_holes = function(_count) {
    var _pool = [];
    for (var _i = 0; _i < array_length(ceiling_holes); _i++) {
        array_push(_pool, ceiling_holes[_i]);
    }
    // Embaralha Fisher-Yates
    for (var _s = array_length(_pool) - 1; _s > 0; _s--) {
        var _r   = irandom(_s);
        var _tmp = _pool[_s];
        _pool[_s] = _pool[_r];
        _pool[_r] = _tmp;
    }
    var _n   = clamp(_count, 1, max(1, array_length(_pool) - 1));
    var _out = [];
    for (var _k = 0; _k < _n; _k++) {
        array_push(_out, _pool[_k]);
    }
    return _out;
};

/// Poeira visual ao "cair duro" no chão durante a farsa Playing Possum.
spawn_thud_dust = function(_cx, _cy) {
    for (var _i = 0; _i < 12; _i++) {
        var _side = (_i mod 2 == 0) ? -1 : 1;
        array_push(floor_debris, {
            px:   _cx + irandom_range(-16, 16),
            py:   _cy - irandom_range(2, 6),
            vx:   _side * random_range(0.8, 2.4),
            vy:   random_range(-2.2, -0.6),
            sz:   irandom_range(3, 6),
            life: irandom_range(16, 28),
            col:  make_color_rgb(186, 174, 156)
        });
    }
};

/// Abre ou sela a porta metálica dupla do chefão em Tiles_Solid (cols 29..30, rows 11..14).
set_boss_door_solid = function(_is_solid) {
    if (tilemap_id == -1) return;
    var _tile = _is_solid ? 2 : 0;
    for (var _r = 11; _r <= 14; _r++) {
        tilemap_set(tilemap_id, _tile, door_col,     _r);
        tilemap_set(tilemap_id, _tile, door_col + 1, _r);
    }
};

/// Explode o piso da Fase 1 (cols 31..58, linhas 15 e 16 de Tiles_Solid) para abrir a queda ao Subnível Egípcio.
break_act1_floor = function() {
    if (floor_broken) return;
    floor_broken   = true;
    cam_lock_min_y = 0;
    cam_lock_max_y = 274;

    if (tilemap_id != -1) {
        for (var _c = 31; _c <= 58; _c++) {
            tilemap_set(tilemap_id, 0, _c, 15);
            tilemap_set(tilemap_id, 0, _c, 16);
        }
    }

    for (var _d = 0; _d < 28; _d++) {
        array_push(floor_debris, {
            px:   arena_left + 8 + _d * 16 + irandom_range(-4, 4),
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
    // Jogador venceu o duelo intermediário -> queda teatral girando em slow-mo antes de "cair duro"
    var _pp             = _self.cfg.playing_possum;
    _self.sub_phase     = 4;
    _self.sub_timer     = 0;
    _self.fall_landed   = false;
    _self.vsp           = -4.2;
    _self.hsp           = -_self.facing * 1.5;
    _self.dramatic_spin = 0;
    _self.visual_pose   = "dramatic_spin_fall";

    if (instance_exists(obj_game_controller)) {
        instance_find(obj_game_controller, 0).trigger_slowmo(
            _pp.fake_fall_slowmo_frames,
            _pp.fake_fall_slowmo_fps,
            0.35
        );
    }
};

on_phase1_duel_lose = function(_self, _heal_amount) {
    if (!instance_exists(_self)) return;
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
    _self.hp                   = max(0, _self.hp - _hitbox.damage);
    _self.hit_flash            = 7;
    _self.hurtbox.invuln_timer = _self.cfg.hurt_invuln_frames;

    if (_self.phase == 1 && _self.hp <= _self.phase2_hp) {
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
fsm.add("WaitEntrance",  new OzzieStateWaitEntrance())
   .add("Intro",         new OzzieStateIntro())
   .add("Idle",          new OzzieStateIdle())
   .add("TurnTelegraph", new OzzieStateTurnTelegraph())
   .add("ShortFuse",     new OzzieStateShortFuse())
   .add("JumpBomb",      new OzzieStateJumpBomb())
   .add("CeilingSwing",  new OzzieStateCeilingSwing())
   .add("ChainBlast",    new OzzieStateChainBlast())
   .add("PlayingPossum", new OzzieStatePlayingPossum())
   .add("Defeated",      new OzzieStateDefeated());

fsm.change("WaitEntrance");
