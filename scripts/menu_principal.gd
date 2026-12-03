extends Control

@export_file("*.tscn") var escena_primer_nivel: String

# BOTONES DEL MENU PRINCIPAL
@onready var boton_jugar: Button = $Centro/Opciones/BotonJugar
@onready var boton_controles: Button = $Centro/Opciones/BotonControles
@onready var boton_salir: Button = $Centro/Opciones/BotonSalir

# PANTALLA DE CONTROLES
@onready var pantalla_controles: Control = $PantallaControles
@onready var boton_volver: Button = $PantallaControles/CentroControles/OpcionesControles/BotonVolver

# CONTENEDOR DEL MENU PRINCIPAL
@onready var centro: Control = $Centro


func _ready() -> void:
	# Asegurar que el juego no este pausado
	get_tree().paused = false

	# Mostrar menu principal y ocultar controles
	centro.show()
	pantalla_controles.hide()

	# Conectar botones
	boton_jugar.pressed.connect(jugar)
	boton_controles.pressed.connect(mostrar_controles)
	boton_salir.pressed.connect(salir)
	boton_volver.pressed.connect(volver)


# INICIAR JUEGO
func jugar() -> void:
	if escena_primer_nivel.is_empty():
		push_warning("Selecciona el primer nivel en el Inspector")
		return

	MejorasJugador.reiniciar_mejoras()
	
	# Comenzar una partida nueva
	GameState.has_saved_stats = false
	GameState.health = 100
	GameState.ammo = 24
	GameState.municion_reserva = 0

	GameState.notas_encontradas.clear()
	GameState.datos_notas.clear()

	SceneTransition.cambiar_escena(escena_primer_nivel)


# ABRIR CONTROLES
func mostrar_controles() -> void:
	centro.hide()
	pantalla_controles.show()

	print("Pantalla de controles abierta")


# VOLVER AL MENU PRINCIPAL
func volver() -> void:
	pantalla_controles.hide()
	centro.show()

	print("Regresando al menu principal")


# SALIR DEL JUEGO
func salir() -> void:
	get_tree().quit()
