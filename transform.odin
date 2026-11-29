package main

import math "core:math"

Transform :: struct{
	pos : [2]f32,
	rotation: f32,
}

look_at :: proc(t: ^Transform, target: [2]f32) {
    t.rotation = math.atan2(target.y - t.pos.y, target.x - t.pos.x)
}

forward :: proc(t: Transform) -> [2]f32 {
    return {math.cos(t.rotation), math.sin(t.rotation)}
}

local_to_world :: proc(t: Transform, local: [2]f32) -> [2]f32 {
    c := math.cos(t.rotation)
    s := math.sin(t.rotation)

    world_x := t.pos.x + local.x * c - local.y * s
    world_y := t.pos.y + local.x * s + local.y * c
    return {world_x, world_y}
}