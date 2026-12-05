extends SceneTree

const Escena = preload("res://juego/inicio.tscn")
const Trazado = preload("res://mundo/trazado.gd")
const Geo = preload("res://mundo/geografia.gd")
const Datos = preload("res://juego/guardado.gd")

var fallos := 0

func _initialize() -> void:
	call_deferred("probar")

func comprobar(condicion: bool, descripcion: String) -> void:
	if not condicion:
		fallos += 1
		push_error(descripcion)

func probar() -> void:
	var inicio = Escena.instantiate()
	root.add_child(inicio)
	comprobar(inicio.panel.color == Color.BLACK and inicio.banda == null, "Inicio con logotipo sobre negro")
	var logo: TextureRect = inicio.panel.get_child(0)
	await create_timer(1.0).timeout
	comprobar(logo.size.x > 100 and logo.size.y > 100, "El logotipo ocupa un área visible")
	comprobar(logo.texture != null and is_equal_approx(logo.modulate.a, 1.0), "El logotipo cargado se vuelve visible")
	comprobar((logo.position + logo.size / 2.0).is_equal_approx(inicio.panel.size / 2.0), "El logotipo queda centrado")
	await create_timer(3.6).timeout
	comprobar(inicio.banda == null and is_equal_approx(inicio.DURACION_ARRANQUE, 5.0), "El arranque dura cinco segundos")
	var espera := create_timer(2.5)
	while inicio.banda == null and espera.time_left > 0.0:
		await process_frame
	if inicio.banda == null:
		push_error("El menú debe aparecer después del logotipo")
		quit(1)
		return
	comprobar(inicio.banda.get_child(2).text == "Iniciar prueba", "Menú principal en español")
	var version := str(ProjectSettings.get_setting("application/config/version"))
	comprobar(not version.is_empty() and inicio.banda.get_child(1).text.ends_with(version), "Versión de prueba visible en el menú")
	inicio.movil = true
	inicio.comenzar({"semilla": 812, "creativo": false})
	var piso = inicio.piso
	var jugador = inicio.jugador
	comprobar(is_equal_approx(jugador.get_child(0).shape.height, 1.70), "Altura de 170 cm")
	comprobar(jugador.camara.get_parent() == jugador.vista and not jugador.avatar.visible, "Primera persona inicial")
	jugador.cambiar_vista()
	comprobar(jugador.camara.get_parent() == jugador.brazo and jugador.avatar.visible, "Tercera persona")
	await physics_frame
	await physics_frame
	jugador.cambiar_vista()
	comprobar(jugador.camara.get_parent() == jugador.vista and not jugador.avatar.visible, "Regreso a primera persona")
	comprobar(Geo.RADIO * 2 == 100000.0 and Geo.TECHO - Geo.FONDO == 6010.0, "Dimensiones del piso")
	comprobar(Geo.ROCA_MADRE - Geo.FONDO == 10.0, "Intervalo de roca madre")
	comprobar(piso.geo.altura(Vector2(123, 456)) == Geo.new(812).altura(Vector2(123, 456)), "Semilla determinista")
	for i in 40:
		await physics_frame
	comprobar(jugador.is_on_floor(), "El personaje debe aterrizar sobre el terreno")
	comprobar(piso.regiones.size() > 5, "Carga progresiva de regiones")
	comprobar(piso.absoluto(jugador.position).length() < 0.1, "Primera aparición en el centro de la plaza")
	comprobar(is_equal_approx(Trazado.RADIO * 2.0, 3000.0), "Diámetro de la Ciudad de los Inicios")
	comprobar(piso.geo.altura(Vector2(1390, 0)) == Trazado.COTA, "La ciudad tiene terreno nivelado")
	comprobar(absf(piso.geo.altura(Geo.PRADERA_OESTE) - piso.geo.altura(Geo.PRADERA_OESTE + Vector2(490, 0))) < 1.0, "La llanura occidental mantiene un desnivel menor de un metro")
	comprobar(not piso.editar(Vector3(0, Trazado.COTA, 0), -3.0), "La plaza no se puede excavar")
	for cardinal: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
		var puerta := cardinal * Trazado.MURALLA
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				piso.cargar(piso.clave(puerta) + Vector2i(dx, dz))
	await physics_frame
	await physics_frame
	for cardinal: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
		var p := Vector3(cardinal.x, 0, cardinal.y) * Trazado.MURALLA + Vector3.UP * (Trazado.COTA + 1.7)
		var paso := Vector3(cardinal.x, 0, cardinal.y) * 13.0
		var lado := paso.normalized().cross(Vector3.UP) * 32.0
		var espacio: PhysicsDirectSpaceState3D = jugador.get_world_3d().direct_space_state
		comprobar(espacio.intersect_ray(PhysicsRayQueryParameters3D.create(p - paso, p + paso)).is_empty(), "Paso abierto por la puerta cardinal")
		comprobar(not espacio.intersect_ray(PhysicsRayQueryParameters3D.create(p + lado - paso, p + lado + paso)).is_empty(), "La muralla tiene colisión fuera de la puerta")
	await probar_teclado_y_apoyo(jugador)
	await probar_carrera(inicio, jugador)
	var avatar = jugador.avatar
	comprobar(is_instance_valid(avatar.esqueleto) and avatar.indices_huesos.size() in [11, 13],
		"El avatar anima todos los pivotes del esqueleto (incluye las muñecas si están presentes)")
	comprobar(not avatar.indices_huesos.has(-1), "Cada pivote animado tiene su hueso correspondiente")
	var indice_codo: int = avatar.esqueleto.find_bone("Rig_Codo_I")
	comprobar(indice_codo >= 0, "El codo izquierdo está enlazado a la malla")
	var zonas: Array[int] = []
	var contornos := 0
	for nodo: Node in avatar.find_children("*", "MeshInstance3D", true, false):
		var malla := nodo as MeshInstance3D
		for i: int in malla.mesh.get_surface_count():
			var acabado := malla.get_surface_override_material(i) as ShaderMaterial
			if acabado == null:
				continue
			var zona: int = acabado.get_shader_parameter("zona")
			zonas.append(zona)
			if acabado.next_pass != null and zona == 2:
				contornos += 1
	comprobar(zonas.has(0) and zonas.has(1) and zonas.has(2) and contornos == 1,
		"Vestuario, piel y cabello conservan su acabado y solo el cabello tiene contorno")
	avatar.fase = 0.24
	avatar.intensidad = 1.0
	avatar.carrera = 0.0
	avatar.animar(0.0, Vector3.FORWARD * 1.65, false, true)
	var suela_previa: Vector3 = avatar.to_local(avatar.botas[0].global_position)
	comprobar(avatar.apoyados[0] and not avatar.apoyados[1], "Un pie carga el peso mientras el otro avanza")
	avatar.animar(0.05, Vector3.FORWARD * 1.65, false, true)
	var suela_nueva: Vector3 = avatar.to_local(avatar.botas[0].global_position)
	comprobar(absf(suela_nueva.z - suela_previa.z - 0.05 * 1.65) < 0.012, "El pie de apoyo compensa el desplazamiento del cuerpo")
	comprobar(absf(suela_nueva.y) < 0.012, "La suela de apoyo queda a la altura del suelo")
	var codo_previo: Transform3D = avatar.esqueleto.get_bone_global_pose(indice_codo)
	avatar.animar(0.35, Vector3.FORWARD * 4.65, true, true)
	comprobar(not codo_previo.is_equal_approx(avatar.esqueleto.get_bone_global_pose(indice_codo)),
		"La pose del codo cambia al correr y deforma la manga")
	comprobar(avatar.carrera > 0.9 and avatar.torso.rotation.x < -0.14, "Al correr cambia la postura")
	comprobar_ciclos_avatar(avatar)
	jugador.position = Vector3(-1920, 400, -740)
	piso.actualizar(jugador)
	for i in 25:
		await physics_frame
	var arboles := 0
	var frondosos := 0
	for clave: Vector2i in piso.regiones:
		var region = piso.regiones[clave]
		var centro := Vector2(clave * Geo.LADO)
		var puntos: Array[Vector3] = []
		var ancho := Geo.LADO / Geo.PASO + 1
		for z in ancho:
			for x in ancho:
				var local := Vector2(x, z) * Geo.PASO
				puntos.append(Vector3(local.x, piso.geo.altura(centro + local), local.y))
		var hojas: Array[Transform3D] = region.ubicar_pinos(piso.geo, centro, puntos, ancho, piso.calidad, true)
		frondosos += hojas.size()
		for ejemplar: Transform3D in region.ubicar_pinos(piso.geo, centro, puntos, ancho, piso.calidad) + hojas:
			var base: Vector3 = region.to_global(ejemplar.origin)
			var rayo := PhysicsRayQueryParameters3D.create(base + Vector3.UP, base - Vector3.UP)
			rayo.exclude = [jugador.get_rid()]
			var suelo: Dictionary = jugador.get_world_3d().direct_space_state.intersect_ray(rayo)
			comprobar(ejemplar.basis.y.length() >= 4.59, "Un pino adulto supera la altura del jugador")
			comprobar(not suelo.is_empty() and absf(suelo.position.y - base.y) < 0.10, "La base del tronco coincide con la superficie visible")
			arboles += 1
	comprobar(arboles > frondosos and frondosos > 0, "La semilla genera pinos y árboles de hoja ancha")
	var punto_editado: Vector2i = piso.origen + Vector2i(12, 12)
	var original: float = piso.geo.altura(Vector2(punto_editado))
	comprobar(piso.editar(Vector3(12, original, 12), -3.0), "Edición superficial fuera de la ciudad")
	comprobar(float(piso.cambios[punto_editado]) == original - 3.0, "La edición cambia la elevación")
	comprobar(not piso.editar(Vector3(12, Geo.ROCA_MADRE, 12), -3.0), "Rechazo de edición a nivel de roca madre")
	var ruta := "user://aow-prueba-automatizada.dat"
	comprobar(Datos.escribir(ruta, {"semilla": 812, "cambios": piso.cambios}), "Escritura del archivo")
	comprobar(Datos.leer(ruta).get("cambios") == piso.cambios, "Recuperación de las modificaciones")
	DirAccess.remove_absolute(ruta)
	DirAccess.remove_absolute(ruta + ".anterior")
	var costa := Vector2(49880, 0)
	jugador.position = Vector3(costa.x - piso.origen.x, 8, costa.y - piso.origen.y)
	piso.actualizar(jugador)
	comprobar(piso.oceano.visible, "La capa de mar exterior se activa junto a la costa")
	var destino := Vector2(1250, 1300)
	jugador.position = Vector3(destino.x - piso.origen.x, 400, destino.y - piso.origen.y)
	piso.actualizar(jugador)
	comprobar(piso.absoluto(jugador.position) == Vector2(1250, 1300), "El origen flotante conserva las coordenadas absolutas")
	comprobar(not piso.regiones.has(Vector2i.ZERO), "Descarga de regiones lejanas")
	comprobar(piso.regiones.has(piso.clave(Vector2(1250, 1300))), "Carga tras mover el origen")
	inicio.queue_free()
	await process_frame
	print("Primer piso: %d fallos." % fallos)
	quit(1 if fallos else 0)


