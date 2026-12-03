extends CanvasLayer

# REFERENCIAS AL HUD
@onready var health_bar: ProgressBar = $Control/HealthBar
@onready var health_text: Label = $Control/HealthBar/HealthText

@onready var ammo_label: Label = $Control/AmmoLabel
@onready var reserva_label: Label = $Control/ReservaLabel

@onready var recarga_label: Label = $Control/RecargaLabel
@onready var reload_bar: ProgressBar = $Control/ReloadBar

@onready var charge_bar: ProgressBar = $Control/ChargeBar

@onready var low_ammo_label: Label = $Control/LowAmmoLabel

# JUGADOR
var steve: Node = null

# DISPARO CARGADO
const CHARGE_DURATION: float = 0.8

# SEGUIMIENTO DE RECARGA
var estaba_recargando: bool = false
var tiempo_recarga_restante: float = 0.0


func _ready() -> void:
	health_bar.show_percentage = false
	charge_bar.show_percentage = false
	reload_bar.show_percentage = false

	charge_bar.min_value = 0.0
	charge_bar.max_value = CHARGE_DURATION

	reload_bar.min_value = 0.0
	reload_bar.max_value = 2.0

	recarga_label.hide()
	reload_bar.hide()
	low_ammo_label.hide()

	health_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	health_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


func _process(delta: float) -> void:
	# Encontrar a Steve
	if not is_instance_valid(steve):
		steve = get_tree().get_first_node_in_group("player")
		estaba_recargando = false

	if not is_instance_valid(steve):
		return

	actualizar_vida()
	actualizar_municion()
	actualizar_recarga(delta)
	actualizar_carga_disparo()
	actualizar_alerta_municion()


# VIDA
func actualizar_vida() -> void:
	var vida_actual: int = int(steve.get("health"))
	var vida_maxima: int = int(steve.get("max_health"))

	health_bar.max_value = float(vida_maxima)
	health_bar.value = float(vida_actual)

	health_text.text = "%d / %d HP" % [
		vida_actual,
		vida_maxima
	]


# MUNICION Y RESERVA
func actualizar_municion() -> void:
	var balas: int = int(steve.get("ammo"))
	var cargador_maximo: int = int(steve.get("max_ammo"))

	var reserva: int = int(steve.get("municion_reserva"))
	var reserva_maxima: int = int(steve.get("reserva_maxima"))

	ammo_label.text = "AMMO: %d/%d" % [
		balas,
		cargador_maximo
	]

	reserva_label.text = "RESERVE: %d/%d" % [
		reserva,
		reserva_maxima
	]



# ==========================================
# RECARGA AUTOMATICA
# ==========================================

func actualizar_recarga(delta: float) -> void:
	var recargando: bool = bool(steve.get("recargando"))

	if recargando:
		# Tiempo base de recarga de Steve
		var duracion: float = 2.0 * MejorasJugador.multiplicador_recarga

		# Detectar cuando empieza una recarga
		if not estaba_recargando:
			tiempo_recarga_restante = duracion
			reload_bar.max_value = duracion
			reload_bar.value = 0.0

		# Actualizar tiempo restante
		tiempo_recarga_restante = maxf(
			tiempo_recarga_restante - delta,
			0.0
		)

		# Actualizar barra de recarga
		reload_bar.value = duracion - tiempo_recarga_restante

		# Mostrar tiempo restante
		recarga_label.text = "RECARGANDO... %.1f s" % tiempo_recarga_restante

		recarga_label.show()
		reload_bar.show()

	else:
		# Ocultar barra cuando termina la recarga
		recarga_label.hide()
		reload_bar.hide()

		tiempo_recarga_restante = 0.0

	estaba_recargando = recargando


# CARGA DEL DISPARO
func actualizar_carga_disparo() -> void:
	if bool(steve.get("is_charging")):
		charge_bar.value = minf(
			float(steve.get("charge_time")),
			CHARGE_DURATION
		)
	else:
		charge_bar.value = 0.0

func actualizar_alerta_municion() -> void:
	var balas: int = int(steve.get("ammo"))
	var reserva: int = int(steve.get("municion_reserva"))
	var recargando: bool = bool(steve.get("recargando"))

	# Sin municion disponible
	if balas == 0 and reserva == 0:
		low_ammo_label.text = "OUT OF AMMO"
		low_ammo_label.modulate = Color("#FF5555")
		low_ammo_label.show()

	# Quedan 5 balas o menos
	elif balas <= 5 and not recargando:
		low_ammo_label.text = "LOW AMMO"
		low_ammo_label.modulate = Color("#FFB347")
		low_ammo_label.show()

	# Municion suficiente o recargando
	else:
		low_ammo_label.hide()
