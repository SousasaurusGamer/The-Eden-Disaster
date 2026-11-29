extends Label

@export var texto_aviso: String = "PRESS E TO ENTER"

var puerta: Area2D


func _ready() -> void:
	text = texto_aviso
	hide()

	# Obtener la puerta que contiene este aviso
	puerta = get_parent() as Area2D

	if puerta == null:
		push_error("El aviso debe ser hijo de una puerta Area2D.")
		return

	# Detectar a Steve
	puerta.body_entered.connect(jugador_entra)
	puerta.body_exited.connect(jugador_sale)


func jugador_entra(body: Node2D) -> void:
	if body.is_in_group("player"):
		show()


func jugador_sale(body: Node2D) -> void:
	if body.is_in_group("player"):
		hide()
