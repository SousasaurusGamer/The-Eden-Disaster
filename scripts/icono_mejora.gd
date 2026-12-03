@tool
extends Control

# 0 Vitalidad
# 1 Agilidad
# 2 Potencia
# 3 Recarga rapida
# 4 Cargador ampliado
# 5 Cadencia

@export_range(0, 5, 1) var tipo_mejora: int = 0:
	set(valor):
		tipo_mejora = valor
		queue_redraw()


func mostrar_mejora(nuevo_tipo: int) -> void:
	tipo_mejora = clampi(nuevo_tipo, 0, 5)


func _draw() -> void:
	var colores: Array[Color] = [
		Color("#FF7777"),
		Color("#78D7FF"),
		Color("#FFC96B"),
		Color("#75FFAA"),
		Color("#C7A0FF"),
		Color("#FFDF75")
	]

	var c: Color = colores[tipo_mejora]

	match tipo_mejora:

		
		# VITALIDAD - CORAZON
		0:
			var corazon = PackedVector2Array([
				Vector2(24, 43),
				Vector2(6, 25),
				Vector2(5, 17),
				Vector2(9, 10),
				Vector2(16, 8),
				Vector2(24, 15),
				Vector2(32, 8),
				Vector2(39, 10),
				Vector2(43, 17),
				Vector2(42, 25)
			])

			draw_colored_polygon(
				corazon,
				Color("#FF7777")
			)


		# AGILIDAD - FLECHA RAPIDA
		1:
			draw_line(Vector2(5, 14), Vector2(20, 14), c, 3)
			draw_line(Vector2(5, 24), Vector2(17, 24), c, 3)
			draw_line(Vector2(5, 34), Vector2(20, 34), c, 3)

			draw_colored_polygon(
				PackedVector2Array([
					Vector2(22, 9),
					Vector2(43, 24),
					Vector2(22, 39)
				]), c
			)

		# POTENCIA - MIRA
		2:
			draw_arc(Vector2(24, 24), 14, 0, TAU, 40, c, 3)

			draw_line(Vector2(24, 3), Vector2(24, 14), c, 3)
			draw_line(Vector2(24, 34), Vector2(24, 45), c, 3)
			draw_line(Vector2(3, 24), Vector2(14, 24), c, 3)
			draw_line(Vector2(34, 24), Vector2(45, 24), c, 3)

			draw_circle(Vector2(24, 24), 4, c)

		# RECARGA RAPIDA - FLECHA CIRCULAR
		3:
			draw_arc(
				Vector2(24, 24),
				16,
				-2.2,
				3.5,
				40,
				c,
				4
			)

			draw_colored_polygon(
				PackedVector2Array([
					Vector2(8, 10),
					Vector2(8, 24),
					Vector2(22, 17)
				]), c
			)

		# CARGADOR AMPLIADO
		4:
			draw_rect(Rect2(12, 9, 24, 33), c, false, 3)

			draw_circle(Vector2(19, 18), 3, c)
			draw_circle(Vector2(29, 18), 3, c)

			draw_line(Vector2(24, 25), Vector2(24, 36), c, 3)
			draw_line(Vector2(18, 30), Vector2(30, 30), c, 3)

		# CADENCIA - RAYO
		5:
			draw_colored_polygon(
				PackedVector2Array([
					Vector2(27, 4),
					Vector2(11, 27),
					Vector2(23, 27),
					Vector2(18, 44),
					Vector2(40, 19),
					Vector2(28, 19)
				]), c
			)
