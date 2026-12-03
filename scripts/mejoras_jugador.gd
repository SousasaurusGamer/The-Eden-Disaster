extends Node

# Modificadores de Steve

var cofres_abiertos: Array[String] = []

var vida_extra: int = 0
var vida_actual_guardada: int = -1

var multiplicador_velocidad: float = 1.0

var multiplicador_dano: float = 1.0

var multiplicador_recarga: float = 1.0

var balas_extra_cargador: int = 0

var multiplicador_cadencia: float = 1.0

# Mejoras que Steve ya eligio
var mejoras_obtenidas: Array[int] = []

# ==========================================
# REINICIAR PARTIDA NUEVA
# ==========================================

func reiniciar_mejoras() -> void:
	# Reiniciar estadisticas
	vida_extra = 0
	vida_actual_guardada = -1

	multiplicador_velocidad = 1.0
	multiplicador_dano = 1.0
	multiplicador_recarga = 1.0
	balas_extra_cargador = 0
	multiplicador_cadencia = 1.0

	# Eliminar mejoras obtenidas
	mejoras_obtenidas.clear()

	# Permitir que los cofres vuelvan a aparecer
	cofres_abiertos.clear()

	print("Mejoras y cofres reiniciados para una nueva partida")
