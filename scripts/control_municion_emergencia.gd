extends Node

# Caja que aparecera cuando falte municion
@export var escena_caja: PackedScene

# Puntos donde pueden aparecer las cajas
@export var puntos_municion: Node2D

var fase_2_activa: bool = false
var aviso_municion_baja: bool = false
var caja_activa: Node2D = null

func _ready() -> void:
	var jefe = get_parent().get_node_or_null("JefePlanta")

	if jefe == null:
		push_warning("No se encontro JefePlanta")
		return

	jefe.fase_2_iniciada.connect(activar_fase_2)
	jefe.jefe_derrotado.connect(desactivar_municion)


func activar_fase_2() -> void:
	fase_2_activa = true
	print("Sistema de municion de emergencia activado")


func _process(_delta: float) -> void:
	# Solo comprobar durante la segunda fase
	if not fase_2_activa:
		return

	# Buscar a Steve
	var steve = get_tree().get_first_node_in_group("player")

	if steve == null:
		return

	# Sumar cargador y reserva
	var balas_cargador: int = steve.get("ammo")
	var balas_reserva: int = steve.get("municion_reserva")

	var municion_total: int = balas_cargador + balas_reserva

	# Detectar municion baja
	if municion_total <= 12 and not aviso_municion_baja:
		aviso_municion_baja = true

		print("MUNICION DE EMERGENCIA NECESARIA")
		print("Balas totales: ", municion_total)

	# Permitir detectar otra bajada de municion
	elif municion_total > 12:
		aviso_municion_baja = false

	if municion_total <= 12:
		generar_caja_emergencia()


func generar_caja_emergencia() -> void:
	# Evitar varias cajas al mismo tiempo
	if is_instance_valid(caja_activa):
		if not caja_activa.is_queued_for_deletion():
			return

	# Comprobar que tenemos la escena y los puntos
	if escena_caja == null or puntos_municion == null:
		return

	var puntos = puntos_municion.get_children()

	if puntos.is_empty():
		return

	# Elegir una plataforma aleatoria
	var punto = puntos.pick_random() as Marker2D

	if punto == null:
		return

	# Crear la caja
	var caja = escena_caja.instantiate() as Node2D

	if caja == null:
		return

	get_tree().current_scene.add_child(caja)
	caja.global_position = punto.global_position

	caja_activa = caja

	print("Caja de emergencia creada")

func desactivar_municion() -> void:
	fase_2_activa = false
	print("Municion de emergencia desactivada")
	