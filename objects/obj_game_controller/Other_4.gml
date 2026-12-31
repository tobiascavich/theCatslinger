// Garante velocidade padrão ao entrar/reiniciar room
reset_slowmo();

// Configura viewport e câmera da room atual para 480x270
view_enabled    = true;
view_visible[0] = true;

var _cam = view_camera[0];
camera_set_view_size(_cam, view_w, view_h);
view_set_wport(0, view_w);
view_set_hport(0, view_h);

var _min_x = 0;
var _max_x = max(0, room_width  - view_w);
var _min_y = 0;
var _max_y = max(0, room_height - view_h);

if (instance_exists(obj_boss_ozzie)) {
    var _oz = instance_find(obj_boss_ozzie, 0);
    _min_x  = _oz.cam_lock_min_x;
    _max_x  = min(max(0, room_width  - view_w), _oz.cam_lock_max_x);
    _min_y  = _oz.cam_lock_min_y;
    _max_y  = min(max(0, room_height - view_h), _oz.cam_lock_max_y);
}

// Posiciona câmera imediatamente respeitando travas da antessala / arena
if (instance_exists(obj_player)) {
    var _p = instance_find(obj_player, 0);
    cam_x = clamp(_p.x - view_w * 0.5, _min_x, _max_x);
    cam_y = clamp((_p.y - 20) - view_h * 0.5, _min_y, _max_y);
} else {
    cam_x = _min_x;
    cam_y = _min_y;
}

camera_set_view_pos(_cam, round(cam_x), round(cam_y));
