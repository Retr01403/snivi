extends Control

@onready var base = $Base
@onready var knob = $Knob

var max_length : float = 60.0 
var is_dragging : bool = false
var output_vector : Vector2 = Vector2.ZERO

func _ready():
	# Posicionamos el joystick en la esquina inferior izquierda
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_KEEP_SIZE, 50)
	position += Vector2(50, -50)
	
	# Centramos el knob en la base
	_center_knob()

func _center_knob():
	knob.position = (base.size / 2.0) - (knob.size / 2.0)

func _input(event):
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		var event_pos = event.position - base.global_position
		if event.pressed and event_pos.length() <= max_length * 2.0:
			is_dragging = true
		elif not event.pressed:
			is_dragging = false
			output_vector = Vector2.ZERO
			_center_knob()

	if (event is InputEventMouseMotion or event is InputEventScreenDrag) and is_dragging:
		var center = base.size / 2.0
		var delta = event.position - base.global_position - center
		
		if delta.length() <= max_length:
			knob.position = center + delta - (knob.size / 2.0)
			output_vector = delta / max_length
		else:
			knob.position = center + (delta.normalized() * max_length) - (knob.size / 2.0)
			output_vector = delta.normalized()
