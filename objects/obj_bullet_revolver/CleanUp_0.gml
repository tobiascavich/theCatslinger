if (variable_global_exists("combat") && is_struct(global.combat)) {
    global.combat.unregister_hitbox(hitbox);
}
