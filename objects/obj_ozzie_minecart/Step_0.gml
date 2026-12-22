if (global.duel.is_active()) exit;

dist_done += spd;
wheel_rot += facing * 22;

var _t = clamp(dist_done / total_dist, 0, 1);
x = lerp(sx, ex, _t);
y = lerp(sy, ey, _t);

if (_t >= 1) {
    instance_destroy();
}
