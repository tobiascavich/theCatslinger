if (exploding) {
    explode_timer--;
    // Hitbox AOE ativa nos primeiros 4 frames da explosão
    if (explode_timer <= explode_max - 4) {
        hitbox.active = false;
    }
    if (explode_timer <= 0) {
        instance_destroy();
    }
    exit;
}

if (is_explosive) {
    vy += arc_gravity;
    spin_angle += -facing * 14;

    // Movimento X — detona ao bater na parede
    if (place_meeting(x + vx, y, solids)) {
        detonate();
        exit;
    }
    x += vx;

    // Movimento Y — quica uma vez no chão e detona na segunda ou ao acabar o pavio
    if (place_meeting(x, y + vy, solids)) {
        if (!bounced && vy > 0) {
            bounced = true;
            vy = -vy * 0.42;
            vx *= 0.72;
        } else {
            detonate();
            exit;
        }
    } else {
        y += vy;
    }

    life--;
    if (life <= 0) {
        detonate();
    }
} else {
    x += vx;
    y += vy;
    life--;

    // Destrói ao atingir terreno sólido ou ao expirar o alcance
    if (life <= 0 || place_meeting(x, y, solids)) {
        instance_destroy();
    }
}
