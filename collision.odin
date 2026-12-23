package main

import SDL "vendor:sdl3"

import "core:math"

Collision :: struct {
	coll_offset: [2]f32,   // shift from the object's position
	coll_radius: f32,
}

// the world-space circle, ready for drawing and checking
Circle :: struct {
	center: [2]f32,
	radius: f32,
}

collision_shape :: proc(pos: [2]f32, angle: f32, c: Collision) -> Circle {
	cos_a := math.cos(angle)
	sin_a := math.sin(angle)

	rotated_offset := [2]f32{
		c.coll_offset.x * cos_a - c.coll_offset.y * sin_a,
		c.coll_offset.x * sin_a + c.coll_offset.y * cos_a,
	}

	return Circle{
		center = pos + rotated_offset,
		radius = c.coll_radius,
	}
}

draw_collision_shape :: proc(shape: Circle, renderer: ^SDL.Renderer) {
	SDL.SetRenderDrawColor(renderer, 255, 0, 0, 255)

	SEGMENTS :: 32
	points: [SEGMENTS + 1]SDL.FPoint

	for i in 0..=SEGMENTS {
		angle := f32(i) / SEGMENTS * 2 * math.PI
		points[i] = {
			shape.center.x + math.cos(angle) * shape.radius,
			shape.center.y + math.sin(angle) * shape.radius,
		}
	}

	SDL.RenderLines(renderer, raw_data(points[:]), len(points))
}

check_collision :: proc(a: Circle, b: Circle) -> bool {
	delta := b.center - a.center
	distance_squared := delta.x * delta.x + delta.y * delta.y

	radii_sum := a.radius + b.radius
	return distance_squared < radii_sum * radii_sum
}