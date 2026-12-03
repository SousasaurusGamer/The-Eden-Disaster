extends CanvasLayer

# ==========================================
# CONFIGURACION
# ==========================================

@export_file("*.tscn") var escena_menu: String = "res://scenes/ui/menu_principal.tscn"

@export var segundos_por_letra: float = 0.045
@export var pausa_entre_frases: float = 1.1


# ==========================================
# NODOS DE LA NARRACION
# ==========================================

@onready var narracion: Control = $Narracion
@onready var fondo_narracion: ColorRect = $Narracion/FondoNarracion
@onready var mensaje_steve: Label = $Narracion/CentroNarracion/MensajeSteve


# ==========================================
# NODOS DE LA PANTALLA FINAL
# ==========================================

@onready var pantalla_final: Control = $PantallaFinal
@onready var fondo_final: ColorRect = $PantallaFinal/FondoFinal

@onready var titulo_final: Label = $PantallaFinal/CentroFinal/OpcionesFinal/TituloFinal
@onready var subtitulo_final: Label = $PantallaFinal/CentroFinal/OpcionesFinal/SubtituloFinal
@onready var boton_menu: Button = $PantallaFinal/CentroFinal/OpcionesFinal/BotonMenu


# ==========================================
# INICIO
# ==========================================

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20

	# Preparar narracion
	narracion.show()
	fondo_narracion.color = Color("#06151D00")

	mensaje_steve.text = ""
	mensaje_steve.visible_ratio = 0.0
	mensaje_steve.modulate.a = 1.0

	# Preparar pantalla final
	pantalla_final.hide()
	pantalla_final.modulate.a = 0.0

	fondo_final.color = Color("#102B29")

	titulo_final.modulate.a = 0.0
	subtitulo_final.modulate.a = 0.0
	boton_menu.modulate.a = 0.0
	boton_menu.disabled = true

	boton_menu.pressed.connect(volver_menu)

	# Detener el juego
	get_tree().paused = true

	# Comenzar la secuencia cinematografica
	iniciar_cinematica()


# ==========================================
# OSCURECER ESCENARIO
# ==========================================

func iniciar_cinematica() -> void:
	print("Comienza la cinematica final")

	var oscurecer: Tween = create_tween()
	oscurecer.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	oscurecer.tween_property(
		fondo_narracion,
		"color",
		Color("#06151D33"),
		1.4
	)

	await oscurecer.finished

	await get_tree().create_timer(0.5, true).timeout

	mostrar_dialogos()


# ==========================================
# DIALOGOS DE STEVE
# ==========================================

func mostrar_dialogos() -> void:
	
	var frases: Array[String] = [
		"I stopped the mutant plant...",
		"But the infection has already reached the cities.",
		"I will not give up.",
		"I will find a way to save the world."
	]


	for frase in frases:
		# Preparar texto
		mensaje_steve.text = frase
		mensaje_steve.visible_ratio = 0.0
		mensaje_steve.modulate.a = 1.0

		# Duracion segun cantidad de letras
		var duracion: float = maxf(
			1.2,
			float(frase.length()) * segundos_por_letra
		)

		# Escritura progresiva
		var escritura: Tween = create_tween()
		escritura.set_pause_mode(
			Tween.TWEEN_PAUSE_PROCESS
		)

		escritura.tween_property(
			mensaje_steve,
			"visible_ratio",
			1.0,
			duracion
		)

		await escritura.finished

		# Dejar tiempo para leer
		await get_tree().create_timer(
			pausa_entre_frases,
			true
		).timeout

		# Desaparecer frase suavemente
		var desaparecer: Tween = create_tween()
		desaparecer.set_pause_mode(
			Tween.TWEEN_PAUSE_PROCESS
		)

		desaparecer.tween_property(
			mensaje_steve,
			"modulate:a",
			0.0,
			0.4
		)

		await desaparecer.finished

		await get_tree().create_timer(
			0.2,
			true
		).timeout

	# Silencio despues de la ultima frase
	await get_tree().create_timer(
		0.8,
		true
	).timeout

	mostrar_pantalla_final()


# ==========================================
# TRANSICION A PANTALLA FINAL
# ==========================================

func mostrar_pantalla_final() -> void:
	print("Apareciendo pantalla final")

	# Ocultar los textos de la pantalla final
	titulo_final.modulate.a = 0.0
	subtitulo_final.modulate.a = 0.0
	boton_menu.modulate.a = 0.0

	# Preparar fondo
	pantalla_final.modulate.a = 0.0
	pantalla_final.show()

	# Fundido hacia la pantalla final
	var transicion: Tween = create_tween()
	transicion.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	transicion.tween_property(
		pantalla_final,
		"modulate:a",
		1.0,
		1.4
	)

	await transicion.finished

	# Evitar que el dialogo anterior se vea detras
	narracion.hide()

	# Oscurecer suavemente el fondo verdoso
	var fondo_animado: Tween = create_tween()
	fondo_animado.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	fondo_animado.tween_property(
		fondo_final,
		"color",
		Color("#061016"),
		2.0
	)

	# Mostrar el titulo
	animar_titulo()


# ==========================================
# ANIMACION DEL TITULO
# ==========================================

func animar_titulo() -> void:
	print("Mostrando THE EDEN DISASTER")

	# El titulo comienza ligeramente agrandado
	titulo_final.pivot_offset = titulo_final.size / 2.0
	titulo_final.scale = Vector2(1.15, 1.15)
	titulo_final.modulate.a = 0.0

	var entrada: Tween = create_tween()
	entrada.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	entrada.set_parallel(true)

	# Aparecer
	entrada.tween_property(
		titulo_final,
		"modulate:a",
		1.0,
		1.2
	)

	# Acercamiento suave
	entrada.tween_property(
		titulo_final,
		"scale",
		Vector2.ONE,
		1.2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await entrada.finished

	await get_tree().create_timer(
		0.6,
		true
	).timeout

	animar_subtitulo()


# ==========================================
# TO BE CONTINUED
# ==========================================

func animar_subtitulo() -> void:
	print("Mostrando TO BE CONTINUED")

	subtitulo_final.modulate.a = 0.0

	var entrada: Tween = create_tween()
	entrada.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	entrada.tween_property(
		subtitulo_final,
		"modulate:a",
		1.0,
		1.5
	)

	await entrada.finished

	await get_tree().create_timer(
		0.7,
		true
	).timeout

	animar_boton()


# ==========================================
# MOSTRAR BOTON
# ==========================================

func animar_boton() -> void:
	boton_menu.modulate.a = 0.0

	var entrada: Tween = create_tween()
	entrada.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	entrada.tween_property(
		boton_menu,
		"modulate:a",
		1.0,
		0.8
	)

	await entrada.finished

	boton_menu.disabled = false

	print("Cinematica final completada")


# ==========================================
# VOLVER AL MENU PRINCIPAL
# ==========================================

func volver_menu() -> void:
	if escena_menu.is_empty():
		push_warning("No se configuro el menu principal")
		return

	get_tree().paused = false

	GameState.has_saved_stats = false

	SceneTransition.cambiar_escena(escena_menu)
