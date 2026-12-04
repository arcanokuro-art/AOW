extends Node

const DURACION_ARRANQUE := 5.0
const DURACION_FUNDIDO := 0.5
const LogoZaskar = preload("res://interfaz/recursos/zaskar.png")

const Trazado = preload("res://mundo/trazado.gd")
const Piso = preload("res://mundo/piso.gd")
const Geo = preload("res://mundo/geografia.gd")
const Jugador = preload("res://juego/jugador.gd")
const Datos = preload("res://juego/guardado.gd")
const Tactil = preload("res://interfaz/tactil.gd")

var piso: Piso
var jugador: Jugador
var sol: DirectionalLight3D
var ambiente: Environment
var lienzo := CanvasLayer.new()
var panel: Control
var banda: VBoxContainer
var hud: Control
var estado: Label
var tactil: Tactil
var edicion_pendiente := 0.0
var ajustes := {"calidad": 1, "distancia": 3, "sensibilidad": 0.0024, "volumen": 80, "pantalla": 0, "resolucion": 0}
var movil := OS.has_feature("android")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(lienzo)
	ajustes.merge(Datos.leer(Datos.AJUSTES), true)
	aplicar_ajustes()
	mostrar_arranque()

func mostrar_arranque() -> void:
	var fondo := ColorRect.new()
	panel = fondo
	fondo.color = Color.BLACK
	lienzo.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var logo := TextureRect.new()
	logo.texture = LogoZaskar
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.modulate.a = 0.0
	fondo.add_child(logo)
	logo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	logo.set_anchor(SIDE_LEFT, 0.19, true)
	logo.set_anchor(SIDE_RIGHT, 0.81, true)
	await get_tree().process_frame
	var animacion := create_tween().set_trans(Tween.TRANS_SINE)
	animacion.tween_property(logo, "modulate:a", 1.0, DURACION_FUNDIDO)
	animacion.tween_interval(DURACION_ARRANQUE - 2.0 * DURACION_FUNDIDO)
	animacion.tween_property(logo, "modulate:a", 0.0, DURACION_FUNDIDO)
	animacion.tween_callback(menu)

func limpiar() -> void:
	if is_instance_valid(panel):
		lienzo.remove_child(panel)
		panel.queue_free()
		panel = null

func ventana(titulo: String, subtitulo: String) -> void:
	limpiar()
	var fondo := ColorRect.new()
	panel = fondo
	lienzo.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.color = Color("132a27") if jugador == null else Color(0.025, 0.08, 0.07, 0.91)
	var centro := CenterContainer.new()
	panel.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	banda = VBoxContainer.new()
	banda.custom_minimum_size.x = 360
	banda.add_theme_constant_override("separation", 10)
	centro.add_child(banda)
	etiqueta(titulo, 36)
	etiqueta(subtitulo, 18)

func etiqueta(valor: String, tamano: int) -> Label:
	var texto := Label.new()
	texto.text = valor
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", tamano)
	banda.add_child(texto)
	return texto

func boton(nombre: String, accion: Callable) -> Button:
	var control := Button.new()
	control.text = nombre
	control.custom_minimum_size.y = 45
	control.pressed.connect(accion)
	banda.add_child(control)
	return control

func menu() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ventana("ASCENSION OF WORLDS", "Desarrollado por ZASKAR · " + str(ProjectSettings.get_setting("application/config/version")))
	boton("Iniciar prueba", nueva)
	var partida := Datos.leer(Datos.ARCHIVO)
	boton("Continuar", func() -> void: comenzar(partida)).disabled = partida.is_empty()
	boton("Configuración", configuracion)
	boton("Salir", get_tree().quit)

func nueva() -> void:
	ventana("Iniciar prueba", "Primer piso · Un jugador")
	var semilla := LineEdit.new()
	semilla.placeholder_text = "Semilla numérica (opcional)"
	semilla.max_length = 10
	banda.add_child(semilla)
	boton("Creativo", func() -> void: partida_nueva(semilla.text, true))
	boton("Supervivencia", func() -> void: partida_nueva(semilla.text, false))
	boton("Volver", menu)

