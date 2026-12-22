if (variable_global_exists("combat") && is_struct(global.combat) && is_struct(hitbox)) {
    global.combat.unregister_hitbox(hitbox);
}
