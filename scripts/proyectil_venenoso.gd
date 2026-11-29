
extends Area2D

@export var velocidad: float = 170.0
@export var dano_veneno: int = 2

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D
@onready var colision: CollisionShape2D = $CollisionShape2D

var direccion: Vector2 = Vector2.LEFT
var tiempo_vida: float = 0.0
var impacto: bool = false


func _ready() -> void:
	monitoring = true
	collision_layer = 0
	collision_mask = 1

	# Animacion de baba morada
	animacion.play("volar")

	# Orientar visualmente el proyectil hacia donde viaja
	animacion.rotation = direccion.angle()

	body_entered.connect(golpear_jugador)


func _physics_process(delta: float) -> void:
	if impacto:
		return

	# Mover hacia la direccion indicada por el jefe
	global_position += direccion.normalized() * velocidad * delta

	# Mantener la baba orientada hacia su trayectoria
	animacion.rotation = direccion.angle()

	tiempo_vida += delta

	if tiempo_vida >= 6.0:
		queue_free()


func golpear_jugador(body: Node2D) -> void:
	if impacto:
		return

	if not body.is_in_group("player"):
		return

	impacto = true

	# Evitar que se acumulen efectos de veneno
	if body.has_meta("veneno_activo"):
		queue_free()
		return

	body.set_meta("veneno_activo", true)

	# Ocultar proyectil al impactar
	hide()
	set_physics_process(false)
	colision.set_deferred("disabled", true)

	print("Steve ha sido envenenado")

	# Aplicar veneno durante 3 segundos
	for i in range(3):
		await get_tree().create_timer(1.0).timeout

		if not is_instance_valid(body):
			break

		if body.has_method("take_damage"):
			body.take_damage(dano_veneno)

	if is_instance_valid(body):
		body.remove_meta("veneno_activo")

	print("El veneno ha terminado")
	queue_free()