func partida_nueva(semilla: String, creativo: bool) -> void:
	if Datos.leer(Datos.ARCHIVO).is_empty():
		comenzar({"semilla": valor_semilla(semilla), "creativo": creativo})
		return
	ventana("Nueva partida", "Al guardar se sustituirá el mundo anterior.")
	boton("Iniciar mundo", func() -> void: comenzar({"semilla": valor_semilla(semilla), "creativo": creativo}))
	boton("Volver", nueva)

func valor_semilla(valor: String) -> int:
	return clampi(valor.to_int(), -2147483647, 2147483646) if valor.is_valid_int() else randi_range(1, 2000000000)

func comenzar(datos: Dictionary) -> void:
	limpiar()
	piso = Piso.new()
	piso.process_mode = Node.PROCESS_MODE_PAUSABLE
	piso.geo = Geo.new(int(datos.get("semilla", 24680)))
	piso.cambios = datos.get("cambios", {})
	add_child(piso)
	var cielo := WorldEnvironment.new()
	ambiente = Environment.new()
	ambiente.background_mode = Environment.BG_SKY
	ambiente.sky = Sky.new()
	var material_cielo := ProceduralSkyMaterial.new()
	material_cielo.sky_top_color = Color("436c9c")
	material_cielo.sky_horizon_color = Color("b7d3da")
	ambiente.sky.sky_material = material_cielo
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("c6d6e2")
	ambiente.ambient_light_energy = 0.55
	ambiente.fog_light_color = Color("abc8cf")
	cielo.environment = ambiente
	piso.add_child(cielo)
	sol = DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-43, -32, 0)
	sol.light_color = Color("fff1d5")
	sol.light_energy = 1.0
	piso.add_child(sol)
	jugador = Jugador.new()
	jugador.creativo = bool(datos.get("creativo", false))
	var aparicion := Vector3(0, Trazado.COTA + Jugador.ALTURA / 2.0 + 0.10, 0)
	var posicion: Vector3 = datos.get("posicion", aparicion)
	var horizontal := Vector2(posicion.x, posicion.z)
	if not datos.has("ciudad_inicios"):
		if horizontal.length() <= Trazado.MARGEN:
			posicion = aparicion
		else:
			posicion.y = maxf(posicion.y, piso.geo.altura(horizontal) + Jugador.ALTURA / 2.0 + 0.1)
	piso.origen = piso.clave(Vector2(posicion.x, posicion.z)) * Geo.LADO
	jugador.position = posicion - Vector3(piso.origen.x, 0, piso.origen.y)
	piso.add_child(jugador)
	aplicar_ajustes()
	piso.cargar(piso.clave(piso.absoluto(jugador.position)))
	crear_hud()
	reanudar()

func crear_hud() -> void:
	hud = Control.new()
	hud.process_mode = Node.PROCESS_MODE_PAUSABLE
	lienzo.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	estado = Label.new()
	estado.position = Vector2(16, 12)
	hud.add_child(estado)
	var mira := Label.new()
	mira.text = "+"
	hud.add_child(mira)
	mira.set_anchors_preset(Control.PRESET_CENTER)
	mira.position -= Vector2(5, 12)
	if movil:
		tactil = Tactil.new()
		tactil.jugador = jugador
		hud.add_child(tactil)
		var controles := VBoxContainer.new()
		hud.add_child(controles)
		controles.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		controles.offset_left = -145
		controles.offset_top = -338 if jugador.creativo else -200
		controles.offset_right = -14
		controles.offset_bottom = -12
		tocar_boton(controles, "Pausar", pausa)
		tocar_boton(controles, "Cambiar vista", jugador.cambiar_vista)
		tocar_boton(controles, "Subir" if jugador.creativo else "Saltar", func() -> void: jugador.tocar_salto = true, func() -> void: jugador.tocar_salto = false)
		var carrera := tocar_boton(controles, "Correr", jugador.alternar_carrera)
		jugador.carrera_cambiada.connect(func(activa: bool) -> void:
			carrera.text = "Correr: sí" if activa else "Correr")
		if jugador.creativo:
			tocar_boton(controles, "Bajar", func() -> void: jugador.tocar_bajar = true, func() -> void: jugador.tocar_bajar = false)
			tocar_boton(controles, "Excavar", func() -> void: edicion_pendiente = -3.0)
			tocar_boton(controles, "Añadir", func() -> void: edicion_pendiente = 3.0)

