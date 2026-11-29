extends Node2D

const ESCENA_PINCHOS = preload(
	"res://scenes/boss/pinchos_suelo.tscn"
)

@export var jefe: Node2D

@export var limite_izquierdo: float = 60.0
@export var limite_derecho: float = 1092.0
@export var altura_suelo: float = 590.0
@export var intervalo: float = 2.5

@onready var timer_ataques: Timer = $TimerAtaques


func _ready() -> void:
	buscar_jefe()

	timer_ataques.one_shot = true
	timer_ataques.timeout.connect(lanzar_ataque)
	timer_ataques.start(2.0)


func buscar_jefe() -> void:
	if is_instance_valid(jefe):
		return

	var escena = get_tree().current_scene

	if escena != null:
		jefe = escena.get_node_or_null("JefePlanta") as Node2D


func puede_atacar() -> bool:
	if not is_instance_valid(jefe):
		return false

	if jefe.get("derrotado") == true:
		return false

	return jefe.get("fase") == 1


func lanzar_ataque() -> void:
	buscar_jefe()

	if not puede_atacar():
		timer_ataques.stop()
		return

	var steve = get_tree().get_first_node_in_group("player")

	if steve != null:
		var posicion_x: float = clampf(
			steve.global_position.x,
			limite_izquierdo,
			limite_derecho
		)

		var ataque = ESCENA_PINCHOS.instantiate()

		get_tree().current_scene.add_child(ataque)

		ataque.global_position = Vector2(
			posicion_x,
			altura_suelo
		)

		print("Pinchos dirigidos a Steve")

	timer_ataques.start(intervalo)


func _process(_delta: float) -> void:
	if is_instance_valid(jefe):
		if jefe.get("fase") != 1 or jefe.get("derrotado") == true:
			timer_ataques.stop()
			set_process(false)
