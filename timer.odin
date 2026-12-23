package main

// import fmt "core:fmt"

// TIMER_LIST : [dynamic]Timer

// Timer :: struct{
// 	timer_name:string,
// 	wait_time: f32
// }

// check_timer_existance :: proc(name: string) -> (int, bool){
// 	exist:= false
// 	index:= -1
// 	for timer, id in TIMER_LIST{
// 		if timer.timer_name == name{
// 			exist = true
// 			index = id
// 			return index, exist
// 		}
// 	}

// 	return index, exist
// }

// make_timer :: proc(name: string, time: f32){
// 	_ , yes := check_timer_existance(name)
// 	if !yes{
// 		timer:= Timer{
// 			timer_name = name,
// 			wait_time = time,
// 		}

// 		append(&TIMER_LIST, timer)
// 	}
// 	return
// }

// update_timer :: proc(dt: f32){
// 	for &timer in TIMER_LIST{
// 		if timer.wait_time >= 0.0{
// 			timer.wait_time -= dt
// 		}
// 	}
// }

// set_timer :: proc(name: string, time:f32){
// 	index, yes := check_timer_existance(name)
// 	if yes{
// 		TIMER_LIST[index].wait_time = time
// 	}
// }

// timer_finished :: proc(name: string) -> bool{
// 	index, yes := check_timer_existance(name)
// 	if yes{
// 		if TIMER_LIST[index].wait_time <= 0{
// 			return true
// 		}
// 	}
// 	return false
// }

// remove_timer :: proc(name: string){
// 	index, yes := check_timer_existance(name)
// 	if yes{
// 		unordered_remove(&TIMER_LIST, index)
// 	}
// }