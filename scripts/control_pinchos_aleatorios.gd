extends Node2D

const ESCENA_PINCHOS = preload(
	"res://scenes/boss/pinchos_suelo.tscn"
)

@export var jefe: Node2D

@export var limite_izquierdo: float = 100.0
@export var limite_derecho: float = 1100.0
@export var altura_suelo: float = 590.0

@onready var timer: Timer = $TimerAleatorio


func _ready() -> void:
	buscar_jefe()

	timer.one_shot = true
	timer.timeout.connect(crear_ataque_aleatorio)

	# Los cuatro controladores empiezan a los 3 segundos
	timer.start(3.0)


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


func crear_ataque_aleatorio() -> void:
	buscar_jefe()

	if not puede_atacar():
		timer.stop()
		return

	# Elegir una posicion aleatoria
	var posicion_x: float = randf_range(
		limite_izquierdo,
		limite_derecho
	)

	# Crear pinchos
	var ataque = ESCENA_PINCHOS.instantiate()

	get_tree().current_scene.add_child(ataque)

	ataque.global_position = Vector2(
		posicion_x,
		altura_suelo
	)

	print(name, " creo pinchos en X: ", posicion_x)

	# Repetir cada 5 segundos
	timer.start(5.0)


func _process(_delta: float) -> void:
	if is_instance_valid(jefe):
		if jefe.get("fase") != 1 or jefe.get("derrotado") == true:
			timer.stop()
			set_process(false)
