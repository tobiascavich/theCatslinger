// Trava no último frame para animações one-shot (Jump, Fall, Dash, WallSlide).
if (!anim_loop) {
    image_speed = 0;
    image_index = image_number - 1;
}
