extends SceneTree

const Escena = preload("res://juego/inicio.tscn")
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
	var inicio_ms := Time.get_ticks_msec()
	root.add_child(inicio)
	comprobar(inicio.panel.color == Color.BLACK and inicio.banda == null, "Inicio con logotipo sobre negro")
	var logo: TextureRect = inicio.panel.get_child(0)
	await create_timer(1.0).timeout
	comprobar(logo.size.x > 100 and logo.size.y > 100, "El logotipo ocupa un área visible")
	comprobar(logo.texture != null and is_equal_approx(logo.modulate.a, 1.0), "El logotipo cargado se vuelve visible")
	comprobar((logo.position + logo.size / 2.0).is_equal_approx(inicio.panel.size / 2.0), "El logotipo queda centrado")
	var espera := create_timer(6.0)
	while inicio.banda == null and espera.time_left > 0.0:
		await process_frame
	if inicio.banda == null:
		push_error("El menú debe aparecer después del logotipo")
		quit(1)
		return
	comprobar(Time.get_ticks_msec() - inicio_ms >= 4900, "El arranque dura cinco segundos")
	comprobar(inicio.banda.get_child(2).text == "Iniciar prueba", "Menú principal en español")
	var version := str(ProjectSettings.get_setting("application/config/version"))
	comprobar(not version.is_empty() and inicio.banda.get_child(1).text.ends_with(version), "Versión de prueba visible en el menú")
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
	var avatar = jugador.avatar
	avatar.animar(0.10, Vector3.FORWARD * 5.2, false, true)
	comprobar(absf(avatar.piernas[0].rotation.x) > 0.1, "La zancada mueve las piernas")
	comprobar(is_equal_approx(avatar.piernas[0].rotation.x, -avatar.piernas[1].rotation.x), "Los pies alternan la zancada")
	avatar.animar(0.20, Vector3.FORWARD * 9.0, true, true)
	comprobar(avatar.carrera > 0.9 and avatar.torso.rotation.x < -0.1, "Al correr cambia la postura")
	var arboles := 0
	for clave: Vector2i in piso.regiones:
		var region = piso.regiones[clave]
		var centro := Vector2(clave * Geo.LADO)
		var puntos: Array[Vector3] = []
		var ancho := Geo.LADO / Geo.PASO + 1
		for z in ancho:
			for x in ancho:
				var local := Vector2(x, z) * Geo.PASO
				puntos.append(Vector3(local.x, piso.geo.altura(centro + local), local.y))
		for ejemplar: Transform3D in region.ubicar_pinos(piso.geo, centro, puntos, ancho, piso.calidad):
			var base: Vector3 = region.to_global(ejemplar.origin)
			var rayo := PhysicsRayQueryParameters3D.create(base + Vector3.UP, base - Vector3.UP)
			rayo.exclude = [jugador.get_rid()]
			var suelo: Dictionary = jugador.get_world_3d().direct_space_state.intersect_ray(rayo)
			comprobar(ejemplar.basis.y.length() >= 4.59, "Un pino adulto supera la altura del jugador")
			comprobar(not suelo.is_empty() and absf(suelo.position.y - base.y) < 0.10, "La base del tronco coincide con la superficie visible")
			arboles += 1
	comprobar(arboles > 0, "La semilla de prueba genera pinos")
	var original: float = piso.geo.altura(Vector2.ZERO)
	comprobar(piso.editar(Vector3(0, original, 0), -3.0), "Edición superficial")
	comprobar(float(piso.cambios[Vector2i.ZERO]) == original - 3.0, "La edición cambia la elevación")
	comprobar(not piso.editar(Vector3(0, Geo.ROCA_MADRE, 0), -3.0), "Rechazo de edición a nivel de roca madre")
	var ruta := "user://aow-prueba-automatizada.dat"
	comprobar(Datos.escribir(ruta, {"semilla": 812, "cambios": piso.cambios}), "Escritura del archivo")
	comprobar(Datos.leer(ruta).get("cambios") == piso.cambios, "Recuperación de las modificaciones")
	DirAccess.remove_absolute(ruta)
	DirAccess.remove_absolute(ruta + ".anterior")
	jugador.position = Vector3(1250, 400, 1300)
	piso.actualizar(jugador)
	comprobar(piso.absoluto(jugador.position) == Vector2(1250, 1300), "El origen flotante conserva las coordenadas absolutas")
	comprobar(not piso.regiones.has(Vector2i.ZERO), "Descarga de regiones lejanas")
	comprobar(piso.regiones.has(piso.clave(Vector2(1250, 1300))), "Carga tras mover el origen")
	inicio.queue_free()
	await process_frame
	print("Primer piso: %d fallos." % fallos)
	quit(1 if fallos else 0)
