x += vx;
y += vy;
life--;

// Destrói ao atingir terreno sólido ou ao expirar o alcance
if (life <= 0 || place_meeting(x, y, solids)) {
    instance_destroy();
}
