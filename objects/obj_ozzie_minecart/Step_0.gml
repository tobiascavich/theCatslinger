if (global.duel.is_active()) exit;

age++;
var _acc_t   = clamp(age / max(1, accel_frames), 0, 1);
var _cur_spd = lerp(start_spd, spd, _acc_t);

dist_done += _cur_spd;
wheel_rot += facing * (_cur_spd * 3.8);

var _t = clamp(dist_done / total_dist, 0, 1);
x = lerp(sx, ex, _t);
y = lerp(sy, ey, _t);

if (_t >= 1) {
    instance_destroy();
}
