package main

import SDL "vendor:sdl3"
import ttf "vendor:sdl3/ttf"
import fmt "core:fmt"

font : ^ttf.Font

Wave_text :: struct{
	text : ^SDL.Texture,
	wave_timer : f32
}

make_text :: proc(renderer: ^SDL.Renderer, font: ^ttf.Font, text: string) -> ^SDL.Texture {
	white := SDL.Color{255, 255, 255, 255}
	surf := ttf.RenderText_Blended(font, raw_data(text), len(text), white)
	tex := SDL.CreateTextureFromSurface(renderer, surf)
	SDL.DestroySurface(surf)
	return tex
}

draw_text :: proc(renderer: ^SDL.Renderer, tex: ^SDL.Texture, x, y: f32) {
	dst := SDL.FRect{x, y, f32(tex.w), f32(tex.h)}
	SDL.RenderTexture(renderer, tex, nil, &dst)
}

display_wave_count :: proc(wave_text: ^Wave_text, wave_state : Waves, world: World){
	wave_text.wave_timer -= world.dt

	if wave_state.wave_changed{
		SDL.DestroyTexture(wave_text.text)
		msg := fmt.tprintf("Wave %d", wave_state.current_level)
		wave_text.text = make_text(world.renderer, font, msg) 
		wave_text.wave_timer = 3.0
		fmt.println("wave chnaged drawn")
	}

	if wave_text.wave_timer >= 0.0 {
		draw_text(world.renderer, wave_text.text, 800, 500)
	}
}