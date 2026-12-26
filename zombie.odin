package main

import SDL "vendor:sdl3"
import fmt "core:fmt"
import rand "core:math/rand"

Basic_zombie_texture : ^SDL.Texture
Fat_zombie_texture : ^SDL.Texture
Skinny_zombie_texture : ^SDL.Texture

Zombie_Types :: enum{
	BASIC,
	FAT,
	SKINNY
}

Zombie :: struct{
	using tex: Tex,
	using transform: Transform,
	using movement: Movement,
	using collision: Collision,
	using health: Health,
	using attack: Attack,
}

load_zombie_textures :: proc(renderer: ^SDL.Renderer){
	Basic_zombie_texture = load_tex("assets/enemies/zombie1.png", renderer)
	Fat_zombie_texture = load_tex("assets/enemies/zombie2.png", renderer)
	Skinny_zombie_texture = load_tex("assets/enemies/zombie3.png", renderer)
}

make_zombie :: proc(pos: [2]f32, type: int, renderer: ^SDL.Renderer) -> Zombie {
	zombie:= Zombie{}
	zombie.pos = pos
	zombietype : Zombie_Types

	if type == 1{
		zombietype = Zombie_Types.BASIC
	}else if type == 2{
		zombietype = Zombie_Types.FAT
	}else if type == 3{
		zombietype = Zombie_Types.SKINNY
	}else {
		zombietype = Zombie_Types.BASIC
	}

	switch zombietype{
		case .BASIC: {
			zombie.texture = Basic_zombie_texture
			zombie.tex_size = {100,100}
			zombie.speed = rand.float32_range(100.0, 150.0)
			zombie.coll_radius = 20
			zombie.coll_offset = {-15,0}
			zombie.entity_health = 30
			zombie.damage = 5.0
		}

		case .FAT: {
			zombie.texture = Fat_zombie_texture
			zombie.tex_size = {120,120}
			zombie.speed = rand.float32_range(50.0, 100.0)
			zombie.coll_radius = 40
			zombie.coll_offset = {-10,0}
			zombie.entity_health = 80
			zombie.damage = 15.0
		}

		case .SKINNY: {
			zombie.texture = Skinny_zombie_texture
			zombie.tex_size = {100,100}
			zombie.speed = rand.float32_range(200.0, 250.0)
			zombie.coll_radius = 20
			zombie.coll_offset = {-20,0}
			zombie.entity_health = 20
			zombie.damage = 10.0
		}
	}
	return zombie
}

zombie_chase :: proc(p: Player, z: ^Zombie){
	look_at(&z.transform, p.pos)
	z.dir = p.pos - z.pos
}

zombie_attack :: proc(zombie_list: [dynamic]Zombie, player: ^Player, world: World){
	player_collision_shape:= collision_shape(player.pos, player.rotation, player.collision)
	for &zombie in zombie_list{
		zombie.attack_cooldown -= world.dt
		zombie_collision_shape:= collision_shape(zombie.pos, zombie.rotation, zombie.collision)
		if check_collision(player_collision_shape, zombie_collision_shape) && zombie.attack_cooldown <= 0{
			decrease_health(&player.entity_health, zombie.damage)
			zombie.attack_cooldown = 0.2
			// fmt.print("player got hit")
		}
	}
}

// update_zombie :: proc(z: ^Zombie, p: Player, world: World){
// 	zombie_chase(p,z)
// 	update_movement(&z.pos, &z.movement, world.dt)
// 	draw_tex(z.pos, z.rotation, &z.tex, world.renderer)
// }