package main

import math "core:math"
import SDL "vendor:sdl3"
import fmt "core:fmt"

Tex :: struct{
	texture: ^SDL.Texture,
	tex_size: [2]f32,
}

load_tex :: proc(path: cstring, r: ^SDL.Renderer) -> ^SDL.Texture{
	surface:= SDL.LoadPNG(path)
	texture:= SDL.CreateTextureFromSurface(r, surface)
	SDL.SetTextureScaleMode(texture, .NEAREST)
	SDL.DestroySurface(surface)

	return texture
}

draw_tex :: proc(pos: [2]f32, rotation: f32, tex : ^Tex, rend : ^SDL.Renderer){
	degrees := math.to_degrees(rotation)

	dst := SDL.FRect{
        x = pos.x - tex.tex_size.x/2,    // top-left = center minus half the size
        y = pos.y - tex.tex_size.y/2,
        w = tex.tex_size.x,
        h = tex.tex_size.y,
    }
    
	SDL.RenderTextureRotated(rend, tex.texture, nil, &dst, f64(degrees), nil, .NONE)
}