
extends Area2D

@export_file("*.tscn") var destination_scene: String

@export var texto_aviso: String = "PRESS E TO ENTER"

@onready var aviso: Label = get_node_or_null("Aviso") as Label

var player_near: bool = false
var cambiando_escena: bool = false


func _ready() -> void:
	if is_instance_valid(aviso):
		aviso.text = texto_aviso
		aviso.hide()
	else:
		push_warning("Falta el nodo Aviso en " + name)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if not player_near or cambiando_escena:
		return

	if get_tree().paused:
		return

	if Input.is_action_just_pressed("interact"):
		if destination_scene.is_empty():
			push_warning("Falta configurar la escena de destino.")
			return

		# Evitar que se active varias veces
		cambiando_escena = true
		player_near = false

		actualizar_aviso(false)

		# Guardar los datos de Steve
		var player = get_tree().get_first_node_in_group("player")

		if is_instance_valid(player):
			GameState.save_player(player)

		# Cambiar de nivel
		SceneTransition.cambiar_escena(destination_scene)


func _on_body_entered(body: Node2D) -> void:
	if cambiando_escena:
		return

	if body.is_in_group("player"):
		player_near = true
		actualizar_aviso(true)


func _on_body_exited(body: Node2D) -> void:
	if cambiando_escena:
		return

	if body.is_in_group("player"):
		player_near = false
		actualizar_aviso(false)


func actualizar_aviso(mostrar: bool) -> void:
	# No acceder a nodos que ya fueron eliminados
	if not is_instance_valid(aviso):
		return

	if aviso.is_queued_for_deletion():
		return

	aviso.visible = mostrar
