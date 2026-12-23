package main

import "core:math/linalg"

Movement :: struct{
	speed:f32,
	dir: [2]f32,
}

update_movement :: proc(pos: ^[2]f32, mov: ^Movement, dt:f32){
	dir:= linalg.normalize0(mov.dir)
	
	pos.x += mov.speed * dir.x * dt
	pos.y += mov.speed * dir.y * dt
}