// --- Config, Input, Combat, Duel & Weapons: independe da ordem na room -------
if (!variable_global_exists("cfg")) config_load();
input_init();
combat_init();
duel_init();
weapons_init();

// --- Colisão de terreno (Tile Layer "Tiles_Solid") ---------------------------
// Array de alvos: hoje só o tilemap, futuramente plataformas móveis/objetos sólidos.
var _layer = layer_get_id("Tiles_Solid");
var _tm    = (_layer != -1) ? layer_tilemap_get_id(_layer) : -1;
if (_tm == -1) {
    show_debug_message("AVISO obj_player: Tile Layer 'Tiles_Solid' não encontrada em " + room_get_name(room) + ". Sem colisão de terreno.");
    solids = [];
} else {
    solids = [_tm];
}

// --- Física ------------------------------------------------------------------
hsp    = 0;
vsp    = 0;
x_rem  = 0; // Acumuladores sub-pixel: x/y ficam sempre inteiros (sem jitter em 480x270)
y_rem  = 0;
facing = 1;
x      = round(x);
y      = round(y);

// --- Sensores ----------------------------------------------------------------
on_ground = false;
on_wall   = 0; // -1 parede à esquerda | 0 nenhuma | 1 parede à direita

// --- Recursos de mobilidade & Game Feel (Coyote Time / Buffer) ---------------
air_speed         = global.cfg.player.run_speed; // Vira dash_speed após dash-jump
dash_cd           = 0;
air_dashes_left   = global.cfg.player.air_dash_max;
coyote_timer      = 0; // Tolerância para pular logo após sair de uma borda
wall_coyote_timer = 0; // Tolerância para wall-jump logo após desencostar da parede
last_wall_dir     = 0; // -1 | 0 | 1 — direção da última parede tocada

// --- Snapshot de inputs (alimentado por global.input no Step) ----------------
input_x        = 0;
input_y        = 0;
jump_pressed   = false;
jump_held      = false;
jump_buffered  = false;
dash_pressed   = false;
dash_held      = false;
dash_buffered  = false;
fire_pressed   = false;
fire_buffered  = false;
melee_pressed  = false;
melee_buffered = false;

consume_jump = function() {
    global.input.consume("jump");
    jump_buffered = false;
    jump_pressed  = false;
};

consume_dash = function() {
    global.input.consume("dash");
    dash_buffered = false;
    dash_pressed  = false;
};

consume_fire = function() {
    global.input.consume("fire");
    fire_buffered = false;
    fire_pressed  = false;
};

consume_melee = function() {
    global.input.consume("melee");
    melee_buffered = false;
    melee_pressed  = false;
};

// --- Animação ----------------------------------------------------------------
// Máscara física fixa em spr_player_mask (14x30): trocar sprite nunca altera colisão.
mask_index = spr_player_mask;
anim_loop  = true;

anim_play = function(_sprite, _loop = true, _force = false) {
    if (sprite_index == _sprite && !_force) {
        anim_loop = _loop;
        return;
    }
    sprite_index = _sprite;
    image_index  = 0;
    image_speed  = 1;
    anim_loop    = _loop;
};

// --- Combate (Hurtbox separada da máscara física 14x30) ----------------------
max_hp    = global.cfg.player_combat.max_hp;
hp        = max_hp;
hurt_dir  = -1;
hurt_kb_x = global.cfg.player_combat.hurt_kb_x;
hurt_kb_y = global.cfg.player_combat.hurt_kb_y;

on_hurt = function(_self, _hitbox) {
    var _pc = global.cfg.player_combat;
    _self.hp        = max(0, _self.hp - _hitbox.damage);
    _self.hurt_dir  = (_self.x >= _hitbox.owner.x) ? 1 : -1;
    _self.hurt_kb_x = (_hitbox.kb_x != 0) ? _hitbox.kb_x : _pc.hurt_kb_x;
    _self.hurt_kb_y = (_hitbox.kb_y != 0) ? _hitbox.kb_y : _pc.hurt_kb_y;
    _self.hurtbox.invuln_timer = _pc.invuln_frames;
    _self.fsm.change("Hurt", true);
};

// Hurtbox 10x24 centralizada no tronco (mais justa ao jogador que a máscara física 14x30)
hurtbox = global.combat.register_hurtbox(
    new Hurtbox(id, CombatTeam.PLAYER, 0, -14, 10, 24, on_hurt)
);

// --- Armas (gerenciadas por global.weapons: Slot Ranged + Slot Melee) --------
shoot_pose_timer = 0;

melee_cd     = 0;
var _m_def   = global.weapons.get_melee();
var _m_dmg   = is_struct(_m_def) ? _m_def.cfg.damage : 25;
melee_hitbox = global.combat.register_hitbox(
    new Hitbox(id, CombatTeam.PLAYER, 18, -16, 26, 26, _m_dmg, 0, 0, true)
);
melee_hitbox.active = false;

/// Disparo da arma de fogo equipada no slot Ranged (paralelo à movimentação — Run & Gun).
try_fire = function() {
    var _w = global.weapons.get_ranged();
    if (!fire_buffered || !_w.can_fire()) return false;
    if (fsm.is_in("Hurt") || fsm.is_in("Dead") || fsm.is_in("Melee") || fsm.is_in("DuelQTE")) return false;

    consume_fire();
    _w.fire(id);

    shoot_pose_timer = 14;
    if (fsm.is_in("Idle")) {
        anim_play(spr_player_shoot_idle, false, true);
    } else if (fsm.is_in("Run") && sprite_index != spr_player_shoot_run) {
        sprite_index = spr_player_shoot_run;
        anim_loop    = true;
    }
    return true;
};

// --- FSM ---------------------------------------------------------------------
fsm = new StateMachine(id);
fsm.add("Idle",      new PlayerStateIdle())
   .add("Run",       new PlayerStateRun())
   .add("Jump",      new PlayerStateJump())
   .add("Fall",      new PlayerStateFall())
   .add("Dash",      new PlayerStateDash())
   .add("WallSlide", new PlayerStateWallSlide())
   .add("WallJump",  new PlayerStateWallJump())
   .add("Melee",     new PlayerStateMelee())
   .add("Hurt",      new PlayerStateHurt())
   .add("Dead",      new PlayerStateDead())
   .add("DuelQTE",   new PlayerStateDuelQTE());

fsm.change("Idle");