func tocar_boton(contenedor: Control, nombre: String, pulsar: Callable, soltar := Callable()) -> Button:
	var control := Button.new()
	control.text = nombre
	control.custom_minimum_size.y = 42
	contenedor.add_child(control)
	tactil.registrar(control, pulsar, soltar)
	return control

func _physics_process(_delta: float) -> void:
	if jugador == null or get_tree().paused:
		return
	var p := piso.absoluto(jugador.position)
	if p.length() > Geo.RADIO - 1.0:
		p = p.limit_length(Geo.RADIO - 1.0) - Vector2(piso.origen)
		jugador.position.x = p.x
		jugador.position.z = p.y
	if jugador.salud <= 0:
		jugador.position = Vector3(-piso.origen.x, Trazado.COTA + Jugador.ALTURA / 2.0 + 0.1, -piso.origen.y)
		jugador.velocity = Vector3.ZERO
		jugador.salud = 100
	piso.actualizar(jugador)
	if edicion_pendiente != 0.0:
		editar(edicion_pendiente)
		edicion_pendiente = 0.0
	var lugar := "Ciudad de los Inicios" if p.length_squared() <= Trazado.RADIO * Trazado.RADIO else "Primer piso"
	estado.text = lugar + (" · Creativo" if jugador.creativo else " · Supervivencia · Salud %d" % jugador.salud)
	if jugador.carrera_activada:
		estado.text += " · Carrera activa"
	var alcance := float(piso.radio * Geo.LADO + 35)
	jugador.camara.far = 14000.0 if piso.oceano.visible else alcance

func _unhandled_input(evento: InputEvent) -> void:
	if jugador == null:
		return
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_ESCAPE:
		if get_tree().paused:
			reanudar()
		else:
			pausa()
	if get_tree().paused or movil:
		return
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.physical_keycode == KEY_V:
		jugador.cambiar_vista()
	elif evento is InputEventMouseMotion:
		jugador.mirar(evento.relative)
	elif evento is InputEventMouseButton and evento.pressed:
		if evento.button_index == MOUSE_BUTTON_LEFT:
			edicion_pendiente = -3.0
		elif evento.button_index == MOUSE_BUTTON_RIGHT:
			edicion_pendiente = 3.0

func editar(delta: float) -> void:
	if not jugador.creativo:
		return
	var camara := jugador.camara
	var desde := camara.global_position
	var consulta := PhysicsRayQueryParameters3D.create(desde, desde - camara.global_basis.z * 24.0)
	consulta.exclude = [jugador.get_rid()]
	var resultado := jugador.get_world_3d().direct_space_state.intersect_ray(consulta)
	if not resultado.is_empty() and jugador.vista.global_position.distance_to(resultado.position) > 5.0 and jugador.vista.global_position.distance_to(resultado.position) <= 24.0:
		piso.editar(resultado.position, delta)

func pausa() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.hide()
	edicion_pendiente = 0.0
	if is_instance_valid(tactil):
		tactil.reiniciar()
	ventana("Pausa", "Primer piso")
	boton("Continuar", reanudar)
	var cambiar := boton("Vista: " + jugador.nombre_vista(), func() -> void:
		jugador.cambiar_vista()
		pausa())
	cambiar.tooltip_text = "Alternar entre primera y tercera persona"
	var aviso := etiqueta("", 16)
	boton("Guardar", func() -> void: aviso.text = "Partida guardada" if guardar() else "No se pudo guardar la partida")
	boton("Configuración", configuracion)
	boton("Regresar al menú", salir_mundo)
	if not movil:
		etiqueta("WASD o flechas · R: correr/caminar · V: cambiar vista", 16)
		if jugador.creativo:
			etiqueta("Volar: Espacio/Ctrl · Editar: clic izq./der.", 16)

