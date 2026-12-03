extends CanvasLayer

# ==========================================
# LOS 6 MODIFICADORES DISPONIBLES
# ==========================================

var modificadores: Array[String] = [
	"VITALIDAD\n+20 VIDA MAXIMA",
	"AGILIDAD\n+15% VELOCIDAD",
	"POTENCIA\n+15% DANO",
	"RECARGA RAPIDA\n-20% TIEMPO",
	"CARGADOR AMPLIADO\n+6 BALAS",
	"CADENCIA\n+15% DISPARO"
]

# Identificadores de los modificadores
const NOMBRES = [
	"VITALIDAD",
	"AGILIDAD",
	"POTENCIA",
	"RECARGA RAPIDA",
	"CARGADOR AMPLIADO",
	"CADENCIA"
]

# ==========================================
# BOTONES DEL MENU
# ==========================================

@onready var opcion1: Button = $Interfaz/PanelMejoras/Contenido/OpcionesMejoras/Opcion1
@onready var opcion2: Button = $Interfaz/PanelMejoras/Contenido/OpcionesMejoras/Opcion2
@onready var opcion3: Button = $Interfaz/PanelMejoras/Contenido/OpcionesMejoras/Opcion3

# Iconos de las tres opciones
@onready var icono1 = $Interfaz/PanelMejoras/Contenido/OpcionesMejoras/Opcion1/Icono
@onready var icono2 = $Interfaz/PanelMejoras/Contenido/OpcionesMejoras/Opcion2/Icono
@onready var icono3 = $Interfaz/PanelMejoras/Contenido/OpcionesMejoras/Opcion3/Icono

@onready var estado_sistema: Label = $Interfaz/PanelMejoras/Contenido/Cabecera/EstadoSistema
@onready var musica_mejoras: AudioStreamPlayer = $MusicaMejoras
@onready var sonido_seleccion: AudioStreamPlayer = $SonidoSeleccion

# ==========================================
# INICIO DEL MENU
# ==========================================



func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Iniciar musica del menu de mejoras
	musica_mejoras.play()


	# Obtener las mejoras que Steve todavia no tiene
	var disponibles: Array[String] = []

	for mejora in modificadores:
		var nombre: String = mejora.get_slice("\n", 0)
		var id_mejora: int = NOMBRES.find(nombre)

		if id_mejora >= 0:
			if not MejorasJugador.mejoras_obtenidas.has(id_mejora):
				disponibles.append(mejora)

	# Mezclar aleatoriamente las mejoras disponibles
	disponibles.shuffle()
	modificadores = disponibles

	# Obtener los botones
	var botones: Array[Button] = [
		opcion1,
		opcion2,
		opcion3
	]

	# Obtener sus iconos
	var iconos = [
		icono1,
		icono2,
		icono3
	]

	# Configurar las tres opciones aleatorias
	for i in range(botones.size()):

		if i < modificadores.size():
			botones[i].text = modificadores[i]
			botones[i].disabled = false

			# Identificar la mejora
			var nombre: String = modificadores[i].get_slice("\n", 0)
			var id_mejora: int = NOMBRES.find(nombre)

			if id_mejora >= 0:
				# Cambiar el simbolo
				iconos[i].mostrar_mejora(id_mejora)

				# Cambiar el fondo y los bordes
				aplicar_color_mejora(botones[i], id_mejora)

			# Conectar el boton
			botones[i].pressed.connect(
				elegir_modificador.bind(i)
			)

		else:
			botones[i].text = "SIN MEJORAS"
			botones[i].disabled = true
			iconos[i].hide()

	# Animacion luminosa de SYSTEM ONLINE
	var pulso: Tween = create_tween().set_loops()

	pulso.tween_property(
		estado_sistema,
		"modulate:a",
		0.35,
		0.8
	)

	pulso.tween_property(
		estado_sistema,
		"modulate:a",
		1.0,
		0.8
	)

	print("Menu de mejoras EDEN abierto")



# ==========================================
# ELEGIR UNA MEJORA
# ==========================================

