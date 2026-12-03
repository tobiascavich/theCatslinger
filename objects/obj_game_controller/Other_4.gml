// Configura viewport e câmera da room atual para 480x270
view_enabled    = true;
view_visible[0] = true;

var _cam = view_camera[0];
camera_set_view_size(_cam, view_w, view_h);
view_set_wport(0, view_w);
view_set_hport(0, view_h);

// Posiciona câmera imediatamente no player ao entrar na room
if (instance_exists(obj_player)) {
    var _p = instance_find(obj_player, 0);
    cam_x = clamp(_p.x - view_w * 0.5, 0, max(0, room_width  - view_w));
    cam_y = clamp((_p.y - 20) - view_h * 0.5, 0, max(0, room_height - view_h));
} else {
    cam_x = 0;
    cam_y = 0;
}

camera_set_view_pos(_cam, round(cam_x), round(cam_y));