func reanudar() -> void:
	limpiar()
	jugador.tocar_salto = false
	jugador.tocar_bajar = false
	jugador.tocar_movimiento = Vector2.ZERO
	hud.show()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if movil else Input.MOUSE_MODE_CAPTURED

func guardar() -> bool:
	var p := piso.absoluto(jugador.position)
	return Datos.escribir(Datos.ARCHIVO, {
		"semilla": piso.geo.relieve.seed,
		"ciudad_inicios": true,
		"posicion": Vector3(p.x, jugador.position.y, p.y),
		"creativo": jugador.creativo,
		"cambios": piso.cambios,
	})

func salir_mundo() -> void:
	piso.queue_free()
	hud.queue_free()
	jugador = null
	piso = null
	menu()

func selector(nombre: String, clave: String, opciones: Array[String], minimo := 0) -> void:
	var fila := HBoxContainer.new()
	banda.add_child(fila)
	var texto := Label.new()
	texto.text = nombre
	texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(texto)
	var lista := OptionButton.new()
	for opcion in opciones:
		lista.add_item(opcion)
	fila.add_child(lista)
	lista.select(clampi(int(ajustes[clave]) - minimo, 0, opciones.size() - 1))
	lista.item_selected.connect(func(i: int) -> void: ajustes[clave] = i + minimo)

func configuracion() -> void:
	ventana("Configuración", "Gráficos y controles")
	selector("Calidad gráfica", "calidad", ["Bajo", "Medio", "Alto"])
	selector("Distancia de renderizado", "distancia", ["96 m", "144 m", "192 m", "240 m"], 2)
	if not movil:
		selector("Modo de pantalla", "pantalla", ["Ventana", "Pantalla completa"])
		selector("Resolución", "resolucion", ["1152 × 648", "1280 × 720", "1600 × 900"])
	deslizador("Sensibilidad", "sensibilidad", 0.0008, 0.008, 0.0001)
	deslizador("Volumen", "volumen", 0, 100, 1)
	var aviso := etiqueta("", 16)
	boton("Aplicar", func() -> void:
		aplicar_ajustes()
		aviso.text = "Configuración guardada" if Datos.escribir(Datos.AJUSTES, ajustes) else "No se pudo guardar la configuración")
	if jugador == null:
		boton("Volver", menu)
	else:
		boton("Volver", pausa)

func deslizador(nombre: String, clave: String, minimo: float, maximo: float, paso: float) -> void:
	var fila := HBoxContainer.new()
	banda.add_child(fila)
	var texto := Label.new()
	texto.text = nombre
	texto.custom_minimum_size.x = 120
	fila.add_child(texto)
	var control := HSlider.new()
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.min_value = minimo
	control.max_value = maximo
	control.step = paso
	control.value = ajustes[clave]
	fila.add_child(control)
	control.value_changed.connect(func(valor: float) -> void: ajustes[clave] = valor)

func aplicar_ajustes() -> void:
	if not movil and DisplayServer.get_name() != "headless":
		var resoluciones := [Vector2i(1152, 648), Vector2i(1280, 720), Vector2i(1600, 900)]
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if ajustes.pantalla else DisplayServer.WINDOW_MODE_WINDOWED)
		if not ajustes.pantalla:
			DisplayServer.window_set_size(resoluciones[clampi(int(ajustes.resolucion), 0, 2)])
	AudioServer.set_bus_volume_db(0, linear_to_db(float(ajustes.volumen) / 100.0))
	if jugador == null:
		return
	var calidad := clampi(int(ajustes.calidad), 0, 2)
	var radio := clampi(int(ajustes.distancia), 2, 5)
	if calidad != piso.calidad or radio != piso.radio:
		piso.calidad = calidad
		piso.radio = radio
		piso.refrescar()
	jugador.sensibilidad = float(ajustes.sensibilidad)
	jugador.camara.far = float(radio * Geo.LADO + 35)
	sol.shadow_enabled = calidad > 0
	sol.directional_shadow_max_distance = 42.0 if calidad == 1 else 70.0
	ambiente.fog_enabled = true
	ambiente.fog_density = 0.95 / float(radio * Geo.LADO + 35)
