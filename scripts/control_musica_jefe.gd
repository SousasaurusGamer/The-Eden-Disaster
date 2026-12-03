
extends Node

# ==========================================
# CONTROL DE MUSICA DEL JEFE
# THE EDEN DISASTER
# ==========================================

# JEFE
@onready var jefe = $"../JefePlanta"

# MUSICAS DE COMBATE
@onready var musica_fase_1: AudioStreamPlayer = $"../MusicaFase1"
@onready var musica_fase_2: AudioStreamPlayer = $"../MusicaFase2"

# MUSICA DE VICTORIA
@onready var musica_victoria: AudioStreamPlayer = $"../MusicaVictoria"

# VARIABLES
var transicion: Tween
var victoria_activada: bool = false


# ==========================================
# INICIO
# ==========================================

func _ready() -> void:

	# Escuchar las señales del jefe
	jefe.fase_2_iniciada.connect(cambiar_a_fase_2)
	jefe.jefe_derrotado.connect(detener_musica)

	# Asegurar que la victoria no suene al iniciar
	musica_victoria.stop()

	print("Sistema de musica del jefe preparado")


# ==========================================
# CAMBIO A LA SEGUNDA FASE
# ==========================================

func cambiar_a_fase_2() -> void:

	if victoria_activada:
		return

	print("EDEN: Activando musica de fase 2")

	# Cancelar cualquier transicion anterior
	if transicion != null:
		if transicion.is_running():
			transicion.kill()

	# Preparar la segunda musica
	musica_fase_2.volume_db = -40.0
	musica_fase_2.play()

	# Crear transicion suave
	transicion = create_tween()
	transicion.set_parallel(true)

	# Bajar volumen de fase 1
	transicion.tween_property(
		musica_fase_1,
		"volume_db",
		-40.0,
		1.5
	)

	# Subir volumen de fase 2
	transicion.tween_property(
		musica_fase_2,
		"volume_db",
		-6.0,
		1.5
	)

	# Al terminar, detener la primera musica
	transicion.finished.connect(
		finalizar_cambio_fase
	)


# ==========================================
# FINALIZAR CAMBIO DE FASE
# ==========================================

func finalizar_cambio_fase() -> void:

	if victoria_activada:
		return

	musica_fase_1.stop()

	print("EDEN: Musica de fase 2 activada")


# ==========================================
# JEFE DERROTADO - MUSICA DE VICTORIA
# ==========================================

func detener_musica() -> void:

	# Evitar activar la victoria dos veces
	if victoria_activada:
		return

	victoria_activada = true

	print("EDEN: Jefe derrotado")

	# Cancelar transicion pendiente
	if transicion != null:
		if transicion.is_running():
			transicion.kill()

	# Detener las dos musicas de combate
	musica_fase_1.stop()
	musica_fase_2.stop()

	# Reproducir musica de victoria
	if musica_victoria.stream != null:
		musica_victoria.play()
		print("EDEN: Musica de victoria activada")
	else:
		push_warning("Falta la musica de victoria")
