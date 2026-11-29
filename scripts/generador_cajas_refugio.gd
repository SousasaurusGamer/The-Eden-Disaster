
extends Node2D

const CAJA_MUNICION = preload(
	"res://scenes/player/ammo_pickup.tscn"
)

const MUNICION_OBJETIVO: int = 48
const BALAS_POR_CAJA: int = 12
const SEPARACION: float = 36.0


func _ready() -> void:
	call_deferred("generar_cajas")


func generar_cajas() -> void:
	var steve = get_tree().get_first_node_in_group("player")
	var marcus: Node2D = get_parent().get_node("Marcus") as Node2D

	if not is_instance_valid(steve):
		push_warning("No se encontro a Steve en el refugio.")
		return

	# Sumar cargador y reserva
	var total_actual: int = (
		steve.ammo + steve.municion_reserva
	)

	# Calcular las balas que faltan para llegar a 48
	var balas_faltantes: int = maxi(
		MUNICION_OBJETIVO - total_actual,
		0
	)

	var numero_caja: int = 0

	while balas_faltantes > 0:
		# Maximo 12 balas por caja
		var cantidad: int = mini(
			balas_faltantes,
			BALAS_POR_CAJA
		)

		var caja = CAJA_MUNICION.instantiate()

		# CORRECCION: usar ammo_amount
		caja.set("ammo_amount", cantidad)

		get_tree().current_scene.add_child(caja)

		# Colocar las cajas junto al generador
		caja.global_position = marcus.global_position + Vector2(
			40,
			-8 - numero_caja * SEPARACION
		)
		balas_faltantes -= cantidad
		numero_caja += 1

	print("Municion de Steve al entrar: ", total_actual)
	print("Cajas generadas: ", numero_caja)
