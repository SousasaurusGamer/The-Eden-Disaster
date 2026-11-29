
extends Area2D

@export var nombre_npc: String = "Maria"
@export_multiline var dialogo: String = "Hello, Steve."

@onready var aviso: Label = $Aviso

var jugador_cerca: bool = false


func _ready() -> void:
	# Ocultar el aviso al iniciar
	aviso.hide()

	# Detectar cuando Steve entra y sale
	body_entered.connect(jugador_entra)
	body_exited.connect(jugador_sale)


func jugador_entra(body: Node2D) -> void:
	if body.is_in_group("player"):
		jugador_cerca = true

		# Mostrar aviso sobre el NPC
		if not DialogoNPC.abierto:
			aviso.show()

		print("Steve esta cerca de ", nombre_npc)


func jugador_sale(body: Node2D) -> void:
	if body.is_in_group("player"):
		jugador_cerca = false

		# Ocultar aviso cuando Steve se aleja
		aviso.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not jugador_cerca:
		return

	if DialogoNPC.abierto:
		return

	if get_tree().paused:
		return

	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()

		# Ocultar aviso mientras habla
		aviso.hide()

		DialogoNPC.call_deferred(
			"iniciar_dialogo",
			nombre_npc,
			dialogo
		)


func _process(_delta: float) -> void:
	# Volver a mostrar el aviso despues del dialogo
	if jugador_cerca and not DialogoNPC.abierto:
		aviso.show()
	else:
		aviso.hide()
