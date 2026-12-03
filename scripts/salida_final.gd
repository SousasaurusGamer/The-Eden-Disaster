
extends Area2D

# ==========================================
# ESCENA FINAL
# ==========================================

const ESCENA_FINAL = preload(
	"res://scenes/ui/final_historia.tscn"
)

@export var jefe: Node2D

@onready var aviso: Label = $Aviso

@onready var animacion_puerta: AnimationPlayer = get_node_or_null(
	"PuertaEDEN/AnimationPlayer"
) as AnimationPlayer


# ==========================================
# VARIABLES
# ==========================================

var salida_desbloqueada: bool = false
var steve_cerca: bool = false
var final_iniciado: bool = false


# ==========================================
# INICIO
# ==========================================

func _ready() -> void:
	visible = true
	monitoring = true

	collision_layer = 0
	collision_mask = 1

	aviso.hide()

	# Ocultar la antigua puerta si existe
	var puerta_antigua := get_node_or_null(
		"PuertaVisual"
	) as CanvasItem

	if puerta_antigua != null:
		puerta_antigua.hide()

	# Comprobar la nueva puerta
	if animacion_puerta == null:
		push_warning(
			"No se encontro PuertaEDEN/AnimationPlayer"
		)

	# Detectar a Steve
	body_entered.connect(jugador_entro)
	body_exited.connect(jugador_salio)

	# Buscar al jefe
	if not is_instance_valid(jefe):
		jefe = get_parent().get_node_or_null(
			"JefePlanta"
		) as Node2D

	if is_instance_valid(jefe):
		if jefe.has_signal("jefe_derrotado"):
			jefe.connect(
				"jefe_derrotado",
				habilitar_salida
			)

			print("Puerta conectada con el jefe")

		if jefe.get("derrotado") == true:
			habilitar_salida()
	else:
		push_warning("No se encontro JefePlanta")


# ==========================================
# DESBLOQUEAR PUERTA
# ==========================================

func habilitar_salida() -> void:
	if salida_desbloqueada:
		return

	salida_desbloqueada = true

	print("Jefe derrotado")
	print("Abriendo puerta EDEN")

	# Reproducir animacion de apertura
	if animacion_puerta != null:
		if animacion_puerta.has_animation("abrir"):
			animacion_puerta.play("abrir")
		else:
			push_warning("No existe la animacion abrir")

	if steve_cerca:
		mostrar_aviso()


# ==========================================
# DETECTAR A STEVE
# ==========================================

func jugador_entro(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	steve_cerca = true
	mostrar_aviso()


func jugador_salio(body: Node2D) -> void:
	if body.is_in_group("player"):
		steve_cerca = false
		aviso.hide()


# ==========================================
# MOSTRAR MENSAJE
# ==========================================

func mostrar_aviso() -> void:
	if salida_desbloqueada:
		aviso.text = "PULSA E PARA SALIR"

		aviso.add_theme_color_override(
			"font_color",
			Color("#8AFFB7")
		)
	else:
		aviso.text = "SALIDA BLOQUEADA"

		aviso.add_theme_color_override(
			"font_color",
			Color("#FF8585")
		)

	aviso.show()


# ==========================================
# INTERACTUAR CON LA PUERTA
# ==========================================

func _unhandled_input(event: InputEvent) -> void:
	if not salida_desbloqueada:
		return

	if not steve_cerca:
		return

	if final_iniciado:
		return

	if event.is_action_pressed("interact"):
		final_iniciado = true

		get_viewport().set_input_as_handled()
		aviso.hide()

		abrir_final()


# ==========================================
# MOSTRAR HISTORIA FINAL
# ==========================================

func abrir_final() -> void:
	print("Steve escapo del invernadero")

	var escena = ESCENA_FINAL.instantiate()

	get_tree().current_scene.add_child(escena)
