// Singleton persistente: evita duplicatas ao reiniciar ou revisitar rooms
if (instance_number(obj_game_controller) > 1) {
    instance_destroy();
    exit;
}

config_load();
input_init();
combat_init();
duel_init();
weapons_init();

// --- Display Pixel-Perfect (baseado em meta do balanceamento_base.json) ------
view_w = global.cfg.meta.resolution_w; // 480
view_h = global.cfg.meta.resolution_h; // 270
game_set_speed(global.cfg.meta.target_fps, gamespeed_fps);

var _max_scale_x = floor((display_get_width()  * 0.85) / view_w);
var _max_scale_y = floor((display_get_height() * 0.85) / view_h);
window_scale     = max(1, min(_max_scale_x, _max_scale_y));

window_set_size(view_w * window_scale, view_h * window_scale);
surface_resize(application_surface, view_w, view_h);
display_set_gui_size(view_w, view_h);
gpu_set_texfilter(false);
alarm[0] = 1; // Centraliza janela no próximo frame (após resize do SO)

// --- Câmera, Shake & Debug ---------------------------------------------------
cam_x           = 0;
cam_y           = 0;
cam_smooth      = 0.18;
cam_shake_timer = 0;
cam_shake_mag   = 0;
show_debug      = true; // F3 alterna HUD de debug do protótipo

screen_shake = function(_frames, _mag) {
    cam_shake_timer = max(cam_shake_timer, _frames);
    cam_shake_mag   = max(cam_shake_mag, _mag);
};
