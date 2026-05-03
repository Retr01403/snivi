extends Control

@onready var musica_fondo = $AudioStreamPlayer2D
func _on_btn_jugar_pressed():
	# Por ahora imprimimos en consola. 
	# Más adelante aquí cargaremos la escena del nivel 1.
	print("¡Iniciando el juego!")
	var error = get_tree().change_scene_to_file("res://_Project/Scenes/Nivel1.tscn")
	if error != OK:
		print("Error al cambiar escena: ", error)

func _on_btn_creditos_pressed():
	print("Abriendo créditos...")

func _on_btn_musica_toggled(esta_presionado):
	if esta_presionado:
		# El botón está en estado Presionado 
		# Ponemos en silencio
		musica_fondo.stream_paused = true
	else:
		# El botón vuelve a estado Normal
		# Reanudamos la música
		musica_fondo.stream_paused = false
