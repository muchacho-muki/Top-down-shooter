package main

Health :: struct {
	entity_health : f32
}

increase_health :: proc(health: ^f32, increase_by: f32){
	health^ += increase_by
}

decrease_health :: proc(health: ^f32, decrease_by: f32){
	health^ -= decrease_by
}