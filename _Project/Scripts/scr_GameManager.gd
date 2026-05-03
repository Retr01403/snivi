extends Node

signal score_changed(new_score)
signal time_changed(new_time)
signal light_out

var score : int = 0
var max_time : float = 45.0
var current_time : float = 45.0
var game_active : bool = true
var current_level : int = 1

func _ready():
	print("--- GameManager Inicializado ---")

func _process(delta):
	if game_active and current_time > 0:
		current_time -= delta
		time_changed.emit(current_time)
		if current_time <= 0:
			current_time = 0
			game_active = false
			light_out.emit()

func add_score(amount: int):
	score += amount
	score_changed.emit(score)

func add_time(amount: float):
	current_time = min(current_time + amount, max_time)
	time_changed.emit(current_time)

# Called when completing a level — keeps score, resets timer
func next_level():
	current_level += 1
	current_time = max_time
	game_active = true

# Called when player dies/restarts — resets everything
func reset_game():
	score = 0
	current_level = 1
	current_time = max_time
	game_active = true
