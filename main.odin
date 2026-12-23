package main

import SDL "vendor:sdl3"
import ttf "vendor:sdl3/ttf"
import fmt "core:fmt"
import rand "core:math/rand"

AMMO_TEXTURE : ^SDL.Texture

Fps_Count :: struct{
    frames: f32,
    timer: f32,
    fps : f32,
}

main :: proc() {
	world : World

    fps_counter:= Fps_Count{}

    assert(SDL.Init({.VIDEO}))
    assert(ttf.Init())
    window := SDL.CreateWindow("Hello", 800, 600, {.RESIZABLE})
    world.renderer = SDL.CreateRenderer(window, nil)

    AMMO_TEXTURE = load_tex("assets/player/bullet.png", world.renderer)
    load_zombie_textures(world.renderer)

    level_waves := Waves{
        current_level = 0,
        wave_changed = false
    }

    world.player = Player{
        texture = load_tex("assets/player/idle.png", world.renderer),
        tex_size = {100,100},
        pos = {100,100},
        speed = 250.0,
        coll_radius = 30,
        entity_health = 100,
    }

    gun:= Gun{
        pos = world.player.pos
    }

    waves_text : Wave_text

    last := SDL.GetTicksNS()

    font = ttf.OpenFont("assets/fonts/ArchivoBlack-Regular.ttf", 24)
    assert(font != nil, string(SDL.GetError()))

    running := true
    for running {
        event: SDL.Event
        for SDL.PollEvent(&event) {
            if event.type == .QUIT { running = false;}
        }

        now := SDL.GetTicksNS()
        dt := f32(now - last) / 1_000_000_000   // nanoseconds to seconds
        last = now
        world.dt = min(dt, 0.05) //calculating delta

        world.key_events = SDL.GetKeyboardState(nil)

        waves_muhahaha(&world, &level_waves)

        set_gun_pos_for_player(world.player, &gun)
        gun_input(&gun, world.key_events)
        shoot(&gun,&world.ammo_list, world)
        ammo_collision_all(&world.ammo_list, &world.zombie_list)
        zombie_attack(world.zombie_list, &world.player, world)

        decide_all(&world)
        move_all(&world)

        SDL.SetRenderDrawColor(world.renderer, 10, 50, 80, 255)
        SDL.RenderClear(world.renderer)

        draw_all(&world)
        // draw_all_boxes(&world)

        SDL.SetRenderDrawColor(world.renderer, 255, 255, 255, 255)
        SDL.RenderDebugText(world.renderer, 10, 10, fmt.ctprintf("FPS: %d", get_fps(&fps_counter, world.dt)))
        display_wave_count(&waves_text ,level_waves, world)

        SDL.RenderPresent(world.renderer)
        free_all(context.temp_allocator)
    }
}

randomize_color :: proc(rc: ^[3]u8){
	r:= u8(rand.int32_range(0,250))
	g:= u8(rand.int32_range(0,250))
	b:= u8(rand.int32_range(0,250))

	rc^ = {r,g,b}
}

get_fps :: proc(fps: ^Fps_Count, dt:f32) -> f32{
    fps.frames += 1
    fps.timer  += dt
    if fps.timer >= 1.0 {
        fps.fps    = fps.frames
        fps.frames = 0
        fps.timer -= 1.0
    }

    return fps.fps
}