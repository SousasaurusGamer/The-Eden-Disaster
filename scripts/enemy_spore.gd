
extends Area2D
class_name EnemySpore

@export var speed: float = 200.0
@export var damage: int = 10

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D
@onready var visual: ColorRect = get_node_or_null("ColorRect") as ColorRect

var direction: Vector2 = Vector2.LEFT
var lifetime: float = 5.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

	# Reproducir la nueva animacion
	animacion.play("volar")

	# Ocultar el aspecto antiguo de la espora
	if visual != null:
		visual.hide()


func _physics_process(delta: float) -> void:
	# Mover la espora una sola vez
	global_position += direction.normalized() * speed * delta

	# Orientar la animacion hacia el movimiento
	if direction.length_squared() > 0.0:
		animacion.rotation = direction.angle()

	# Tiempo de vida
	lifetime -= delta

	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	# Ignorar otros enemigos
	if body.is_in_group("enemies"):
		return

	# Hacer dano a Steve
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(damage)

		queue_free()
		return

	# Destruir espora al tocar paredes o suelo
	if body is StaticBody2D:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_bullets"):
		print("Espora destruida por una bala")
		area.queue_free()
		queue_free()
