extends Node2D

@export var num :=  150
@export var margin := 100
var screensize : Vector2

func _ready() -> void:
	screensize = get_viewport_rect().size
	randomize()
	for i in range(num):
		spawnBoid()
		
	spawnPredator()
		
func _on_Timer_timeout():
	pass
	
func spawnBoid() -> void: 
	var boid_scene = preload("res://boid.tscn")
	var boid: Area2D = boid_scene.instantiate()
	$boidFolder.add_child(boid)
	boid.modulate = Color(1, 0.54902963, 0 , 1)
	boid.global_position = Vector2( (randf_range(margin, screensize.x - margin)), (randf_range(margin, screensize.y - margin)))
	
func spawnPredator() -> void:
	var predator_scene = preload("res://predator.tscn")
	var predator: Area2D = predator_scene.instantiate()
	$predatorFolder.add_child(predator)
	predator.modulate = Color("Red")
	predator.global_position = Vector2( (randf_range(margin, screensize.x - margin)), (randf_range(margin, screensize.y - margin)))
	
