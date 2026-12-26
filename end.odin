package main

import SDL "vendor:sdl3"
import fmt "core:fmt"

EndScreen :: struct {
	initilized: bool,
	billboard: Tex,
	show_kills: Tex,
	waves_survived: Tex,
}

init_end_screen :: proc(screen : ^EndScreen, waves: Waves, world: World){
	if !screen.initilized
	{
	screen.billboard = Tex{
		texture = load_tex("assets/billboards/endscreen.png", world.renderer),
		tex_size = {800,800}
	}

	waves_survived: string = string(fmt.ctprintf("%d  WAVES", waves.previous_level))
	screen.waves_survived = {
		texture = make_text(world.renderer, font, waves_survived),
		tex_scale = 1.5
	}

	kills : string = fmt.tprintf("%d", world.kills)
	screen.show_kills = Tex{
		texture = make_text(world.renderer, font, kills),
		tex_scale = 1.8
	}

	screen.initilized = true
	}
}

draw_end_screen :: proc(screen: ^EndScreen, world: World){
	draw_tex({world.screen.x / 2, world.screen.y / 2}, 0.0, &screen.billboard, world.renderer)

	show_waves_survived_pos : [2]f32 = {world.screen.x / 2, world.screen.y / 2} + {180, -140}
	draw_tex(show_waves_survived_pos, 0.0, &screen.waves_survived, world.renderer)

	show_kill_pos : [2]f32 = {world.screen.x / 2, world.screen.y / 2} + {f32(world.kills/ 100) * 2 + 30, -10}
	draw_tex(show_kill_pos, 0.0, &screen.show_kills, world.renderer)
}