if (global.duel.is_active()) exit;

if (exploding) {
    explode_timer--;
    var _active_win = (mode == "chain_bomb") ? pillar_active_frames : ((mode == "straight") ? 5 : 4);
    if (is_struct(hitbox) && explode_timer <= explosion_frames - _active_win) {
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

    if (place_meeting(x + vx, y, solids) || x + vx <= arena_left + 6 || x + vx >= arena_right - 6) {
        detonate();
        exit;
    }
    x += vx;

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
} else if (mode == "straight") {
    spin_angle += -facing * 18;
    x += vx;
    y += vy;

    if (place_meeting(x, y, solids) || y >= target_y - 4 || x <= arena_left + 4 || x >= arena_right - 4) {
        y = min(y, target_y - 4);
        detonate();
        exit;
    }

    life--;
    if (life <= 0) {
        detonate();
    }
} else if (mode == "chain_bomb") {
    // Cai direto para o piso liso e aguarda o tempo exato da explosão em cadeia
    if (!grounded) {
        vy = min(vy + 0.45, 8.5);
        y += vy;
        spin_angle += -facing * 16;
        if (y >= target_y - 4) {
            y        = target_y;
            vy       = 0;
            grounded = true;
        }
    }

    fuse_timer--;
    if (fuse_timer <= 0) {
        detonate();
    }
} else if (mode == "ceiling_flight") {
    flight_t++;
    spin_angle += -facing * 20;
    var _p = clamp(flight_t / max(1, flight_frames), 0, 1);
    x = lerp(start_x, target_x, _p);
    y = lerp(start_y, target_y, _p) - sin(_p * pi) * 14;

    if (_p >= 1) {
        x    = round(target_x);
        y    = round(target_y);
        mode = "ceiling";
    }
} else if (mode == "ceiling") {
    fuse_timer--;
    if (fuse_timer <= 0) {
        instance_create_layer(x, y + 10, layer, obj_ozzie_rock, {
            is_shard:       false,
            rock_size:      rock_size,
            hitbox_size:    rock_hitbox_size,
            grav:           rock_gravity,
            max_fall:       rock_max_fall,
            dmg:            rock_damage,
            shard_damage:   shard_damage,
            shard_gravity:  shard_gravity,
            shard_inner_vx: shard_inner_vx,
            shard_inner_vy: shard_inner_vy,
            shard_outer_vx: shard_outer_vx,
            shard_outer_vy: shard_outer_vy,
            shard_max_life: shard_max_life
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
