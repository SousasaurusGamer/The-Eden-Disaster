extends Node2D

# ESCENAS
const ESCENA_ESPORA = preload(
	"res://scenes/enemies/enemy_spore.tscn"
)

const CAJA_MUNICION = preload(
	"res://scenes/player/ammo_pickup.tscn"
)

# ESTADISTICAS
@export var max_health: int = 20
@export var attack_damage: int = 10
@export var attack_range: float = 800.0
@export var attack_cooldown: float = 2.0

# PROBABILIDAD DE SOLTAR MUNICION
@export_range(0.0, 1.0, 0.05)
var probabilidad_municion: float = 0.0

# FOTOGRAMA EN QUE SALE LA ESPORA
@export_range(0, 11, 1)
var fotograma_disparo: int = 5

# NODOS
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@onready var pivote_disparo: Node2D = $PivoteDisparo

@onready var punto_disparo: Marker2D = $PivoteDisparo/PuntoDisparo
@onready var sonido_dano: AudioStreamPlayer2D = $SonidoDano
@onready var sonido_muerte: AudioStreamPlayer2D = $SonidoMuerte
@onready var sonido_espora: AudioStreamPlayer2D = $SonidoEspora

# VARIABLES
var health: int = 20
var is_dead: bool = false

var jugador: Node2D = null
var tiempo_espera: float = 0.0

var disparando: bool = false
var espora_lanzada: bool = false


func _ready() -> void:
	add_to_group("enemies")

	health = max_health

	# Conectar señales de animacion
	sprite.frame_changed.connect(
		_on_sprite_frame_changed
	)

	sprite.animation_finished.connect(
		_on_sprite_animation_finished
	)

	# Comenzar quieta
	if sprite.sprite_frames != null:
		if sprite.sprite_frames.has_animation("idle"):
			sprite.play("idle")

	print("Planta lanzadora lista")


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Temporizador de ataque
	tiempo_espera = maxf(
		tiempo_espera - delta,
		0.0
	)

	# Buscar a Steve
	if not is_instance_valid(jugador):
		jugador = get_tree().get_first_node_in_group(
			"player"
		) as Node2D

	if not is_instance_valid(jugador):
		return

	# Mirar hacia Steve
	sprite.flip_h = (
		jugador.global_position.x < global_position.x
	)

	# Apuntar el marcador hacia Steve
	apuntar_a_steve()

	# Distancia hasta Steve
	var distancia: float = global_position.distance_to(
		jugador.global_position
	)

	# Iniciar animacion de ataque
	if distancia <= attack_range:
		if tiempo_espera <= 0.0 and not disparando:
			iniciar_disparo()
			tiempo_espera = attack_cooldown


# APUNTAR HACIA STEVE
func apuntar_a_steve() -> void:
	if not is_instance_valid(jugador):
		return

	var objetivo: Vector2 = (
		jugador.global_position + Vector2(0, -12)
	)

	pivote_disparo.look_at(objetivo)


# INICIAR ANIMACION DE DISPARO
func iniciar_disparo() -> void:
	if is_dead or disparando:
		return

	# Si falta la animacion, disparar normalmente
	if sprite.sprite_frames == null:
		crear_espora()
		return

	if not sprite.sprite_frames.has_animation("shoot"):
		crear_espora()
		return

	disparando = true
	espora_lanzada = false

	sprite.play("shoot")

	print("Planta preparando espora")


# DETECTAR EL FOTOGRAMA DEL DISPARO
func _on_sprite_frame_changed() -> void:
	if is_dead or not disparando:
		return

	if sprite.animation != "shoot":
		return

	if espora_lanzada:
		return

	# Crear proyectil al abrir la boca
	if sprite.frame >= fotograma_disparo:
		espora_lanzada = true
		crear_espora()



# CREAR EL PROYECTIL REAL
func crear_espora() -> void:
	if is_dead:
		return

	if not is_instance_valid(jugador):
		return

	# SONIDO CUANDO LA PLANTA DISPARA
	sonido_espora.play()

	var espora = ESCENA_ESPORA.instantiate()

	get_tree().current_scene.add_child(espora)

	# Posicion real del disparo
	espora.global_position = punto_disparo.global_position

	# Objetivo
	var objetivo: Vector2 = (
		jugador.global_position + Vector2(0, -12)
	)

	# Direccion de la espora
	var direccion: Vector2 = (
		objetivo - espora.global_position
	).normalized()

	espora.set("direction", direccion)
	espora.set("damage", attack_damage)

	print("Planta lanzadora disparo una espora")



# TERMINAR ANIMACION DE ATAQUE
func _on_sprite_animation_finished() -> void:
	if is_dead:
		return

	if sprite.animation == "shoot":

		# Seguridad: nunca perder el disparo
		# si la animacion termina antes del frame elegido
		if not espora_lanzada:
			espora_lanzada = true
			crear_espora()

		disparando = false

		# Volver a la animacion normal
		sprite.play("idle")



# RECIBIR DANO
func take_damage(amount: int) -> void:
	if is_dead or amount <= 0:
		return

	# Reducir la vida de la planta
	health = maxi(health - amount, 0)

	# Reproducir impacto si la planta sobrevive
	if health > 0:
		sonido_dano.play()

	print("Vida de planta lanzadora: ", health)

	if health <= 0:
		die()



# ==========================================
# MORIR - PLANTA LANZADORA
# ==========================================

func die() -> void:
	if is_dead:
		return

	is_dead = true

	print("Planta lanzadora derrotada")

	# Reproducir el sonido sin que se corte
	if sonido_muerte.stream != null:
		# Conservar la posicion del sonido
		sonido_muerte.reparent(
			get_tree().current_scene
		)

		# Eliminar el sonido cuando termine
		sonido_muerte.finished.connect(
			sonido_muerte.queue_free
		)

		sonido_muerte.play()

	# Mantener el sistema de municion
	soltar_municion()

	# Eliminar la planta
	queue_free()



# SOLTAR MUNICION
func soltar_municion() -> void:
	if randf() > probabilidad_municion:
		return

	var caja = CAJA_MUNICION.instantiate()

	get_tree().current_scene.add_child(caja)

	caja.global_position = (
		global_position + Vector2(0, -12)
	)

	print("La planta solto municion")
