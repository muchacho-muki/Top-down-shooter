package main

import SDL "vendor:sdl3"
import rand "core:math/rand"

AMMO_TEXTURE : ^SDL.Texture

main :: proc() {
	world : World

    assert(SDL.Init({.VIDEO}))
    window := SDL.CreateWindow("Hello", 800, 600, {.RESIZABLE})
    world.renderer = SDL.CreateRenderer(window, nil)

    AMMO_TEXTURE = load_tex("assets/player/bullet.png", world.renderer)

    player:= Player{
        texture = load_tex("assets/player/idle.png", world.renderer),
        size = 100.0,
        pos = {100,100},
        speed = 250.0,
    }

    gun:= Gun{
        pos = player.pos
    }

    ammo_list : [dynamic]Ammo

    last := SDL.GetTicksNS()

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
        set_gun_pos_for_player(player, &gun)
        gun_input(&gun, world.key_events)
        // input(keys, &rect)

        SDL.SetRenderDrawColor(world.renderer, 10, 50, 80, 255)
        SDL.RenderClear(world.renderer)

        //player update
        player_update(&world, &player)
        shoot(gun, &ammo_list, world)

        SDL.RenderPresent(world.renderer)
    }
}

randomize_color :: proc(rc: ^[3]u8){
	r:= u8(rand.int32_range(0,250))
	g:= u8(rand.int32_range(0,250))
	b:= u8(rand.int32_range(0,250))

	rc^ = {r,g,b}
}
