package main

import SDL "vendor:sdl3"
import ttf "vendor:sdl3/ttf"
import fmt "core:fmt"

font : ^ttf.Font

UI :: struct {
	wave_text : ^SDL.Texture,
	wave_timer : f32,
}

make_text :: proc(renderer: ^SDL.Renderer, font: ^ttf.Font, text: string) -> ^SDL.Texture {
	white := SDL.Color{255, 255, 255, 255}
	surf := ttf.RenderText_Blended(font, raw_data(text), len(text), white)
	tex := SDL.CreateTextureFromSurface(renderer, surf)
	SDL.SetTextureScaleMode(tex, .NEAREST)
	SDL.DestroySurface(surf)
	return tex
}

draw_text :: proc(renderer: ^SDL.Renderer, tex: ^SDL.Texture, x, y: f32) {
	dst := SDL.FRect{x, y, f32(tex.w), f32(tex.h)}
	SDL.RenderTexture(renderer, tex, nil, &dst)
}

display_wave_count :: proc(ui : ^UI, wave_state : Waves, world: World){
	ui.wave_timer -= world.dt

	if wave_state.wave_changed{
		SDL.DestroyTexture(ui.wave_text)
		msg := fmt.tprintf("WAVE %d", wave_state.current_level)
		ui.wave_text = make_text(world.renderer, font, msg) 
		ui.wave_timer = 3.0
	}

	if ui.wave_timer >= 0.0 {
		draw_text(world.renderer, ui.wave_text, world.screen.x / 2, world.screen.y / 2)
	}
}

display_health :: proc(texture : ^Tex, world: World){
	health : int = (int(world.player.entity_health) + 9) / 10

	if health < 0 { health = 0}

	for i in 0..< health{
		draw_tex({25 + f32(i) * 25 ,40}, 0.0, texture, world.renderer)
	}
}


end_screen_display :: proc(){
	
}