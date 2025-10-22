extends Node2D

@export var num_boids :=  150
@export var num_predators := 2
@export var margin := 100 #Area between around the screen where boids dont spawn
@export var cell_size := 100 #size of cells that boids operate in 

const BOID_SCENE = preload("res://boid.tscn")
const PREDATOR_SCENE = preload("res://Predator.tscn")

var screensize : Vector2
var boids: Array = []
var predators: Array = []
var grid := {} #dictionary of all of the vector2i to array of boids

func _ready() -> void:
	screensize = get_viewport_rect().size
	randomize()
	for i in range(num_boids):  #Spawns in Boids and adds them to the boid folder
		var boid = BOID_SCENE.instantiate()
		$boidFolder.add_child(boid)
		boid.modulate = Color(1, 0.54902963, 0 , 1)
		boid.global_position = Vector2(
			randf_range(margin, screensize.x - margin),
			randf_range(margin, screensize.y - margin)
		)
		boids.append(boid)
	for i in range(num_predators): #spawns in predators and adds them to the predator folder
		var predator = PREDATOR_SCENE.instantiate()
		$predatorFolder.add_child(predator)
		predator.modulate = Color("Red")
		predator.global_position = Vector2(
			randf_range(margin, screensize.x - margin),
			randf_range(margin, screensize.y - margin)
		)
		predators.append(predator)

func _physics_process(delta: float) -> void:
	grid.clear()
	for boid in boids: 
		var cell = get_cell(boid.global_position)
		if not grid.has(cell):
			grid[cell] = []
		grid[cell].append(boid)

	for boid in boids:
		update_boid(boid, delta)
		
	for predator in predators:
		if is_instance_valid(predator):
			predator.chase(self, delta)
		
		
		
		
func get_cell(pos: Vector2) -> Vector2i:
	return Vector2i(floor(pos.x / cell_size), floor(pos.y / cell_size))

func get_neighbors(pos: Vector2) -> Array:
	var cell = get_cell(pos)
	var result: Array = []
	for x in range(cell.x - 1, cell.x + 2):
		for y in range(cell.y - 1, cell.y + 2):
			var key = Vector2i(x, y)
			if grid.has(key):
				result += grid[key]
	return result

func update_boid(boid, delta):
	boid.update_boid(self, delta)
