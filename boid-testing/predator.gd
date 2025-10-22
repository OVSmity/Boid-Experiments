extends Area2D

var vel := Vector2.ZERO
var speed := 150.0
var turn_speed := 0.05
var wander_dir := Vector2.RIGHT.rotated(randf() * TAU)
var wander_timer := 0.0

func _ready() -> void:
	randomize()

func chase(manager, delta: float) -> void:
	if not manager:
		return

	# Get nearby boids from the manager’s spatial grid
	var neighbors = manager.get_neighbors(global_position)

	# Find closest boid
	var closest: Node = null
	var closest_dist := INF
	for b in neighbors:
		if not is_instance_valid(b):
			continue
		var d = global_position.distance_to(b.global_position)
		if d < closest_dist:
			closest_dist = d
			closest = b

	# Decide direction
	var direction: Vector2
	if closest and is_instance_valid(closest):
		direction = (closest.global_position - global_position).normalized()
	else:
		# No boids nearby → wander randomly
		wander_timer -= delta
		if wander_timer <= 0.0:
			wander_dir = Vector2.RIGHT.rotated(randf() * TAU)
			wander_timer = 1.5
		direction = wander_dir

	# Smooth steering
	vel = vel.lerp(direction * speed, turn_speed)

	# Move
	global_position += vel * delta
	rotation = lerp_angle(rotation, vel.angle(), 0.25)

	# Wrap around screen edges
	var screen = get_viewport_rect().size
	if global_position.x < 0:
		global_position.x = screen.x
	elif global_position.x > screen.x:
		global_position.x = 0
	if global_position.y < 0:
		global_position.y = screen.y
	elif global_position.y > screen.y:
		global_position.y = 0
