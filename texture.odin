package main

import math "core:math"
import SDL "vendor:sdl3"
import fmt "core:fmt"

Tex :: struct{
	texture: ^SDL.Texture,
	size: f32,
}

load_tex :: proc(path: cstring, r: ^SDL.Renderer) -> ^SDL.Texture{
	surface:= SDL.LoadPNG(path)
	texture:= SDL.CreateTextureFromSurface(r, surface)
	SDL.SetTextureScaleMode(texture, .NEAREST)
	SDL.DestroySurface(surface)

	return texture
}

draw_tex :: proc(pos: [2]f32, rotation: [2]f32, tex : ^Tex, rend : ^SDL.Renderer){

	center := [2]f32{pos.x + tex.size/2, pos.y + tex.size/2}
	angle  := math.atan2(rotation.y - center.y, rotation.x - center.x)
	degrees := math.to_degrees(angle)

	dst := SDL.FRect{x = pos.x, y = pos.y, w = tex.size, h = tex.size}
	SDL.RenderTextureRotated(rend, tex.texture, nil, &dst, f64(degrees), nil, .NONE)
}