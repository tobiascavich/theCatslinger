// --- Config: remove dependência da ordem de criação na room ---------------
if (!variable_global_exists("cfg")) config_load();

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

// --- Recursos de mobilidade --------------------------------------------------
air_speed       = global.cfg.player.run_speed; // Vira dash_speed após dash-jump
dash_cd         = 0;
air_dashes_left = global.cfg.player.air_dash_max;

// --- Inputs temporários (serão substituídos pelo Input Manager com Coyote/Buffer)
input_x      = 0;
jump_pressed = false;
jump_held    = false;
dash_pressed = false;
dash_held    = false;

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

// --- FSM ---------------------------------------------------------------------
fsm = new StateMachine(id);
fsm.add("Idle",      new PlayerStateIdle())
   .add("Run",       new PlayerStateRun())
   .add("Jump",      new PlayerStateJump())
   .add("Fall",      new PlayerStateFall())
   .add("Dash",      new PlayerStateDash())
   .add("WallSlide", new PlayerStateWallSlide())
   .add("WallJump",  new PlayerStateWallJump());

fsm.change("Idle");
