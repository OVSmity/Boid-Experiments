extends Area2D

@onready var rayFolder := $rayFolder.get_children()
var boidsISee := []
var predatorsISee := []
var vel := Vector2.ZERO
var speed := 5.0
var screensize : Vector2
var movv := 48


func _ready() -> void:
	screensize = get_viewport_rect().size
	randomize()
	
	
	
func _physics_process(_delta: float) -> void:
	boids()
	checkCollision()
	vel = vel.normalized() * speed
	move()
	rotation = lerp_angle(rotation, vel.angle(), 0.3)
	
	
func boids():
	boidsISee = boidsISee.filter(is_instance_valid)
	if boidsISee:
		var numofBoids := boidsISee.size()
		var avgVel := Vector2.ZERO
		var avgPos := Vector2.ZERO
		var steerAway := Vector2.ZERO
		for boid in boidsISee:
			avgVel += boid.vel
			avgPos += boid.position
			var diff = global_position - boid.global_position
			var dist = diff.length()
			if dist > 0:
				steerAway += diff.normalized() / dist
		avgVel /= numofBoids
		avgPos /= numofBoids
		
		#Alignment 
		vel += (avgVel - vel) * 0.07   #0.02
		#Cohesion
		vel += (avgPos - global_position).normalized() * 0.8    #0.5
		#Separation 
		vel += steerAway * movv * 0.04   #0.01
	if predatorsISee:
		var numofPredators := predatorsISee.size()
		var fleeVector := Vector2.ZERO
		for predator in predatorsISee:
			var diff = global_position - predator.global_position
			var dist = diff.length()
			if dist > 0:
				# Stronger force for closer predators
				fleeVector += diff.normalized() / dist
				# Add flee vector to velocity
				vel += fleeVector * movv * 5  # tweak multiplier for effect
	
func checkCollision():
	boidsISee = boidsISee.filter(is_instance_valid)
	for ray in rayFolder:
		var r: RayCast2D = ray
		if r.is_colliding():
			var collider = r.get_collider()
			if collider and r.get_collider().is_in_group("blocks"):
				var magi := 100 / (r.get_collision_point() - global_position).length_squared()
				var collision_point = r.get_collision_point()
				vel -= (collision_point - global_position).normalized() * magi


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
		area.connect("tree_exited", Callable(self, "_on_boid_removed").bind(area))
	if area != self and area.is_in_group("predator"):
		predatorsISee.append(area)


func _on_vision_area_area_exited(area: Area2D) -> void:
	if area:
		boidsISee.erase(area)
		predatorsISee.erase(area)

func _on_boid_removed(boid: Area2D) -> void:
	boidsISee.erase(boid)

func _on_body_entered(body: Node2D) -> void:
	if body:
		pass
