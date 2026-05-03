extends CharacterBody2D

@export var speed : float = 60.0
@export var patrol_distance : float = 100.0
@export var chase_distance : float = 250.0

var start_pos : Vector2
var target_pos : Vector2
var moving_to_target : bool = true
var player_ref : Node2D = null
var chase_speed_mult : float = 1.4
var is_chasing : bool = false

@onready var sprite = $Sprite2D
@onready var light = $PointLight2D

# Floating animation
var float_timer : float = 0.0

# Stuck detection
var last_pos : Vector2
var stuck_timer : float = 0.0

func _ready():
	start_pos = global_position
	last_pos = global_position
	target_pos = start_pos + Vector2(patrol_distance, 0)
	
	# Wait one frame so player group is populated
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player_ref = players[0]

func _process(delta):
	# Floating bob effect
	float_timer += delta * 3.0
	if sprite:
		sprite.position.y = sin(float_timer) * 4.0
	
	# Light flickering — more intense when chasing
	if light:
		if is_chasing:
			light.energy = 2.2 + sin(float_timer * 8.0) * 0.8
			light.color = Color(1, 0.1, 0.05, 1)
		else:
			light.energy = 1.5 + sin(float_timer * 5.0) * 0.3
			light.color = Color(1, 0.15, 0.05, 1)
	
	# Sprite visual change when chasing
	if sprite:
		if is_chasing:
			sprite.modulate = Color(1, 0.15, 0.1, 1)
		else:
			sprite.modulate = Color(1, 0.3, 0.2, 1)

func _physics_process(delta):
	if not GameManager.game_active:
		return
	
	var direction = Vector2.ZERO
	var current_speed = speed
	
	# Chase player if close enough
	if player_ref and is_instance_valid(player_ref) and global_position.distance_to(player_ref.global_position) < chase_distance:
		direction = (player_ref.global_position - global_position).normalized()
		current_speed = speed * chase_speed_mult
		is_chasing = true
	else:
		is_chasing = false
		# Normal patrol
		var target = target_pos if moving_to_target else start_pos
		direction = (target - global_position).normalized()
		if global_position.distance_to(target) < 5.0:
			moving_to_target = !moving_to_target
	
	# Stuck detection — if barely moving, reverse patrol direction
	if global_position.distance_to(last_pos) < 0.5:
		stuck_timer += delta
		if stuck_timer > 0.6:
			moving_to_target = !moving_to_target
			target_pos = start_pos + Vector2(0, patrol_distance) # Try vertical patrol
			stuck_timer = 0.0
	else:
		stuck_timer = 0.0
	last_pos = global_position
	
	# Flip sprite based on movement direction
	if sprite and direction.x != 0:
		sprite.flip_h = direction.x < 0
	
	velocity = direction * current_speed
	move_and_slide()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("die"):
			body.die()
