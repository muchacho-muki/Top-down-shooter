package main

import SDL "vendor:sdl3"

World :: struct{
	renderer: ^SDL.Renderer,
	key_events: [^]bool,
	dt: f32,
}

get_mouse_pos :: proc() -> [2]f32{
	mouse_x, mouse_y : f32
	_ = SDL.GetMouseState(&mouse_x, &mouse_y)

	return {mouse_x, mouse_y}
}