if (variable_global_exists("combat") && is_struct(global.combat)) {
    global.combat.unregister_hurtbox(hurtbox);
    global.combat.unregister_hitbox(contact_hitbox);
}
