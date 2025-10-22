extends Node2D

var vel: Vector2 = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * 100
var speed := 100.0
var max_force := 0.05
var movv := 48.0
var screensize: Vector2

func _ready() -> void:
	screensize = get_viewport_rect().size

func update_boid(manager: Node, delta: float) -> void:
	# get neighbors from manager
	var neighbors = manager.get_neighbors(global_position)
	if neighbors.is_empty():
		move(delta)
		return

	var avg_vel := Vector2.ZERO
	var avg_pos := Vector2.ZERO
	var steer_away := Vector2.ZERO
	var count := 0

	for other in neighbors:
		if other == self:
			continue
		var diff = global_position - other.global_position
		var dist = diff.length()
		if dist == 0:
			continue
		avg_vel += other.vel
		avg_pos += other.global_position
		steer_away += diff / (dist * dist)
		count += 1

	if count > 0:
		avg_vel /= count
		avg_pos /= count

		# Alignment
		vel += (avg_vel - vel) * 0.07
		# Cohesion
		vel += (avg_pos - global_position).normalized() * 0.5
		# Separation
		vel += steer_away * movv * 0.01

	move(delta)

func move(delta: float) -> void:
	vel = vel.limit_length(speed)
	global_position += vel * delta
	if global_position.x < 0:
		global_position.x = screensize.x
	elif global_position.x > screensize.x:
		global_position.x = 0
	if global_position.y < 0:
		global_position.y = screensize.y
	elif global_position.y > screensize.y:
		global_position.y = 0
	rotation = lerp_angle(rotation, vel.angle(), 0.3)
