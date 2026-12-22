if (global.duel.is_active()) exit;

if (shattering) {
    shatter_timer--;
    if (shatter_timer <= 0) instance_destroy();
    exit;
}

vsp = min(vsp + grav, max_fall);
y  += vsp;

// Quebra ao atingir o piso (ignora o teto logo no spawn)
if (y > start_y + 24 && place_meeting(x, y + 4, solids)) {
    if (instance_exists(obj_game_controller)) {
        instance_find(obj_game_controller, 0).screen_shake(4, 1);
    }
    shatter();
} else if (y > room_height + 32) {
    instance_destroy();
}
