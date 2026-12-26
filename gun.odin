package main

import SDL "vendor:sdl3"
import "core:math/linalg"
import fmt "core:fmt"

AMMO_ID : int = 0

Gun :: struct{
	using transform: Transform,
	gun_cooldown: f32,
	should_shoot : bool,
}

set_gun_pos_for_player :: proc(p: Player, gun: ^Gun) {
    offset := [2]f32{41,20}
    gun.pos      = local_to_world(p.transform, offset)
    gun.rotation = p.rotation
}

gun_input :: proc(gun: ^Gun) {
	buttons := SDL.GetMouseState(nil, nil)
	gun.should_shoot = .LEFT in buttons
}

Ammo :: struct{
	using tex: Tex,
	using transform : Transform,
	using movement: Movement,
	using collision: Collision,
}

shoot :: proc(gun: ^Gun, ammo_list : ^[dynamic]Ammo, world: World){
	gun.gun_cooldown -= world.dt
	if gun.should_shoot && gun.gun_cooldown <= 0{
		ammo := create_ammo(gun^, world)
		append(ammo_list, ammo)
		gun.gun_cooldown = 0.2
	}
	for &ammo, id in ammo_list{
			if (ammo.pos.x > 2000 || ammo.pos.x < 0) || (ammo.pos.y >1000 || ammo.pos.y < 0){
				distroy_ammo(id, ammo_list)
			}
		}
}

create_ammo :: proc(gun: Gun, world: World) -> Ammo{
	ammo:= Ammo{
		texture = AMMO_TEXTURE,
		pos = gun.pos,
		rotation = gun.rotation,
		dir = forward(gun.transform),
		tex_size = {5,2},
		coll_radius = 5.0,
		speed = 1000.0,
	}
	return ammo
}

distroy_ammo :: proc(id: int, ammo_list : ^[dynamic]Ammo){
	unordered_remove(ammo_list, id)
}

ammo_collision :: proc(ammo: Ammo, zombie: Zombie){
	ammo_shape := collision_shape(ammo.pos, 0.0, ammo.collision)
	zombie_shape:= collision_shape(zombie.pos, zombie.rotation, zombie.collision)

	if check_collision(ammo_shape, zombie_shape){
		fmt.print("hit")
	}
}

ammo_collision_all :: proc(world : ^World){
	#reverse for ammo, ammo_id in world.ammo_list{
		ammo_shape := collision_shape(ammo.pos,0.0, ammo.collision)
		for &zombie, zombie_id in world.zombie_list{
			zombie_shape:= collision_shape(zombie.pos, zombie.rotation, zombie.collision)

			if check_collision(ammo_shape, zombie_shape){
				unordered_remove(&world.ammo_list, ammo_id)
				decrease_health(&zombie.entity_health, 20.0)
				if zombie.entity_health <= 0{
					unordered_remove(&world.zombie_list, zombie_id)
					world.kills += 1
				}
				break
			}
		}
	}
}