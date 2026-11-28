package main

import fmt "core:fmt"

Movement :: struct{
	speed:f32,
	dir: [2]f32,
}

update_movement :: proc(pos: ^[2]f32, mov: ^Movement, dt:f32){
	pos.x += mov.speed * mov.dir.x * dt
	pos.y += mov.speed * mov.dir.y * dt
}