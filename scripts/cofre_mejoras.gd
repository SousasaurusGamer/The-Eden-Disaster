extends Area2D

const MENU_MEJORAS = preload("res://scenes/ui/menu_mejoras.tscn")

@onready var aviso: Label = $Aviso
@export var enemigos_de_zona: Array[Node2D] = []
@export var id_cofre: String = ""

var steve_cerca: bool = false
var cofre_abierto: bool = false

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		steve_cerca = true
		aviso.show()
		print("Steve se acerco al cofre")


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		steve_cerca = false
		aviso.hide()
		print("Steve se alejo del cofre")

func _ready() -> void:
	hide()
	monitoring = false


func _process(_delta: float) -> void:
	# Si este cofre ya fue abierto, no volver a mostrarlo
	if MejorasJugador.cofres_abiertos.has(id_cofre):
		return

	# Si el cofre ya aparecio, no comprobar otra vez
	if visible:
		return

	# Evitar que aparezca sin enemigos asignados
	if enemigos_de_zona.is_empty():
		return

	# Comprobar si quedan enemigos vivos
	for enemigo in enemigos_de_zona:
		if is_instance_valid(enemigo):
			if not enemigo.is_queued_for_deletion():
				return

	# Todos los enemigos fueron eliminados
	show()
	set_deferred("monitoring", true)
	print("Cofre desbloqueado")

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not steve_cerca or cofre_abierto:
		return

	if event.is_action_pressed("interact"):
		# Evitar guardar cofres sin identificador
		if id_cofre.is_empty():
			push_warning("Este cofre no tiene ID")
			return

		cofre_abierto = true
		aviso.hide()

		# Guardar que este cofre fue abierto
		if not MejorasJugador.cofres_abiertos.has(id_cofre):
			MejorasJugador.cofres_abiertos.append(id_cofre)

		# Ocultar el cofre
		hide()
		set_deferred("monitoring", false)

		# Mostrar el menu de mejoras
		var menu = MENU_MEJORAS.instantiate()
		get_tree().current_scene.add_child(menu)

		# Pausar el juego
		get_tree().paused = true

		print("Cofre abierto: ", id_cofre)
		get_viewport().set_input_as_handled()
