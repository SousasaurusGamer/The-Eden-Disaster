
extends StaticBody2D

signal jefe_derrotado
signal fase_2_iniciada

# ==========================================
# ESCENA DEL PROYECTIL
# ==========================================

const ESCENA_VENENO = preload(
	"res://scenes/boss/proyectil_venenoso.tscn"
)


# ==========================================
# ESTADISTICAS
# ==========================================

@export var vida_maxima: int = 300

@export_range(0, 7)
var frame_disparo: int = 5

@export var separacion_vertical: float = 50.0


# ==========================================
# POSICIONES DE ANIMACIONES
# ==========================================

@export_group("Posiciones de animaciones")

@export var posicion_f1_idle: Vector2 = Vector2.ZERO
@export var posicion_f1_spit: Vector2 = Vector2.ZERO

@export var posicion_f2_idle: Vector2 = Vector2.ZERO
@export var posicion_f2_spit: Vector2 = Vector2.ZERO

@export var posicion_transformacion: Vector2 = Vector2.ZERO


# ==========================================
# NODOS
# ==========================================

@onready var punto_disparo: Marker2D = $PuntoDisparo

@onready var timer_veneno: Timer = $TemporizadorAtaque

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D


# ==========================================
# SONIDOS DEL JEFE
# ==========================================

@onready var sonido_escupir_fase1: AudioStreamPlayer2D = $SonidoEscupirFase1

@onready var sonido_escupir_fase2: AudioStreamPlayer2D = $SonidoEscupirFase2

# NUEVO: Sonido de transformacion
@onready var sonido_transformacion: AudioStreamPlayer2D = $SonidoTransformacion


# ==========================================
# VARIABLES
# ==========================================

var vida_actual: int

var fase: int = 1

var derrotado: bool = false

var en_ataque: bool = false

var en_transformacion: bool = false

var ya_disparo: bool = false


# ==========================================
# INICIO
# ==========================================

func _ready() -> void:
	add_to_group("enemies")

	vida_actual = vida_maxima

	timer_veneno.one_shot = true
	timer_veneno.stop()

	timer_veneno.timeout.connect(iniciar_ataque)

	animacion.animation_finished.connect(
		_on_animacion_terminada
	)

	animacion.frame_changed.connect(
		_on_frame_cambiado
	)

	animacion.animation_changed.connect(
		ajustar_posicion_animacion
	)

	# Empezar con la animacion quieta
	animacion.speed_scale = 1.0

	animacion.play("f1_idle")

	ajustar_posicion_animacion()

	timer_veneno.start(3.5)

	print("Jefe final activado")
	print("Animacion inicial: ", animacion.animation)
	print("Reproduciendo: ", animacion.is_playing())


# ==========================================
# RECIBIR DANO
# ==========================================

func take_damage(dano: int) -> void:
	if derrotado:
		return

	vida_actual = maxi(vida_actual - dano, 0)

	print("Vida del jefe: ", vida_actual, "/", vida_maxima)

	if vida_actual <= 0:
		morir()
		return

	if vida_actual <= vida_maxima / 2.0 and fase == 1:
		cambiar_fase()


# ==========================================
# CAMBIAR A FASE 2
# ==========================================

func cambiar_fase() -> void:
	if derrotado or en_transformacion:
		return

	fase = 2

	en_transformacion = true
	en_ataque = false
	ya_disparo = false

	# Detener ataques durante la transformacion
	timer_veneno.stop()

	# ======================================
	# NUEVO: SONIDO DE TRANSFORMACION
	# ======================================

	if sonido_transformacion.stream != null:
		sonido_transformacion.play()
		print("EDEN: Sonido de transformacion activado")

	# ======================================
	# ANIMACION DE TRANSFORMACION
	# ======================================

	# Mantener el nombre original de tu animacion
	animacion.play("tranformacion")

	print("FASE 2: la planta se transforma")


# ==========================================
# INICIAR ATAQUE
# ==========================================

func iniciar_ataque() -> void:
	if derrotado or en_transformacion or en_ataque:
		return

	en_ataque = true
	ya_disparo = false

	if fase == 1:
		animacion.play("f1_spit")

	else:
		animacion.play("f2_spit")
		ajustar_posicion_animacion()

	print("Animacion de ataque iniciada")


