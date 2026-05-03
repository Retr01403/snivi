extends Node2D

# Este script gestiona el nivel: spawna coleccionables y detecta la meta
@export var next_scene_path : String = "res://_Project/Scenes/Nivel2.tscn"
@export var collectible_positions : Array[Vector2] = []

func _ready():
	print("Nivel 1 iniciado")
	# Verificar conexión al portal
	var goals = get_tree().get_nodes_in_group("goal")
	print("Portales encontrados: ", goals.size())
	var players = get_tree().get_nodes_in_group("player")
	print("Players encontrados: ", players.size())
