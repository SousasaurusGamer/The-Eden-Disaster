extends StaticBody2D

const ESCENA_VENENO = preload("res://scenes/boss/proyectil_venenoso.tscn")
const VICTORY_SCENE = preload("res://scenes/ui/pantalla_victoria.tscn")

@export var vida_maxima: int = 300
@export_range(0, 7) var frame_disparo: int = 5
@export var separacion_vertical: float = 50.0


@onready var punto_disparo: Marker2D = $PuntoDisparo
@onready var timer_veneno: Timer = $TemporizadorAtaque
@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D

var vida_actual: int
var fase: int = 1
var derrotado: bool = false
var en_ataque: bool = false
var en_transformacion: bool = false
var ya_disparo: bool = false


func _ready() -> void:
	add_to_group("enemies")

	vida_actual = vida_maxima

	timer_veneno.one_shot = true
	timer_veneno.stop()

	timer_veneno.timeout.connect(iniciar_ataque)
	animacion.animation_finished.connect(_on_animacion_terminada)
	animacion.frame_changed.connect(_on_frame_cambiado)

	# EMPEZAR CON LA ANIMACION QUIETA
	animacion.speed_scale = 1.0
	animacion.play("f1_idle")

	timer_veneno.start(3.5)

	print("Jefe final activado")
	print("Animacion inicial: ", animacion.animation)
	print("Reproduciendo: ", animacion.is_playing())


# RECIBIR DANO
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


# CAMBIAR A FASE 2
func cambiar_fase() -> void:
	if derrotado or en_transformacion:
		return

	fase = 2
	en_transformacion = true
	en_ataque = false
	ya_disparo = false

	timer_veneno.stop()

	animacion.play("tranformacion")

	print("FASE 2: la planta se transforma")


# INICIAR ATAQUE
func iniciar_ataque() -> void:
	if derrotado or en_transformacion or en_ataque:
		return

	en_ataque = true
	ya_disparo = false

	if fase == 1:
		animacion.play("f1_spit")
	else:
		animacion.play("f2_spit")

	print("Animacion de ataque iniciada")


# DISPARAR AL ABRIR LA BOCA
func _on_frame_cambiado() -> void:
	if derrotado or not en_ataque or ya_disparo:
		return

	if animacion.frame == frame_disparo:
		ya_disparo = true
		disparar_veneno()

		if fase == 2:
			timer_veneno.start(2.5)
		else:
			timer_veneno.start(4.0)


# TERMINAR ANIMACIONES
func _on_animacion_terminada() -> void:
	if derrotado:
		return

	if animacion.animation == "tranformacion":
		en_transformacion = false
		en_ataque = false

		animacion.play("f2_idle")
		timer_veneno.start(2.5)

		print("Transformacion completada")

	elif animacion.animation == "f1_spit":
		en_ataque = false
		animacion.play("f1_idle")

	elif animacion.animation == "f2_spit":
		en_ataque = false
		animacion.play("f2_idle")


# CREAR PROYECTIL VENENOSO

func disparar_veneno() -> void:
	if derrotado:
		return

	var steve = get_tree().get_first_node_in_group("player")

	if steve == null:
		return

	var velocidad: float = 170.0

	# Fase 1: un proyectil
	var posiciones_y: Array[float] = [0.0]

	# Fase 2: tres proyectiles verticales
	if fase == 2:
		velocidad = 230.0

		posiciones_y = [
			-separacion_vertical,
			0.0,
			separacion_vertical
		]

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

	print("La planta dispara ", posiciones_y.size(), " proyectiles")

# DERROTAR AL JEFE
func morir() -> void:
	if derrotado:
		return

	derrotado = true
	timer_veneno.stop()
	animacion.stop()

	print("Jefe final derrotado")

	var pantalla_victoria = VICTORY_SCENE.instantiate()
	get_tree().current_scene.add_child(pantalla_victoria)

	queue_free()
