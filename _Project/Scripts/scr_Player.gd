extends CharacterBody2D

const SPEED = 250.0
const ACCEL = 1500.0
const FRICTION = 1200.0

@onready var anim = $AnimatedSprite2D
@onready var light = $PointLight2D
@onready var particles = $CPUParticles2D

# UI Nodes
@onready var score_label = $UI_Mobile/HUD/ScoreLabel
@onready var time_label = $UI_Mobile/HUD/TimeLabel
@onready var game_over_panel = $UI_Mobile/GameOver
@onready var btn_restart = $UI_Mobile/GameOver/BtnRestart

# Referencia al joystick
@onready var joystick = $UI_Mobile/VirtualJoystick

var blinking_timer : float = 0.0
var is_dead : bool = false

func _ready():
	add_to_group("player")
	GameManager.light_out.connect(_on_light_out)
	GameManager.score_changed.connect(_on_score_changed)
	btn_restart.pressed.connect(_on_btn_restart_pressed)
	
	# Inicializar UI
	_on_score_changed(GameManager.score)
	game_over_panel.visible = false
	
	# Show level intro
	_show_level_intro()

func _show_level_intro():
	var scene_name = get_tree().current_scene.name
	var level_text = ""
	match scene_name:
		"Nivel1": level_text = "— Nivel 1 —"
		"Nivel2": level_text = "— Nivel 2 —"
		"Nivel3": level_text = "— Nivel 3 —"
		_: return
	
	var intro_canvas = CanvasLayer.new()
	intro_canvas.layer = 50
	add_child(intro_canvas)
	
	var label = Label.new()
	label.text = level_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 56)
	label.add_theme_color_override("font_color", Color(1, 0.9, 0.3, 1))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 8)
	label.modulate.a = 0.0
	intro_canvas.add_child(label)
	
	# Subtitle with hint
	var hint = Label.new()
	hint.text = "Encuentra el portal celeste"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hint.offset_top = 60
	hint.add_theme_font_size_override("font_size", 22)
	hint.add_theme_color_override("font_color", Color(0.6, 0.85, 1, 0.9))
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	hint.add_theme_constant_override("outline_size", 4)
	hint.modulate.a = 0.0
	intro_canvas.add_child(hint)
	
	var tween = create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.4)
	tween.tween_property(hint, "modulate:a", 1.0, 0.3)
	tween.tween_interval(1.5)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_property(hint, "modulate:a", 0.0, 0.4)
	tween.tween_callback(func(): intro_canvas.queue_free())

func _process(delta):
	if not GameManager.game_active:
		return
		
	# Actualizar cronómetro en UI
	var time_int = int(GameManager.current_time)
	time_label.text = "Luz: " + str(time_int) + "s"
	
	# Ajustar el tamaño de la luz según el tiempo restante
	var light_percent = GameManager.current_time / GameManager.max_time
	light.texture_scale = max(light_percent * 2.5, 0.3)
	
	# Partículas proporcionales a la luz
	if particles:
		particles.amount = max(int(light_percent * 20), 3)
	
	# Efecto de parpadeo cuando queda poco tiempo (menos de 10s)
	if GameManager.current_time < 10.0:
		blinking_timer += delta * 12.0
		light.energy = 1.0 + abs(sin(blinking_timer)) * 1.5
		time_label.modulate = Color.RED if int(blinking_timer) % 2 == 0 else Color.WHITE
	else:
		light.energy = 1.5
		time_label.modulate = Color.WHITE

func _physics_process(delta):
	if not GameManager.game_active:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
		move_and_slide()
		return
		
	var direction = Vector2.ZERO
	
	# Joystick input
	if joystick:
		direction = joystick.output_vector
	
	# Keyboard support for testing on PC
	if direction == Vector2.ZERO:
		direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if direction != Vector2.ZERO:
		velocity = velocity.move_toward(direction.normalized() * SPEED, ACCEL * delta)
		
		if abs(direction.x) > abs(direction.y):
			if direction.x > 0:
				anim.play("right")
			else:
				anim.play("left")
		else:
			if direction.y > 0:
				anim.play("down")
			else:
				anim.play("up")
	else:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
		if velocity.length() < 5.0:
			anim.stop()

	move_and_slide()

func _on_light_out():
	if is_dead:
		return
	_show_game_over("¡Se acabó la luz!")

func die():
	if is_dead:
		return
	_show_game_over("¡Atrapado!")

func _show_game_over(reason: String):
	if is_dead:
		return
	is_dead = true
	GameManager.game_active = false
	anim.stop()
	
	# Dim the light
	var tween = create_tween()
	tween.tween_property(light, "energy", 0.1, 0.5)
	tween.tween_property(light, "texture_scale", 0.1, 0.5)
	
	# Update game over label
	var go_label = game_over_panel.get_node_or_null("Label")
	if go_label:
		go_label.text = reason
	
	# Show panel with delay
	tween.tween_interval(0.6)
	tween.tween_callback(func(): game_over_panel.visible = true)

func _on_btn_restart_pressed():
	GameManager.reset_game()
	get_tree().reload_current_scene()

func _on_score_changed(new_score):
	score_label.text = "Puntos: " + str(new_score)
