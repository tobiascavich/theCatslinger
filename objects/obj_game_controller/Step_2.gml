// 1. Resolve colisões Hitbox x Hurtbox após todo o movimento do Step (pausado durante DuelQTE)
if (!global.duel.is_active()) {
    global.combat.update();
}

// 2. Câmera suave seguindo o player, travada em pixels inteiros (sem shimmer)
if (!instance_exists(obj_player)) exit;

var _p     = instance_find(obj_player, 0);
var _min_y = 0;
var _max_y = max(0, room_height - view_h);

// Trava vertical por Ato na arena de 2 fases do Ozzie
if (instance_exists(obj_boss_ozzie)) {
    var _oz = instance_find(obj_boss_ozzie, 0);
    _min_y  = _oz.cam_lock_min_y;
    _max_y  = min(max(0, room_height - view_h), _oz.cam_lock_max_y);
}

var _tx = clamp(_p.x - view_w * 0.5, 0, max(0, room_width - view_w));
var _ty = clamp((_p.y - 20) - view_h * 0.5, _min_y, _max_y);

cam_x = lerp(cam_x, _tx, cam_smooth);
cam_y = lerp(cam_y, _ty, cam_smooth);

var _sx = 0;
var _sy = 0;
if (cam_shake_timer > 0 && cam_shake_mag > 0) {
    _sx = irandom_range(-cam_shake_mag, cam_shake_mag);
    _sy = irandom_range(-cam_shake_mag, cam_shake_mag);
}

camera_set_view_pos(view_camera[0], round(cam_x) + _sx, round(cam_y) + _sy);