# Muestrea dos ciclos a la velocidad real de cada marcha con base fija; el avance
# del pie en el espacio local debe cancelar el avance del cuerpo en el mundo.
func comprobar_ciclos_avatar(avatar) -> void:
	var paso_fijo := 1.0 / 120.0
	for corre: bool in [false, true]:
		var rapidez := 5.4 if corre else 2.4
		avatar.fase = 0.0
		avatar.intensidad = 1.0
		avatar.carrera = float(corre)
		avatar.animar(0.0, Vector3.FORWARD * rapidez, corre, true)
		var vuelo := 0
		var doble_apoyo := 0
		var deriva := 0.0
		var penetracion := 0.0
		var salto := 0.0
		var anterior := Vector3.ZERO
		var ultimo_z := [0.0, 0.0]
		var ultimo_talon := [false, false]
		var ultimos_apoyos := [false, false]
		for fotograma in 185:
			avatar.animar(paso_fijo, Vector3.FORWARD * rapidez, corre, true)
			var apoyos: int = int(avatar.apoyados[0]) + int(avatar.apoyados[1])
			vuelo += int(apoyos == 0)
			doble_apoyo += int(apoyos == 2)
			for i in 2:
				var bota: Node3D = avatar.botas[i]
				var talon: Vector3 = avatar.to_local(bota.to_global(Vector3(0.0, 0.0, 0.07)))
				var punta: Vector3 = avatar.to_local(bota.to_global(Vector3(0.0, 0.0, -0.16)))
				var sobre_talon := talon.y <= punta.y + 0.0001
				var contacto := talon if sobre_talon else punta
				if i == 0:
					var pie: Vector3 = avatar.to_local(bota.global_position)
					if fotograma > 0:
						salto = maxf(salto, anterior.distance_to(pie))
					anterior = pie
				if avatar.apoyados[i]:
					penetracion = maxf(penetracion, absf(contacto.y))
					if ultimos_apoyos[i] and ultimo_talon[i] == sobre_talon:
						deriva = maxf(deriva, absf(contacto.z - float(ultimo_z[i]) - paso_fijo * rapidez))
				ultimo_z[i] = contacto.z
				ultimo_talon[i] = sobre_talon
				ultimos_apoyos[i] = avatar.apoyados[i]
		var modo := "carrera" if corre else "marcha"
		comprobar(deriva < 0.012 and penetracion < 0.009, "Talón y punta fijan el apoyo en " + modo + " (deriva/altura " + str(Vector2(deriva, penetracion)) + ")")
		comprobar(salto < 0.09, "La bota no da saltos entre fotogramas en " + modo + " (" + str(salto) + ")")
		comprobar(vuelo > 0 and doble_apoyo == 0 if corre else vuelo == 0 and doble_apoyo > 0,
			"La " + modo + " distingue fase aérea de doble apoyo")
	if avatar.indices_huesos.size() == 13:
		var izquierda: int = avatar.esqueleto.find_bone("Rig_Mano_I")
		var derecha: int = avatar.esqueleto.find_bone("Rig_Mano_D")
		comprobar(izquierda >= 0 and derecha >= 0, "Los dos huesos de la muñeca están enlazados")
		if izquierda >= 0 and derecha >= 0:
			var pose_i: Transform3D = avatar.esqueleto.get_bone_pose(izquierda)
			var pose_d: Transform3D = avatar.esqueleto.get_bone_pose(derecha)
			avatar.animar(0.10, Vector3.FORWARD * 5.4, true, true)
			comprobar(not pose_i.is_equal_approx(avatar.esqueleto.get_bone_pose(izquierda)) and
				not pose_d.is_equal_approx(avatar.esqueleto.get_bone_pose(derecha)),
				"Las dos muñecas cambian su pose local y acompañan el balanceo")

