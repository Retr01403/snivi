extends Area2D

@export var next_scene : String = "res://_Project/Scenes/Nivel2.tscn"

var already_triggered : bool = false
var transition_canvas : CanvasLayer = null

func _ready():
	add_to_group("goal")
	
	# Ensure signal connected
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	
	# Portal pulsing glow
	var light = get_node_or_null("PointLight2D")
	if light:
		var tween = create_tween().set_loops()
		tween.tween_property(light, "energy", 3.5, 1.0).set_trans(Tween.TRANS_SINE)
		tween.tween_property(light, "energy", 1.5, 1.0).set_trans(Tween.TRANS_SINE)
	
	# Sprite pulsing scale
	var sprite = get_node_or_null("GlowSprite")
	if sprite:
		var stween = create_tween().set_loops()
		stween.tween_property(sprite, "scale", Vector2(1.3, 1.3), 1.5).set_trans(Tween.TRANS_SINE)
		stween.tween_property(sprite, "scale", Vector2(0.8, 0.8), 1.5).set_trans(Tween.TRANS_SINE)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not already_triggered:
		already_triggered = true
		_show_level_complete()

func _show_level_complete():
	# Freeze gameplay
	GameManager.game_active = false
	
	# Create transition overlay as CHILD of this node (auto-freed on scene change)
	transition_canvas = CanvasLayer.new()
	transition_canvas.layer = 100
	add_child(transition_canvas)
	
	# Dark background
	var rect = ColorRect.new()
	rect.color = Color(0, 0, 0, 0)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	transition_canvas.add_child(rect)
	
	# "Nivel Completado" label
	var label = Label.new()
	label.text = "¡Nivel Completado!"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 48)
	label.add_theme_color_override("font_color", Color(1, 0.9, 0.3, 1))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 6)
	label.modulate.a = 0.0
	transition_canvas.add_child(label)
	
	# Score sublabel
	var score_label = Label.new()
	score_label.text = "Puntos: " + str(GameManager.score)
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	score_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	score_label.offset_top = 70
	score_label.add_theme_font_size_override("font_size", 28)
	score_label.add_theme_color_override("font_color", Color(0.7, 0.9, 1, 1))
	score_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	score_label.add_theme_constant_override("outline_size", 4)
	score_label.modulate.a = 0.0
	transition_canvas.add_child(score_label)
	
	# Animate: fade in overlay, show text, then change scene
	var tween = create_tween()
	tween.tween_property(rect, "color", Color(0, 0, 0, 0.75), 0.4)
	tween.tween_property(label, "modulate:a", 1.0, 0.3)
	tween.tween_property(score_label, "modulate:a", 1.0, 0.3)
	tween.tween_interval(1.2)
	# Fade out everything before scene change
	tween.tween_property(rect, "color", Color(0, 0, 0, 1.0), 0.3)
	tween.tween_property(label, "modulate:a", 0.0, 0.3)
	tween.tween_property(score_label, "modulate:a", 0.0, 0.3)
	tween.tween_callback(_change_to_next_scene)

func _change_to_next_scene():
	# Clean up overlay explicitly before changing
	if transition_canvas and is_instance_valid(transition_canvas):
		transition_canvas.queue_free()
	GameManager.next_level()
	get_tree().change_scene_to_file(next_scene)
