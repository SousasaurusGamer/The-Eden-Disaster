
extends CharacterBody2D

# ==========================================
# NODOS
# ==========================================

@onready var golpe_visual: ColorRect = $AttackHitbox/GolpeVisual
@onready var golpe_colision: CollisionShape2D = $AttackHitbox/CollisionShape2D
@onready var visual: Node2D = $Visual
@onready var weapon_pivot: Node2D = $WeaponPivot
@onready var brazo_pistola: Sprite2D = $WeaponPivot/BrazoPistola
@onready var sprite: AnimatedSprite2D = $Visual/AnimatedSprite2D
@onready var muzzle: Marker2D = $WeaponPivot/Muzzle


# ==========================================
# CONFIGURACION
# ==========================================

@export var max_health: int = 100
@export var max_ammo: int = 24
@export var reserva_maxima: int = 96
@export var intervalo_disparo: float = 0.5

const BULLET_SCENE = preload("res://scenes/player/bullet.tscn")
const DEFEAT_SCENE = preload("res://scenes/ui/pantalla_derrota.tscn")

const VIDA_BASE: int = 100
const RECARGA_BASE: float = 2.0


# ==========================================
# MOVIMIENTO
# ==========================================

const SPEED = 300.0
const JUMP_FORCE = -600.0

const CHARGE_TIME = 0.8
const CHARGED_AMMO_COST = 3


# ==========================================
# RODADA
# ==========================================

const ROLL_SPEED = 330.0
const ROLL_DURATION = 0.57
const ROLL_COOLDOWN = 0.85


# ==========================================
# ATAQUE CUERPO A CUERPO
# ==========================================

const ATTACK_DAMAGE = 10
const ATAQUE_DURACION = 0.15
const ATAQUE_RECARGA = 0.4


# ==========================================
# VARIABLES DE MOVIMIENTO
# ==========================================

var facing_direction: float = 1.0
var roll_direction: float = 1.0
var roll_time: float = 0.0
var roll_cooldown: float = 0.0


# ==========================================
# VARIABLES DE ATAQUE
# ==========================================

var ataque_tiempo: float = 0.0
var ataque_recarga: float = 0.0
var enemigos_golpeados: Array[Node2D] = []


# ==========================================
# VIDA Y MUNICION
# ==========================================

var health: int = 100
var is_dead: bool = false

var ammo: int = 12
var municion_reserva: int = 0
var recargando: bool = false

var charge_time: float = 0.0
var is_charging: bool = false
var tiempo_disparo: float = 0.0

var reproduciendo_disparo: bool = false


# ==========================================
# MEJORAS
# ==========================================

var vida_maxima_mejorada: int = 100
var recarga_mejorada: float = 2.0
var multiplicador_dano: float = 1.0


# ==========================================
# INICIO
# ==========================================

func _ready() -> void:
	add_to_group("player")

	# Conectar animaciones de Steve
	sprite.animation_finished.connect(
		_on_sprite_animation_finished
	)

	# Aplicar mejoras
	aplicar_mejoras()

	if GameState.has_saved_stats:
		health = clampi(
			GameState.health,
			1,
			max_health
		)

		ammo = clampi(
			GameState.ammo,
			0,
			max_ammo
		)

		municion_reserva = clampi(
			GameState.municion_reserva,
			0,
			reserva_maxima
		)
	else:
		health = max_health
		ammo = max_ammo
		municion_reserva = 0

	print("Vida de Steve: ", health, "/", max_health)
	print("Municion de Steve: ", ammo)
	print("Municion de reserva: ", municion_reserva)
	print("Multiplicador de dano: ", multiplicador_dano)
	print("Tiempo de recarga: ", recarga_mejorada)

	# Animacion inicial
	if sprite.sprite_frames != null:
		if sprite.sprite_frames.has_animation("idle"):
			sprite.play("idle")


