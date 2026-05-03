extends Area2D

@export var value : int = 1
@export var time_bonus : float = 8.0

func _ready():
	body_entered.connect(_on_body_entered)
	# Floating bob effect
	var bob = create_tween().set_loops()
	bob.tween_property(self, "position:y", position.y - 6.0, 0.8).set_trans(Tween.TRANS_SINE)
	bob.tween_property(self, "position:y", position.y + 6.0, 0.8).set_trans(Tween.TRANS_SINE)
	
	# Glow pulse
	var light = get_node_or_null("GlowOuter")
	if light:
		var pulse = create_tween().set_loops()
		pulse.tween_property(light, "texture_scale", 3.5, 0.8).set_trans(Tween.TRANS_SINE)
		pulse.tween_property(light, "texture_scale", 2.0, 0.8).set_trans(Tween.TRANS_SINE)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.add_score(value)
		GameManager.add_time(time_bonus)
		
		# Spawn particles burst at collection point
		_spawn_collect_particles()
		
		queue_free()

func _spawn_collect_particles():
	var particles = CPUParticles2D.new()
	particles.emitting = true
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 15
	particles.lifetime = 0.6
	particles.local_coords = false
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 10.0
	particles.direction = Vector2(0, -1)
	particles.spread = 180.0
	particles.initial_velocity_min = 50.0
	particles.initial_velocity_max = 120.0
	particles.gravity = Vector2(0, 50)
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 6.0
	particles.color = Color(1, 0.95, 0.3, 0.9)
	particles.global_position = global_position
	
	# Add to parent so it persists after this node is freed
	get_parent().add_child(particles)
	
	# Auto-cleanup after particles finish
	var timer = get_tree().create_timer(1.0)
	timer.timeout.connect(func(): 
		if is_instance_valid(particles):
			particles.queue_free()
	)
