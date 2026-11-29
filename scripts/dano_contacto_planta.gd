extends Area2D

@export var dano: int = 10
@export var intervalo_dano: float = 1.0

var tiempo_restante: float = 0.0


func _physics_process(delta: float) -> void:
	# Reducir el tiempo entre ataques
	tiempo_restante = maxf(
		tiempo_restante - delta,
		0.0
	)

	if tiempo_restante > 0.0:
		return

	# Detectar a Steve desde cualquier direccion
	for cuerpo in get_overlapping_bodies():

		if cuerpo.is_in_group("player"):

			if cuerpo.has_method("take_damage"):
				cuerpo.take_damage(dano)

				tiempo_restante = intervalo_dano
				break