func elegir_modificador(indice: int) -> void:

	if indice < 0 or indice >= modificadores.size():
		return

	var mejora_elegida: String = modificadores[indice]

	# Obtener el nombre sin la descripcion
	var nombre: String = mejora_elegida.get_slice("\n", 0)

	# Identificar la mejora seleccionada
	var id_mejora: int = NOMBRES.find(nombre)

	if id_mejora >= 0:

		# Evitar aplicar la misma mejora dos veces
		if not MejorasJugador.mejoras_obtenidas.has(id_mejora):

			MejorasJugador.mejoras_obtenidas.append(id_mejora)

			# Buscar a Steve
			var steve = get_tree().get_first_node_in_group("player")

			# Aplicar el modificador elegido
			match id_mejora:

				# ==========================
				# 0 - VITALIDAD
				# ==========================
				0:
					MejorasJugador.vida_extra += 20

					if steve != null:
						if steve.has_method("aumentar_vida_maxima"):
							steve.aumentar_vida_maxima(20)

					print("VITALIDAD ACTIVADA: +20 HP")


				# ==========================
				# 1 - AGILIDAD
				# ==========================
				1:
					MejorasJugador.multiplicador_velocidad = 1.15

					print("AGILIDAD ACTIVADA: +15% VELOCIDAD")


				# ==========================
				# 2 - POTENCIA
				# ==========================
				2:
					MejorasJugador.multiplicador_dano = 1.15

					print("POTENCIA ACTIVADA: +15% DANO")


				# ==========================
				# 3 - RECARGA RAPIDA
				# ==========================
				3:
					MejorasJugador.multiplicador_recarga = 0.80

					print("RECARGA RAPIDA ACTIVADA: -20% TIEMPO")


				# ==========================
				# 4 - CARGADOR AMPLIADO
				# ==========================
				4:
					MejorasJugador.balas_extra_cargador += 6

					if steve != null:
						if steve.has_method("aumentar_capacidad_cargador"):
							steve.aumentar_capacidad_cargador(6)

					print("CARGADOR AMPLIADO ACTIVADO: +6 BALAS")


				# ==========================
				# 5 - CADENCIA
				# ==========================
				5:
					MejorasJugador.multiplicador_cadencia = 1.15

					print("CADENCIA ACTIVADA: +15% DISPARO")

			print("Mejora guardada: ", nombre)

	else:
		push_warning("Modificador desconocido: " + nombre)

	
	# Reproducir sonido al elegir una mejora
	if sonido_seleccion.stream != null:
		# Conservar el sonido aunque el menu desaparezca
		sonido_seleccion.reparent(get_tree().current_scene)
		sonido_seleccion.process_mode = Node.PROCESS_MODE_ALWAYS

		# Eliminar el reproductor cuando termine el sonido
		sonido_seleccion.finished.connect(
			sonido_seleccion.queue_free
		)

		sonido_seleccion.play()

	# Reanudar el juego
	get_tree().paused = false

	# Cerrar el menu
	queue_free()


# ==========================================
# COLORES AUTOMATICOS DE LAS MEJORAS
# ==========================================

func aplicar_color_mejora(boton: Button, id_mejora: int) -> void:

	var fondos: Array[Color] = [
		Color("#42282D"), # Vitalidad
		Color("#193947"), # Agilidad
		Color("#463421"), # Potencia
		Color("#1A3B30"), # Recarga rapida
		Color("#362B48"), # Cargador ampliado
		Color("#454020")  # Cadencia
	]

	var bordes: Array[Color] = [
		Color("#FF7777"),
		Color("#78D7FF"),
		Color("#FFC96B"),
		Color("#75FFAA"),
		Color("#C7A0FF"),
		Color("#FFDF75")
	]

	if id_mejora < 0 or id_mejora >= fondos.size():
		return

	# ESTILO NORMAL
	var normal := StyleBoxFlat.new()

	normal.bg_color = fondos[id_mejora]
	normal.border_color = bordes[id_mejora]

	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)

	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 12
	normal.content_margin_bottom = 12

	# ESTILO HOVER
	var hover := normal.duplicate() as StyleBoxFlat

	hover.bg_color = fondos[id_mejora].lightened(0.18)
	hover.border_color = bordes[id_mejora].lightened(0.25)

	hover.set_border_width_all(3)

	# ESTILO PRESSED
	var presionado := normal.duplicate() as StyleBoxFlat

	presionado.bg_color = fondos[id_mejora].lightened(0.30)
	presionado.border_color = bordes[id_mejora]

	presionado.set_border_width_all(3)

	# Aplicar los colores al boton
	boton.add_theme_stylebox_override("normal", normal)
	boton.add_theme_stylebox_override("hover", hover)
	boton.add_theme_stylebox_override("pressed", presionado)
	boton.add_theme_stylebox_override("hover_pressed", presionado)

	# Colores del texto
	boton.add_theme_color_override("font_color", Color.WHITE)
	boton.add_theme_color_override("font_hover_color", Color.WHITE)
	boton.add_theme_color_override("font_pressed_color", Color.WHITE)
