package main

import SDL "vendor:sdl3"

World :: struct{
	renderer: ^SDL.Renderer,
	key_events: [^]bool,
	dt: f32,
	player: Player,
	ammo_list: [dynamic]Ammo,
	zombie_list: [dynamic]Zombie,
}

get_mouse_pos :: proc() -> [2]f32{
	mouse_x, mouse_y : f32
	_ = SDL.GetMouseState(&mouse_x, &mouse_y)

	return {mouse_x, mouse_y}
}

move_all :: proc(w: ^World){
	update_movement(&w.player.pos, &w.player.movement, w.dt)
	for &ammo in w.ammo_list{update_movement(&ammo.pos, &ammo.movement, w.dt)}
	for &zombie in w.zombie_list{update_movement(&zombie.pos, &zombie.movement, w.dt)}
}

draw_all :: proc(w: ^World){
	draw_tex(w.player.pos, w.player.rotation, &w.player.tex, w.renderer)
	for &ammo in w.ammo_list {draw_tex(ammo.pos, ammo.rotation, &ammo.tex, w.renderer)}
	for &zombie in w.zombie_list {draw_tex(zombie.pos, zombie.rotation, &zombie.tex, w.renderer)}
}

decide_all :: proc(w: ^World){
	player_input(w.key_events, &w.player)
	look_at(&w.player.transform,get_mouse_pos())
	for &zombie in w.zombie_list{ zombie_chase(w.player, &zombie)}
}

draw_all_boxes :: proc(w: ^World){
	//for player----------------------------------------------
	player_collision_shape:= collision_shape(w.player.pos, w.player.rotation, w.player.collision)
	draw_collision_shape(player_collision_shape, w.renderer)

	//for zombies----------------------------------------------
	for zombie in w.zombie_list{
		zombie_collision_shape:= collision_shape(zombie.pos, zombie.rotation, zombie.collision)
		draw_collision_shape(zombie_collision_shape, w.renderer)
	}

	for ammo in w.ammo_list{
		ammo_collision_shape:= collision_shape(ammo.pos, 0.0, ammo.collision)
		draw_collision_shape(ammo_collision_shape, w.renderer)
	}
}