# ==========================================
# PROCESAMIENTO PRINCIPAL
# ==========================================

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Tiempo entre disparos
	tiempo_disparo = maxf(
		tiempo_disparo - delta,
		0.0
	)

	# Temporizadores de rodada
	var estaba_rodando: bool = roll_time > 0.0

	roll_time = maxf(roll_time - delta, 0.0)
	roll_cooldown = maxf(roll_cooldown - delta, 0.0)

	if estaba_rodando and roll_time <= 0.0:
		set_enemy_collision_ignored(false)

	# Gravedad
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Salto
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_FORCE

	# Movimiento horizontal
	var direction: float = Input.get_axis(
		"move_left",
		"move_right"
	)

	# Mirar hacia el mouse
	if roll_time <= 0.0:
		var mouse_position: Vector2 = get_global_mouse_position()

		if mouse_position.x > global_position.x:
			facing_direction = 1.0

		elif mouse_position.x < global_position.x:
			facing_direction = -1.0

	# ======================================
	# INICIAR RODADA
	# ======================================

	if Input.is_action_just_pressed("roll") \
	and is_on_floor() \
	and roll_cooldown <= 0.0 \
	and roll_time <= 0.0:

		roll_time = ROLL_DURATION
		roll_cooldown = ROLL_COOLDOWN

		# Interrumpir la animacion de disparo
		reproduciendo_disparo = false

		# Determinar direccion de la rodada
		if absf(direction) > 0.01:
			roll_direction = signf(direction)
		else:
			roll_direction = facing_direction

		# Reproducir animacion de rodar
		if sprite.sprite_frames != null:
			if sprite.sprite_frames.has_animation("roll"):
				sprite.stop()
				sprite.play("roll")

		set_enemy_collision_ignored(true)

		print("Rodando en direccion: ", roll_direction)

	# ======================================
	# APLICAR MOVIMIENTO
	# ======================================

	if roll_time > 0.0:
		velocity.x = roll_direction * ROLL_SPEED
		visual.scale.x = roll_direction

	else:
		velocity.x = direction * SPEED
		visual.scale.x = facing_direction

	# ======================================
	# APUNTAR HACIA EL MOUSE
	# ======================================

	var posicion_mouse: Vector2 = get_global_mouse_position()

	weapon_pivot.look_at(posicion_mouse)

	brazo_pistola.flip_v = (
		posicion_mouse.x < weapon_pivot.global_position.x
	)

	# ======================================
	# ATAQUE CUERPO A CUERPO
	# ======================================

	ataque_tiempo = maxf(
		ataque_tiempo - delta,
		0.0
	)

	ataque_recarga = maxf(
		ataque_recarga - delta,
		0.0
	)

	if Input.is_action_just_pressed("attack_melee") \
	and ataque_recarga <= 0.0 \
	and roll_time <= 0.0:

		ataque_tiempo = ATAQUE_DURACION
		ataque_recarga = ATAQUE_RECARGA

		golpe_colision.position.x = 28.0 * facing_direction
		golpe_visual.position.x = golpe_colision.position.x - 14.0

		enemigos_golpeados.clear()

		print("Steve esta atacando")

	golpe_visual.visible = ataque_tiempo > 0.0

	if ataque_tiempo > 0.0:
		deal_damage()

	# ======================================
	# CARGAR DISPARO
	# ======================================

	if Input.is_action_just_pressed("shoot") \
	and roll_time <= 0.0 \
	and not recargando \
	and tiempo_disparo <= 0.0 \
	and (ammo > 0 or municion_reserva > 0):

		is_charging = true
		charge_time = 0.0

	if is_charging and Input.is_action_pressed("shoot"):
		charge_time += delta

	# Disparar al soltar el boton
	if Input.is_action_just_released("shoot") and is_charging:
		is_charging = false

		if roll_time <= 0.0:
			var charged: bool = charge_time >= CHARGE_TIME
			shoot(charged)

		charge_time = 0.0

	# Movimiento fisico
	move_and_slide()

	# Animaciones
	actualizar_animaciones()


# ==========================================
# DANO CUERPO A CUERPO
# ==========================================

func deal_damage() -> void:
	var cuerpos = $AttackHitbox.get_overlapping_bodies()

	for body in cuerpos:
		if body == self:
			continue

		if body.is_in_group("enemies") \
		and body.has_method("take_damage") \
		and not enemigos_golpeados.has(body):

			enemigos_golpeados.append(body)

			body.take_damage(
				calcular_dano_mejorado(ATTACK_DAMAGE)
			)

			print("Enemigo golpeado: ", body.name)


# ==========================================
# COLISIONES DURANTE LA RODADA
# ==========================================

func set_enemy_collision_ignored(ignored: bool) -> void:
	for node in get_tree().get_nodes_in_group("enemies"):

		if node is PhysicsBody2D:
			var enemy: PhysicsBody2D = node

			if ignored:
				add_collision_exception_with(enemy)
				enemy.add_collision_exception_with(self)

			else:
				remove_collision_exception_with(enemy)
				enemy.remove_collision_exception_with(self)


# ==========================================
# RECIBIR DANO
# ==========================================

func take_damage(amount: int) -> void:
	if is_dead:
		return

	# Invulnerabilidad durante la rodada
	if roll_time > 0.0:
		print("Steve esquivo el ataque")
		return

	health = maxi(health - amount, 0)

	print("Vida de Steve: ", health, "/", max_health)

	if health <= 0:
		is_dead = true

		print("Steve ha muerto")

		GameState.has_saved_stats = false

		var pantalla_derrota = DEFEAT_SCENE.instantiate()

		get_tree().current_scene.add_child(
			pantalla_derrota
		)


# ==========================================
# DISPARAR
# ==========================================

