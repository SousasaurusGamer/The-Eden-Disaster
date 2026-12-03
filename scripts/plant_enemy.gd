extends CharacterBody2D

# ESCENAS
const CAJA_MUNICION = preload(
	"res://scenes/player/ammo_pickup.tscn"
)

# MUNICION
@export_range(0.0, 1.0, 0.05)
var probabilidad_municion: float = 0.80

# ESTADISTICAS
@export var max_health: int = 40
@export var move_speed: float = 65.0
@export var attack_range: float = 36.0
@export var attack_damage: int = 10
@export var attack_cooldown: float = 1.0

# FOTOGRAMA EN QUE LAS ESPINAS HACEN DANO
@export_range(0, 9, 1)
var fotograma_golpe: int = 5

# NODOS
@onready var sprite: AnimatedSprite2D = (
	$ControlAnimaciones/AnimatedSprite2D
)

@onready var area_dano: Area2D = $AreaDano
@onready var sonido_dano: AudioStreamPlayer2D = $SonidoDano
@onready var sonido_muerte: AudioStreamPlayer2D = $SonidoMuerte
@onready var sonido_espinas: AudioStreamPlayer2D = $SonidoEspinas


# VARIABLES
var health: int
var attack_timer: float = 0.0
var player: CharacterBody2D = null
var derrotado: bool = false

var atacando: bool = false
var golpe_aplicado: bool = false


func _ready() -> void:
	add_to_group("enemies")

	health = max_health

	player = get_tree().get_first_node_in_group(
		"player"
	) as CharacterBody2D

	# Detectar los fotogramas de las animaciones
	sprite.frame_changed.connect(
		_on_sprite_frame_changed
	)

	sprite.animation_finished.connect(
		_on_sprite_animation_finished
	)

	# Comenzar con el movimiento normal
	if sprite.sprite_frames != null:
		if sprite.sprite_frames.has_animation("idle"):
			sprite.play("idle")

	print("Planta terrestre lista")


func _physics_process(delta: float) -> void:
	if derrotado:
		return

	# Reducir temporizador
	attack_timer = maxf(
		attack_timer - delta,
		0.0
	)

	# Aplicar gravedad
	if not is_on_floor():
		velocity += get_gravity() * delta

	velocity.x = 0.0

	# Buscar a Steve
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group(
			"player"
		) as CharacterBody2D

	if is_instance_valid(player):

		var distance_x: float = (
			player.global_position.x - global_position.x
		)

		# Perseguir a Steve mientras no ataca
		if not atacando:
			if absf(distance_x) > attack_range:
				velocity.x = signf(distance_x) * move_speed

	move_and_slide()

	# Detectar contacto desde cualquier direccion
	if not atacando and attack_timer <= 0.0:
		if steve_tocando_espinas():
			iniciar_ataque()


# COMPROBAR CONTACTO CON STEVE
func steve_tocando_espinas() -> bool:
	for body in area_dano.get_overlapping_bodies():
		if body.is_in_group("player"):
			return true

	return false


# INICIAR ANIMACION DE ATAQUE
func iniciar_ataque() -> void:
	if derrotado or atacando:
		return

	atacando = true
	golpe_aplicado = false

	attack_timer = attack_cooldown

	# Si falta el sprite, aplicar dano normal
	if sprite.sprite_frames == null:
		aplicar_golpe_espinas()
		atacando = false
		return

	if not sprite.sprite_frames.has_animation("spikes"):
		aplicar_golpe_espinas()
		atacando = false
		return

	# Reproducir expansion desde el primer fotograma
	sprite.play("spikes")
	sprite.set_frame_and_progress(0, 0.0)

	print("Planta expandiendo espinas")


# DETECTAR EL FOTOGRAMA DE ATAQUE
func _on_sprite_frame_changed() -> void:
	if derrotado or not atacando:
		return

	if sprite.animation != "spikes":
		return

	if golpe_aplicado:
		return

	# Las espinas alcanzan su extension peligrosa
	if sprite.frame >= fotograma_golpe:
		aplicar_golpe_espinas()



# APLICAR DANO
func aplicar_golpe_espinas() -> void:
	if golpe_aplicado:
		return

	golpe_aplicado = true

	# Reproducir sonido al extender las espinas
	sonido_espinas.play()

	# Revisar jugadores dentro del area
	for body in area_dano.get_overlapping_bodies():

		if not body.is_in_group("player"):
			continue

		if body.has_method("take_damage"):
			body.take_damage(attack_damage)

			print("Espinas golpearon a Steve")



# TERMINAR ANIMACION DE ATAQUE
func _on_sprite_animation_finished() -> void:
	if derrotado:
		return

	if sprite.animation == "spikes":
		atacando = false
		golpe_aplicado = false

		# Volver a su movimiento normal
		sprite.play("idle")


# ==========================================
# SOLTAR MUNICION
# ==========================================

func soltar_municion() -> void:
	if randf() > probabilidad_municion:
		return

	# Crear la caja de municion
	var caja = CAJA_MUNICION.instantiate()

	# Guardar la posicion donde murio el enemigo
	var posicion_caja: Vector2 = (
		global_position + Vector2(0, -12)
	)

	# Agregar la caja cuando termine el proceso de fisica
	get_tree().current_scene.call_deferred(
		"add_child",
		caja
	)

	# Colocarla en su posicion despues de agregarla
	caja.set_deferred(
		"global_position",
		posicion_caja
	)

	print("El enemigo solto municion")



# ==========================================
# RECIBIR DANO
# ==========================================

func take_damage(amount: int) -> void:
	if derrotado or amount <= 0:
		return

	# Reducir la vida
	health -= amount

	# Reproducir sonido de impacto
	if health > 0:
		sonido_dano.play()

	print("Vida del enemigo: ", health)

	if health <= 0:
		die()



# ==========================================
# MORIR
# ==========================================

func die() -> void:
	if derrotado:
		return

	derrotado = true

	print("Enemigo derrotado")

	# Reproducir el sonido de muerte
	if sonido_muerte.stream != null:

		# Separar el sonido del enemigo
		# para que no desaparezca con el
		sonido_muerte.reparent(
			get_tree().current_scene
		)

		# Eliminar el reproductor al terminar
		sonido_muerte.finished.connect(
			sonido_muerte.queue_free
		)

		sonido_muerte.play()

	# Soltar municion normalmente
	soltar_municion()

	# Eliminar la planta
	queue_free()
