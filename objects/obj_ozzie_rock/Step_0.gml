if (global.duel.is_active()) exit;

if (shattering) {
    shatter_timer--;
    if (shatter_timer <= 0) instance_destroy();
    exit;
}

age++;

if (!is_shard) {
    // Rocha grande caindo verticalmente do buraco no teto
    vy = min(vy + grav, max_fall);
    y += vy;

    var _foot = round(rock_size * 0.45);
    if (y > start_y + 28 && place_meeting(x, y + _foot, solids)) {
        shatter();
    } else if (y > room_height + 40) {
        instance_destroy();
    }
} else {
    // Fragmento menor em arco curto estilo Guts Man
    vy = min(vy + grav, max_fall);
    x += vx;
    y += vy;
    spin_angle += sign(vx) * 15;

    life--;
    if (life <= 0 || y > room_height + 24) {
        shatter();
        exit;
    }

    // Após sair do chão inicial (age >= 6), desfaz ao atingir piso ou parede
    if (age >= 6 && (place_meeting(x, y + 3, solids) || place_meeting(x + sign(vx) * 4, y, solids))) {
        shatter();
    }
}
