// Remove hurtbox e hitbox melee do gerenciador global ao destruir a instância ou reiniciar a room.
if (variable_global_exists("combat") && is_struct(global.combat)) {
    global.combat.unregister_hurtbox(hurtbox);
    global.combat.unregister_hitbox(melee_hitbox);
}
