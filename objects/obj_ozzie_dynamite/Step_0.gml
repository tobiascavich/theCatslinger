if (global.duel.is_active()) exit;

if (exploding) {
    explode_timer--;
    if (is_struct(hitbox) && explode_timer <= explosion_frames - 4) {
        hitbox.active = false;
    }
    if (explode_timer <= 0) {
        instance_destroy();
    }
    exit;
}

if (mode == "thrown") {
    vy += grav;
    spin_angle += -facing * (rolling ? 16 : 12);

    // Colisão lateral ou limite da arena -> detona no final
    if (place_meeting(x + vx, y, solids) || x + vx <= arena_left + 6 || x + vx >= arena_right - 6) {
        detonate();
        exit;
    }
    x += vx;

    // Quique leve e rolagem no piso (mantém-se sobre degraus/piso plano)
    if (place_meeting(x, y + vy, solids)) {
        if (!rolling && vy > 1.2) {
            vy = -vy * bounce_damp;
            if (abs(vy) < 1.1) {
                vy      = 0;
                rolling = true;
                vx      = dir * max(abs(vx), roll_speed);
            }
        } else {
            vy      = 0;
            rolling = true;
            vx      = dir * max(abs(vx) * 0.98, roll_speed);
        }
    } else {
        y += vy;
    }

    life--;
    if (life <= 0) {
        detonate();
    }
} else if (mode == "ceiling") {
    fuse_timer--;
    if (fuse_timer <= 0) {
        // Detona no trilho e solta a pedra de desabamento na coluna correspondente
        instance_create_layer(x, y + 6, layer, obj_ozzie_rock, {
            grav:     rock_gravity,
            max_fall: rock_max_fall,
            dmg:      rock_damage
        });
        detonate();
    }
} else if (mode == "floor_breaker") {
    vy += grav;
    x  += vx;
    y  += vy;
    spin_angle += 18;
    if (y >= 238) {
        detonate();
    }
}