func probar_teclado_y_apoyo(jugador: CharacterBody3D) -> void:
	var aparicion := jugador.position
	jugador.set("creativo", true)
	jugador.call("cambiar_vista")
	jugador.position.y += 0.20
	for i in 20:
		await physics_frame
	comprobar(jugador.is_on_floor(), "En Creativo el jugador aterriza sin presionar ningún botón")
	var avatar: Node3D = jugador.get("avatar")
	var botas: Array[Node3D] = avatar.get("botas")
	for bota in botas:
		comprobar(absf(bota.global_position.y - Trazado.COTA) < 0.012, "La suela queda a ras de la plaza")
	for tecla: Key in [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]:
		var flecha := InputEventKey.new()
		flecha.keycode = tecla
		flecha.physical_keycode = tecla
		flecha.pressed = true
		var antes := jugador.position
		Input.parse_input_event(flecha)
		Input.flush_buffered_events()
		for i in 12:
			await physics_frame
		var direccion := Vector3.ZERO
		match tecla:
			KEY_LEFT: direccion = Vector3.LEFT
			KEY_UP: direccion = Vector3.FORWARD
			KEY_RIGHT: direccion = Vector3.RIGHT
			KEY_DOWN: direccion = Vector3.BACK
		comprobar((jugador.position - antes).dot(direccion) > 0.15, "La flecha mueve al jugador en su dirección")
		var soltar := flecha.duplicate() as InputEventKey
		soltar.pressed = false
		Input.parse_input_event(soltar)
		Input.flush_buffered_events()
		for i in 5:
			await physics_frame
	jugador.set("tocar_salto", true)
	for i in 10:
		await physics_frame
	jugador.set("tocar_salto", false)
	comprobar(jugador.position.y > aparicion.y + 1.0, "Creativo conserva el vuelo al pulsar subir")
	jugador.set("tocar_bajar", true)
	for i in 20:
		await physics_frame
	jugador.set("tocar_bajar", false)
	comprobar(jugador.is_on_floor() and not jugador.get("volando"), "Al descender se recupera el modo terrestre")
	jugador.position = aparicion
	jugador.velocity = Vector3.ZERO
	jugador.set("creativo", false)
	jugador.call("cambiar_vista")


