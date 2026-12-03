// Atalhos de protótipo / greybox
if (keyboard_check_pressed(vk_f3)) show_debug = !show_debug;
if (keyboard_check_pressed(ord("R"))) {
    global.input.clear_buffers();
    room_restart();
}
