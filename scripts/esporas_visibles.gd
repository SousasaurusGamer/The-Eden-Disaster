
@tool
extends Node2D

@export var cantidad: int = 65
@export var tamano_min: float = 3.0
@export var tamano_max: float = 6.0

var esporas: Array[Vector2] = []
var radios: Array[float] = []
var velocidades: Array[float] = []
var fases: Array[float] = []

var tiempo: float = 0.0
var area: Vector2 = Vector2.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	position = Vector2.ZERO
	crear_esporas()


func obtener_area() -> Vector2:
	var pantalla := get_parent() as Control

	if pantalla != null:
		if pantalla.size.x > 100.0 and pantalla.size.y > 100.0:
			return pantalla.size

	return get_viewport_rect().size


func crear_esporas() -> void:
	area = obtener_area()

	esporas.clear()
	radios.clear()
	velocidades.clear()
	fases.clear()

	for i in range(cantidad):
		esporas.append(Vector2(
			randf_range(0.0, area.x),
			randf_range(0.0, area.y)
		))

		radios.append(randf_range(tamano_min, tamano_max))
		velocidades.append(randf_range(6.0, 18.0))
		fases.append(randf_range(0.0, TAU))

	queue_redraw()


func _process(delta: float) -> void:
	var nueva_area := obtener_area()

	if nueva_area.distance_to(area) > 1.0:
		crear_esporas()

	tiempo += delta

	for i in range(esporas.size()):
		var punto := esporas[i]

		punto.y -= velocidades[i] * delta

		if punto.y < -15.0:
			punto.y = area.y + 15.0
			punto.x = randf_range(0.0, area.x)

		esporas[i] = punto

	queue_redraw()


func _draw() -> void:
	for i in range(esporas.size()):
		var punto := esporas[i]

		punto.x += sin(tiempo + fases[i]) * 8.0

		# Resplandor exterior
		draw_circle(
			punto,
			radios[i] * 2.2,
			Color(0.3, 0.9, 0.5, 0.12)
		)

		# Espora verde
		draw_circle(
			punto,
			radios[i],
			Color(0.55, 1.0, 0.65, 0.75)
		)

		# Centro brillante
		draw_circle(
			punto,
			radios[i] * 0.35,
			Color(0.9, 1.0, 0.9, 0.9)
		)