func probar_carrera(inicio: Node, jugador: CharacterBody3D) -> void:
	var aparicion := jugador.position
	var pulsar := InputEventKey.new()
	pulsar.physical_keycode = KEY_R
	pulsar.keycode = KEY_R
	pulsar.pressed = true
	var soltar := pulsar.duplicate() as InputEventKey
	soltar.pressed = false
	Input.parse_input_event(pulsar)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame
	comprobar(jugador.get("carrera_activada"), "R activa la carrera sin mantenerla pulsada")
	Input.parse_input_event(soltar)
	Input.flush_buffered_events()
	Input.action_press("mover_adelante")
	for i in 30:
		await physics_frame
	comprobar(jugador.velocity.z < -5.2, "Con R el jugador alcanza la velocidad de carrera")
	Input.parse_input_event(pulsar)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame
	Input.parse_input_event(soltar)
	Input.flush_buffered_events()
	for i in 20:
		await physics_frame
	comprobar(not jugador.get("carrera_activada") and absf(jugador.velocity.z + 2.4) < 0.05, "Otra pulsación de R devuelve la velocidad de caminata")
	Input.action_release("mover_adelante")
	var tactil: Control = inicio.get("tactil")
	var registro: Array = tactil.get("botones")
	var boton_correr: Button = registro[3].boton
	var dedo := InputEventScreenTouch.new()
	dedo.index = 0
	dedo.position = Vector2(110, tactil.size.y - 100)
	dedo.pressed = true
	tactil.call("_unhandled_input", dedo)
	var toque := InputEventScreenTouch.new()
	toque.index = 1
	toque.position = boton_correr.get_global_rect().get_center()
	toque.pressed = true
	tactil.call("_input", toque)
	comprobar(jugador.get("carrera_activada") and tactil.get("movimiento") == 0, "El botón táctil activa la carrera mientras otro dedo controla el movimiento")
	comprobar(boton_correr.text == "Correr: sí", "El botón indica que la carrera está activa")
	toque.pressed = false
	tactil.call("_input", toque)
	comprobar(jugador.get("carrera_activada"), "Levantar el dedo no desactiva la carrera")
	toque.pressed = true
	tactil.call("_input", toque)
	comprobar(not jugador.get("carrera_activada"), "El segundo toque vuelve a caminar")
	tactil.call("reiniciar")
	jugador.position = aparicion
	jugador.velocity = Vector3.ZERO
