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
	root.add_child(inicio)
	comprobar(inicio.banda.get_child(2).text == "Iniciar prueba", "Menú principal en español")
	inicio.comenzar({"semilla": 812, "creativo": false})
	var piso = inicio.piso
	var jugador = inicio.jugador
	comprobar(Geo.RADIO * 2 == 100000.0 and Geo.TECHO - Geo.FONDO == 6010.0, "Dimensiones del piso")
	comprobar(Geo.ROCA_MADRE - Geo.FONDO == 10.0, "Intervalo de roca madre")
	comprobar(piso.geo.altura(Vector2(123, 456)) == Geo.new(812).altura(Vector2(123, 456)), "Semilla determinista")
	for i in 40:
		await physics_frame
	comprobar(jugador.is_on_floor(), "El personaje debe aterrizar sobre el terreno")
	comprobar(piso.regiones.size() > 5, "Carga progresiva de regiones")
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
