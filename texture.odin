package main

import math "core:math"
import SDL "vendor:sdl3"
import fmt "core:fmt"

Tex :: struct{
	texture: ^SDL.Texture,
	tex_size: [2]f32,
	tex_scale: f32,
}

load_tex :: proc(path: cstring, r: ^SDL.Renderer) -> ^SDL.Texture{
	surface:= SDL.LoadPNG(path)
	texture:= SDL.CreateTextureFromSurface(r, surface)
	SDL.SetTextureScaleMode(texture, .NEAREST)
	SDL.DestroySurface(surface)

	return texture
}

draw_tex :: proc(pos: [2]f32, rotation: f32, tex : ^Tex, rend : ^SDL.Renderer){
	scale := tex.tex_scale
	if scale == 0.0 { scale = 1.0}

	size := tex.tex_size * scale
	if size == {0, 0} {
		size = {f32(tex.texture.w), f32(tex.texture.h)} * scale
	}

	degrees := math.to_degrees(rotation)

	dst := SDL.FRect{
        x = pos.x - size.x/2,    // top-left = center minus half the size
        y = pos.y - size.y/2,
        w = size.x,
        h = size.y,
    }
    
	SDL.RenderTextureRotated(rend, tex.texture, nil, &dst, f64(degrees), nil, .NONE)
}