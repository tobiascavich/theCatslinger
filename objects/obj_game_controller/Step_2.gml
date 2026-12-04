// 1. Resolve colisões Hitbox x Hurtbox após todo o movimento do Step (pausado durante DuelQTE)
if (!global.duel.is_active()) {
    global.combat.update();
}

// 2. Câmera suave seguindo o player, travada em pixels inteiros (sem shimmer)
if (!instance_exists(obj_player)) exit;

var _p   = instance_find(obj_player, 0);
var _tx  = clamp(_p.x - view_w * 0.5, 0, max(0, room_width  - view_w));
var _ty  = clamp((_p.y - 20) - view_h * 0.5, 0, max(0, room_height - view_h));

cam_x = lerp(cam_x, _tx, cam_smooth);
cam_y = lerp(cam_y, _ty, cam_smooth);

camera_set_view_pos(view_camera[0], round(cam_x), round(cam_y));
