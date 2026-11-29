extends Node2D

# Tronco mutante con seis espinas que se extienden y se retraen.
# El tronco es un StaticBody2D; las espinas solo hacen dano.
@export var damage: int = 15
@export_range(0.2, 10.0, 0.1) var tiempo_oculto: float = 1.5
@export_range(0.2, 10.0, 0.1) var tiempo_fuera: float = 1.0
@export_range(0.05, 2.0, 0.05) var duracion_movimiento: float = 0.18
@export_range(5.0, 40.0, 1.0) var recorrido_espina: float = 28.0
@export_range(0.1, 3.0, 0.1) var tiempo_reutilizacion_golpe: float = 0.6

@onready var espinas: Array[Area2D] = [
	$Espinas/EspinaL1,
	$Espinas/EspinaL2,
	$Espinas/EspinaL3,
	$Espinas/EspinaR1,
	$Espinas/EspinaR2,
	$Espinas/EspinaR3
]

var espinas_activas: bool = false
var posiciones_fuera: Dictionary = {}
var posiciones_dentro: Dictionary = {}
var ultimo_golpe: Dictionary = {}


func _ready() -> void:
	for espina in espinas:
		espina.body_entered.connect(_on_espina_body_entered)
		posiciones_fuera[espina] = espina.position

		# Los marcadores estan a los lados: moverlos hacia el centro.
		var hacia_centro: float = -signf(espina.position.x)
		posiciones_dentro[espina] = espina.position + Vector2(
			hacia_centro * recorrido_espina, 0.0
		)
		espina.position = posiciones_dentro[espina]
		var forma: CollisionPolygon2D = espina.get_node("CollisionPolygon2D")
		forma.disabled = true

	bucle_espinas()


func bucle_espinas() -> void:
	while is_inside_tree():
		await get_tree().create_timer(tiempo_oculto, false).timeout
		if not is_inside_tree():
			return

		await extender_espinas()
		if not is_inside_tree():
			return

		await get_tree().create_timer(tiempo_fuera, false).timeout
		if not is_inside_tree():
			return

		await retraer_espinas()


func extender_espinas() -> void:
	espinas_activas = true
	var tween: Tween = create_tween().set_parallel(true)

	for espina in espinas:
		var forma: CollisionPolygon2D = espina.get_node("CollisionPolygon2D")
		forma.set_deferred("disabled", false)
		tween.tween_property(
			espina, "position", posiciones_fuera[espina], duracion_movimiento
		)

	await tween.finished
	if not is_inside_tree():
		return

	# Sirve si Steve ya estaba al lado del tronco al salir las espinas.
	comprobar_contactos()


func retraer_espinas() -> void:
	espinas_activas = false
	var tween: Tween = create_tween().set_parallel(true)

	for espina in espinas:
		tween.tween_property(
			espina, "position", posiciones_dentro[espina], duracion_movimiento
		)

	await tween.finished
	if not is_inside_tree():
		return

	for espina in espinas:
		var forma: CollisionPolygon2D = espina.get_node("CollisionPolygon2D")
		forma.set_deferred("disabled", true)


func _physics_process(_delta: float) -> void:
	if espinas_activas:
		comprobar_contactos()


func comprobar_contactos() -> void:
	for espina in espinas:
		for cuerpo in espina.get_overlapping_bodies():
			aplicar_dano(cuerpo)


func _on_espina_body_entered(cuerpo: Node2D) -> void:
	if espinas_activas:
		aplicar_dano(cuerpo)


func aplicar_dano(cuerpo: Node2D) -> void:
	if not cuerpo.is_in_group("player"):
		return
	if not cuerpo.has_method("take_damage"):
		return

	var identificador: int = cuerpo.get_instance_id()
	var ahora: float = Time.get_ticks_msec() / 1000.0
	var anterior: float = float(ultimo_golpe.get(identificador, -999.0))

	if ahora - anterior < tiempo_reutilizacion_golpe:
		return

	ultimo_golpe[identificador] = ahora
	cuerpo.take_damage(damage)
