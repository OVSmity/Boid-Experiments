extends Area2D

@onready var rayFolder := $rayFolder.get_children()
var boidsISee := []
var vel := Vector2.ZERO
var speed := 5.0
var screensize : Vector2
var movv := 48
var closest_distance = 10000
var closest_boid = null


func _ready() -> void:
	screensize = get_viewport_rect().size
	randomize()
	
	
	
func _physics_process(_delta: float) -> void:
	chase_boids()
	checkCollision()
	vel = vel.normalized() * speed
	move()
	rotation = lerp_angle(rotation, vel.angle(), 0.3)
	
	
	
func chase_boids():
	boidsISee = boidsISee.filter(is_instance_valid)
	
	if boidsISee.is_empty():
		return
	for boid in boidsISee:
		var distance = global_position.distance_to(boid.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest_boid = boid
		var direction: Vector2
		if is_instance_valid(closest_boid):
			direction = (closest_boid.global_position - global_position).normalized()
		else:
			closest_boid = null
			var random_angle  = randf() * TAU 
			direction = Vector2.RIGHT.rotated(random_angle)
			return
		vel = vel.lerp(direction * speed, 0.05)  # smooth turning

func checkCollision():
	for ray in rayFolder:
		var r: RayCast2D = ray
		if r.is_colliding():
			var collider = r.get_collider()
			if collider and is_instance_valid(collider) and collider.is_in_group("blocks"):
				var magi := 100 / (r.get_collision_point() - global_position).length_squared()
				vel -= (r.target_position.rotated(rotation) * magi)

func move():
	global_position += vel
	if global_position.x < 0:
		global_position.x = screensize.x
	if global_position.y < 0:
		global_position.y = screensize.y
	if global_position.x > screensize.x:
		global_position.x = 0
	if global_position.y > screensize.y:
		global_position.y = 0


func _on_vision_area_area_entered(area: Area2D) -> void:
	if area != self and area.is_in_group("boid"):
		boidsISee.append(area)


func _on_vision_area_area_exited(area: Area2D) -> void:
	if area:
		boidsISee.erase(area)




func _on_area_entered(area: Area2D) -> void:
	if area and area.is_in_group("boid"):
		print("yum")
		boidsISee.erase(area)
		area.queue_free()
