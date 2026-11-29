package main

import SDL "vendor:sdl3"
import "core:math/linalg"
import fmt "core:fmt"

Gun :: struct{
	using transform: Transform,
	should_shoot : bool,
}

set_gun_pos_for_player :: proc(p: Player, gun: ^Gun) {
    offset := [2]f32{41,20}
    gun.pos      = local_to_world(p.transform, offset)
    // gun.rotation = p.rotation
}

gun_input :: proc(gun: ^Gun,keys: [^]bool){
	gun.should_shoot = false
	if keys[int(SDL.Scancode.SPACE)] { gun.should_shoot = true }
}

Ammo :: struct{
	using tex: Tex,
	using transform : Transform,
	using movement: Movement,
}

shoot :: proc(gun: Gun, ammo_list : ^[dynamic]Ammo, world: World){
	if gun.should_shoot{
		ammo := create_ammo(gun, world)
		mouse := get_mouse_pos()
		d := mouse - ammo.pos                  // can be negative in x and y
		ammo.dir = linalg.normalize0(d)
		append(ammo_list, ammo)
	}
	for &ammo, id in ammo_list{
		update_movement(&ammo.pos, &ammo.movement, world.dt)
		draw_tex(ammo.pos, ammo.rotation, &ammo.tex, world.renderer)
	}
}

create_ammo :: proc(gun: Gun, world: World) -> Ammo{
	ammo:= Ammo{
		texture = AMMO_TEXTURE,
		pos = gun.pos,
		size = 5.0,
		speed = 200.0,
	}
	return ammo
}

// shoot :: proc(){

// }
