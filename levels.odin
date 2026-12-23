package main

import math "core:math"
import rand "core:math/rand"
import fmt "core:fmt"

Waves :: struct{
	previous_level: int,
	current_level: int,
	wave_changed : bool,
}

waves_muhahaha :: proc(world : ^World, wave: ^Waves){
	wave.wave_changed = false
	if len(world.zombie_list) <= 0 {
		wave.wave_changed = true
		wave.previous_level = wave.current_level
		wave.current_level += 1
		fmt.println(wave.current_level)
		spawn_waves(wave, world, {800,500}, 1300)
	}
}

spawn_waves :: proc(wave: ^Waves, world: ^World, center: [2]f32, radius: f32) {
	for _ in 0 ..< wave.current_level * 3 {
		angle := rand.float32_range(0, math.TAU)   // random direction, TAU = full circle
		offset := [2]f32{math.cos(angle), math.sin(angle)} * radius
		append(&world.zombie_list, make_zombie(center + offset, rand.int_range(1,8), world.renderer))
	}
}