# ==========================================
# DISPARAR AL ABRIR LA BOCA
# ==========================================

func _on_frame_cambiado() -> void:
	if derrotado or not en_ataque or ya_disparo:
		return

	if animacion.frame == frame_disparo:
		ya_disparo = true

		# Crear proyectiles y reproducir sonido
		disparar_veneno()

		if fase == 2:
			timer_veneno.start(2.5)

		else:
			timer_veneno.start(4.0)


# ==========================================
# TERMINAR ANIMACIONES
# ==========================================

func _on_animacion_terminada() -> void:
	if derrotado:
		return

	if animacion.animation == "tranformacion":
		en_transformacion = false
		en_ataque = false

		animacion.play("f2_idle")

		timer_veneno.start(2.5)

		print("Transformacion completada")

		# Avisar al controlador de musica
		# y a la municion de emergencia
		fase_2_iniciada.emit()

	elif animacion.animation == "f1_spit":
		en_ataque = false
		animacion.play("f1_idle")

	elif animacion.animation == "f2_spit":
		en_ataque = false
		animacion.play("f2_idle")


# ==========================================
# CREAR PROYECTILES VENENOSOS
# ==========================================

func disparar_veneno() -> void:
	if derrotado:
		return

	# Buscar a Steve
	var steve = get_tree().get_first_node_in_group(
		"player"
	)

	if steve == null:
		return

	var velocidad: float = 170.0

	# Fase 1: un proyectil
	var posiciones_y: Array[float] = [0.0]

	# ======================================
	# FASE 2: TRES PROYECTILES
	# ======================================

	if fase == 2:
		velocidad = 230.0

		posiciones_y = [
			-separacion_vertical,
			0.0,
			separacion_vertical
		]

	# ======================================
	# SONIDOS DE LOS ATAQUES
	# ======================================

	if fase == 1:
		# Sonido del ataque de fase 1
		if sonido_escupir_fase1.stream != null:
			sonido_escupir_fase1.play()

			print("Sonido del jefe: FASE 1")

	elif fase == 2:
		# Sonido del ataque monstruoso
		if sonido_escupir_fase2.stream != null:
			sonido_escupir_fase2.play()

			print("Sonido del jefe: FASE 2")

	# ======================================
	# CREAR LOS PROYECTILES
	# ======================================

	# Todos se crean en el mismo instante
	for desplazamiento_y in posiciones_y:

		var bola = ESCENA_VENENO.instantiate()

		get_tree().current_scene.add_child(bola)

		# Posicion vertical de cada proyectil
		bola.global_position = (
			punto_disparo.global_position
			+ Vector2(0, desplazamiento_y)
		)

		# Cada proyectil apunta hacia Steve
		var direccion_disparo = (
			steve.global_position - bola.global_position
		).normalized()

		bola.set("direccion", direccion_disparo)
		bola.set("velocidad", velocidad)

	print(
		"La planta dispara ",
		posiciones_y.size(),
		" proyectiles"
	)


# ==========================================
# DERROTAR AL JEFE
# ==========================================

func morir() -> void:
	if derrotado:
		return

	derrotado = true

	# Detener los ataques venenosos
	timer_veneno.stop()

	# Detener las animaciones
	animacion.stop()

	# Detener el sonido de transformacion
	# si el jefe es derrotado mientras se transforma
	if sonido_transformacion.playing:
		sonido_transformacion.stop()

	# Desactivar la colision del jefe
	collision_layer = 0
	collision_mask = 0

	print("Jefe final derrotado")
	print("La salida del invernadero se ha desbloqueado")

	# Avisar a la puerta para desbloquearla
	# y al controlador de musica para la victoria
	jefe_derrotado.emit()

	# Eliminar al jefe
	queue_free()


# ==========================================
# AJUSTAR POSICION SEGUN LA ANIMACION
# ==========================================

func ajustar_posicion_animacion() -> void:

	match animacion.animation:

		"f1_idle":
			animacion.offset = posicion_f1_idle

		"f1_spit":
			animacion.offset = posicion_f1_spit

		"f2_idle":
			animacion.offset = posicion_f2_idle

		"f2_spit":
			animacion.offset = posicion_f2_spit

		"tranformacion":
			animacion.offset = posicion_transformacion
