extends Area2D

const CITY_SCENE = "res://scenes/levels/city.tscn"

@onready var aviso: Label = $Aviso

var player_near: bool = false


func _ready() -> void:
	# Ocultar el aviso al comenzar
	aviso.hide()

	# Detectar cuando Steve se acerca o se aleja
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact"):
		print("Steve sale del laboratorio")

		player_near = false

		# Ocultar el aviso al salir
		aviso.hide()

		var player = get_tree().get_first_node_in_group("player")

		if player != null:
			GameState.save_player(player)

		SceneTransition.cambiar_escena(CITY_SCENE)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = true

		# Mostrar aviso cuando Steve este cerca
		aviso.show()

		print("Presiona E para salir del laboratorio")


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = false

		# Ocultar aviso cuando Steve se aleje
		aviso.hide()
