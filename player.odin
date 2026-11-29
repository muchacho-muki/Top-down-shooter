package main

import SDL "vendor:sdl3"
import fmt "core:fmt"

Player :: struct{
	using mov: Movement,
	using tex: Tex,
	using transform : Transform,
}

player_input :: proc(keys: [^]bool, p: ^Player){
	p.dir = {}
	if keys[int(SDL.Scancode.W)] { p.mov.dir.y = -1 }
    if keys[int(SDL.Scancode.S)] { p.mov.dir.y =  1 }
    if keys[int(SDL.Scancode.A)] { p.mov.dir.x = -1 }
    if keys[int(SDL.Scancode.D)] { p.mov.dir.x =  1 }
}

player_draw :: proc(p: Player, renderer : ^SDL.Renderer){
	player_rect := SDL.FRect{x = p.pos.x, y = p.pos.y, w = 50, h = 50}

	SDL.SetRenderDrawColor(renderer, 200, 80, 80, 255)        // rect color
	SDL.RenderFillRect(renderer, &player_rect)
}

player_update :: proc(world: ^World, p: ^Player){
	player_input(world.key_events, p)
	update_movement(&p.pos, &p.mov, world.dt)
	look_at(&p.transform,get_mouse_pos())
	// player_draw(p^, r)
	draw_tex(p.pos, p.rotation, &p.tex, world.renderer)
}