func shoot(charged: bool = false) -> void:
	if recargando or tiempo_disparo > 0.0:
		return

	if ammo <= 0:
		recargar_automaticamente()
		return

	if charged and ammo < CHARGED_AMMO_COST:
		charged = false

	# Crear bala
	var bullet = BULLET_SCENE.instantiate()

	get_tree().current_scene.add_child(bullet)

	bullet.global_position = muzzle.global_position

	# Direccion del disparo
	var direccion_disparo: Vector2 = (
		get_global_mouse_position() - muzzle.global_position
	).normalized()

	bullet.direction = direccion_disparo

	bullet.global_rotation = direccion_disparo.angle()

	# Disparo cargado
	if charged:
		bullet.damage = calcular_dano_mejorado(30)
		bullet.speed = 450.0
		bullet.scale = Vector2(1.8, 1.8)

		ammo -= CHARGED_AMMO_COST

		print("Disparo cargado!")

	# Disparo normal
	else:
		bullet.damage = calcular_dano_mejorado(10)

		ammo -= 1

		print("Disparo normal")

	# Animacion de Steve disparando
	reproducir_animacion_disparo()

	# Tiempo entre disparos
	tiempo_disparo = intervalo_disparo

	print("Municion restante: ", ammo)
	print("Proximo disparo en: ", intervalo_disparo, " segundos")

	if ammo == 0:
		recargar_automaticamente()


# ==========================================
# RECOGER MUNICION
# ==========================================

func add_ammo(amount: int) -> bool:
	if amount <= 0:
		return false

	var municion_anterior: int = ammo + municion_reserva

	# Llenar cargador
	var espacio_cargador: int = max_ammo - ammo

	var cantidad_cargador: int = mini(
		amount,
		espacio_cargador
	)

	ammo += cantidad_cargador

	# Guardar sobrante
	var sobrante: int = amount - cantidad_cargador

	var espacio_reserva: int = reserva_maxima - municion_reserva

	var cantidad_reserva: int = mini(
		sobrante,
		espacio_reserva
	)

	municion_reserva += cantidad_reserva

	print("Cargador: ", ammo, "/", max_ammo)
	print("Reserva: ", municion_reserva, "/", reserva_maxima)

	return ammo + municion_reserva > municion_anterior


# ==========================================
# RECARGA AUTOMATICA
# ==========================================

func recargar_automaticamente() -> void:
	if recargando:
		return

	if ammo > 0 or municion_reserva <= 0:
		return

	if is_dead:
		return

	recargando = true

	print("Steve esta recargando...")

	await get_tree().create_timer(recarga_mejorada).timeout

	if not is_inside_tree() or is_dead:
		return

	var cantidad: int = mini(
		max_ammo - ammo,
		municion_reserva
	)

	ammo += cantidad
	municion_reserva -= cantidad

	recargando = false

	print("Recarga terminada")
	print("Balas principales: ", ammo, "/", max_ammo)
	print("Balas guardadas: ", municion_reserva)


# ==========================================
# APLICAR MEJORAS
# ==========================================

func aplicar_mejoras() -> void:
	# Mejoras de vida
	vida_maxima_mejorada = VIDA_BASE + GameState.mejoras_vida * 10

	max_health = vida_maxima_mejorada

	# Mejoras de dano
	multiplicador_dano = 1.0 + GameState.mejoras_dano * 0.05

	# Mejoras de recarga
	recarga_mejorada = RECARGA_BASE - GameState.mejoras_recarga * 0.1


func calcular_dano_mejorado(dano_base: int) -> int:
	return roundi(dano_base * multiplicador_dano)


# ==========================================
# SISTEMA DE ANIMACIONES DE STEVE
# ==========================================

func actualizar_animaciones() -> void:
	if is_dead:
		return

	if sprite.sprite_frames == null:
		return

	# PRIORIDAD 1: RODADA
	if roll_time > 0.0:

		if sprite.sprite_frames.has_animation("roll"):
			if sprite.animation != "roll":
				sprite.play("roll")

		return

	# No interrumpir disparo
	if reproduciendo_disparo:
		return

	var nueva_animacion: String = "idle"

	# Saltar
	if not is_on_floor():
		nueva_animacion = "jump"

	# Correr o retroceder
	elif absf(velocity.x) > 5.0:

		if velocity.x * facing_direction < 0.0:
			nueva_animacion = "run_back"
		else:
			nueva_animacion = "run"

	# Verificar que existe
	if not sprite.sprite_frames.has_animation(nueva_animacion):
		return

	if sprite.animation != nueva_animacion:
		sprite.play(nueva_animacion)

	elif not sprite.is_playing() and nueva_animacion != "jump":
		sprite.play(nueva_animacion)


# ==========================================
# ANIMACION DE DISPARO
# ==========================================

func reproducir_animacion_disparo() -> void:
	if sprite.sprite_frames == null:
		return

	if roll_time > 0.0:
		return

	if not sprite.sprite_frames.has_animation("shoot"):
		push_warning("Falta la animacion shoot")
		return

	reproduciendo_disparo = true

	sprite.stop()
	sprite.play("shoot")


# ==========================================
# FINALIZAR ANIMACIONES
# ==========================================

func _on_sprite_animation_finished() -> void:
	if sprite.animation == "shoot":

		reproduciendo_disparo = false
		actualizar_animaciones()

	elif sprite.animation == "roll":

		if roll_time <= 0.0:
			actualizar_animaciones()
