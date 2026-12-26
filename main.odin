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
    world.game_state = .START

    fps_counter:= Fps_Count{}

    assert(SDL.Init({.VIDEO}))
    assert(ttf.Init())
    window := SDL.CreateWindow("Hello", 800, 800, {.RESIZABLE})
    world.renderer = SDL.CreateRenderer(window, nil)
    world.renderer_color = {0,0,0,255}

    start_screen:= Tex{
        texture = load_tex("assets/billboards/startscreen.png", world.renderer),
        tex_size = {800,800}
    }

    end_screen : EndScreen

    AMMO_TEXTURE = load_tex("assets/player/bullet.png", world.renderer)
    load_zombie_textures(world.renderer)

    health_texture := Tex{
        texture = load_tex("assets/player/health.png", world.renderer),
        tex_size = {23,16} * 1.5
    }

    level_waves := Waves{
        current_level = 0,
        wave_changed = false
    }

    world.player = Player{
        texture = load_tex("assets/player/idle.png", world.renderer),
        tex_size = {100,100},
        pos = {400,400 },
        speed = 250.0,
        coll_radius = 30,
        entity_health = 100,
    }

    gun:= Gun{
        pos = world.player.pos
    }

    ui: UI

    last := SDL.GetTicksNS()

    //ArchivoBlack-Regular.ttf
    font = ttf.OpenFont("assets/fonts/for-game.ttf", 24)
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

        w, h: i32
        SDL.GetCurrentRenderOutputSize(world.renderer, &w, &h)
        world.screen = {f32(w), f32(h)}

        SDL.SetRenderDrawColor(world.renderer, world.renderer_color[0], world.renderer_color[1], world.renderer_color[2], world.renderer_color[3],)
        SDL.RenderClear(world.renderer)

        switch world.game_state{
            case .START: {
                world.renderer_color = {0,0,0,255}
                if world.key_events[int(SDL.Scancode.RETURN)] { world.game_state = .RUNNING};
                draw_tex({world.screen.x /2 , world.screen.y /2 }, 0.0, &start_screen, world.renderer)
            }

            case .RUNNING : {
                world.renderer_color = {10,20,30,255}
                if world.player.entity_health <= 0 {world.game_state = .END}
                waves_muhahaha(&world, &level_waves)

                set_gun_pos_for_player(world.player, &gun)
                gun_input(&gun)
                shoot(&gun,&world.ammo_list, world)
                ammo_collision_all(&world)
                zombie_attack(world.zombie_list, &world.player, world)

                decide_all(&world)
                move_all(&world)

                //draw running loop------------------------------------------------------------------------------
                SDL.SetRenderDrawColor(world.renderer, 255, 255, 255, 255)
                SDL.RenderDebugText(world.renderer, 10, 10, fmt.ctprintf("FPS: ", get_fps(&fps_counter, world.dt)))
                display_wave_count(&ui,level_waves, world)
                display_health(&health_texture, world)

                draw_all(&world)
            }

            case .END: {
                world.renderer_color = {50,60,57,255}
                init_end_screen(&end_screen, level_waves, world)
                draw_end_screen(&end_screen, world)
                if world.key_events[int(SDL.Scancode.RETURN)] { world_reset(&world, &level_waves, &end_screen); world.game_state = .RUNNING};
                }
            }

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