
@tool
extends GPUParticles2D

func _ready() -> void:
	# Funcionar aunque el juego este pausado
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = true
	modulate = Color.WHITE
	self_modulate = Color.WHITE

	# Esporas sobre el panel y detras de los botones
	z_index = 1
	var interfaz := get_parent().get_node_or_null("Centro") as CanvasItem

	if interfaz != null:
		interfaz.z_index = 2

	# Cantidad y duracion
	amount = 60
	amount_ratio = 1.0
	lifetime = 8.0
	preprocess = 8.0
	one_shot = false
	explosiveness = 0.0
	emitting = true
	local_coords = true

	# Crear textura circular automaticamente
	texture = crear_textura_espora()

	# Material de las esporas
	var material_esporas := ParticleProcessMaterial.new()

	material_esporas.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	material_esporas.direction = Vector3(0.0, -1.0, 0.0)
	material_esporas.spread = 30.0
	material_esporas.gravity = Vector3.ZERO

	material_esporas.initial_velocity_min = 8.0
	material_esporas.initial_velocity_max = 20.0

	material_esporas.scale_min = 0.65
	material_esporas.scale_max = 1.15
	material_esporas.color = Color("#8DE8A1")

	process_material = material_esporas

	ajustar_area()

	var pantalla := get_parent() as Control

	if pantalla != null:
		if not pantalla.resized.is_connected(ajustar_area):
			pantalla.resized.connect(ajustar_area)

	restart()


func ajustar_area() -> void:
	var area: Vector2 = get_viewport_rect().size
	var pantalla := get_parent() as Control

	if pantalla != null and pantalla.size.x > 10.0 and pantalla.size.y > 10.0:
		area = pantalla.size

	position = area / 2.0

	visibility_rect = Rect2(
		-area / 2.0 - Vector2(80.0, 80.0),
		area + Vector2(160.0, 160.0)
	)

	var material_esporas := process_material as ParticleProcessMaterial

	if material_esporas != null:
		material_esporas.emission_box_extents = Vector3(
			area.x * 0.46,
			area.y * 0.46,
			1.0
		)


func crear_textura_espora() -> ImageTexture:
	var imagen := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var centro := Vector2(7.5, 7.5)

	for y in range(16):
		for x in range(16):
			var distancia: float = Vector2(float(x), float(y)).distance_to(centro)
			var opacidad: float = clampf(1.0 - distancia / 7.5, 0.0, 1.0)

			imagen.set_pixel(
				x,
				y,
				Color(1.0, 1.0, 1.0, opacidad * opacidad)
			)

	return ImageTexture.create_from_image(imagen)
