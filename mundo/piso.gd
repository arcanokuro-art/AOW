extends Node3D

const Trazado = preload("res://mundo/trazado.gd")
const AguaExterior = preload("res://mundo/oceano.gdshader")
const Geo = preload("res://mundo/geografia.gd")
const Region = preload("res://mundo/region.gd")

var geo: Geo
var origen := Vector2i.ZERO
var regiones: Dictionary = {}
var cambios: Dictionary = {}
var pendientes: Array[Vector2i] = []
var anterior := Vector2i(2147483647, 2147483647)
var radio := 3
var calidad := 1
var oceano := MeshInstance3D.new()
var agua := ShaderMaterial.new()

func _ready() -> void:
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * 36000.0
	oceano.mesh = plano
	agua.shader = AguaExterior
	oceano.material_override = agua
	oceano.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	oceano.position.y = -0.045
	oceano.hide()
	add_child(oceano)

func actualizar_oceano(jugador: Node3D) -> void:
	var cerca_de_costa := absoluto(jugador.position).length_squared() > 46800.0 * 46800.0
	oceano.visible = cerca_de_costa
	if cerca_de_costa:
		oceano.position.x = jugador.position.x
		oceano.position.z = jugador.position.z
		agua.set_shader_parameter("origen", Vector2(origen))

func absoluto(local: Vector3) -> Vector2:
	return Vector2(local.x, local.z) + Vector2(origen)

func clave(p: Vector2) -> Vector2i:
	return Vector2i((p / Geo.LADO).floor())

func cargar(k: Vector2i) -> void:
	if regiones.has(k):
		return
	var region := Region.new()
	regiones[k] = region
	region.position = posicion(k)
	add_child(region)
	region.construir(geo, k, cambios, calidad)

func posicion(k: Vector2i) -> Vector3:
	var p := k * Geo.LADO - origen
	return Vector3(p.x, 0, p.y)

func actualizar(jugador: Node3D) -> void:
	var k := clave(absoluto(jugador.position))
	if Vector2(jugador.position.x, jugador.position.z).length() > 768:
		var desplazamiento := posicion(k)
		origen = k * Geo.LADO
		jugador.position -= desplazamiento
		jugador.reset_physics_interpolation()
		for region in regiones:
			regiones[region].position = posicion(region)
	actualizar_oceano(jugador)
	if k != anterior:
		anterior = k
		pendientes.clear()
		for region: Vector2i in regiones.keys():
			if maxi(absi(region.x - k.x), absi(region.y - k.y)) > radio:
				retirar(region)
		for z in range(-radio, radio + 1):
			for x in range(-radio, radio + 1):
				var vecino := k + Vector2i(x, z)
				if not regiones.has(vecino) and Vector2(vecino * Geo.LADO + Vector2i(24, 24)).length() <= Geo.RADIO + 35:
					pendientes.append(vecino)
		pendientes.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.distance_squared_to(k) < b.distance_squared_to(k))
	if not pendientes.is_empty():
		cargar(pendientes.pop_front())

func retirar(k: Vector2i) -> void:
	var region: Node3D = regiones[k]
	remove_child(region)
	region.queue_free()
	regiones.erase(k)

func refrescar() -> void:
	for k: Vector2i in regiones.keys():
		retirar(k)
	anterior = Vector2i(2147483647, 2147483647)

func editar(impacto: Vector3, delta: float) -> bool:
	if impacto.y <= Geo.ROCA_MADRE:
		return false
	var centro := Vector2i((absoluto(impacto) / Geo.PASO).round()) * Geo.PASO
	var afectados: Dictionary = {}
	for z in range(-1, 2):
		for x in range(-1, 2):
			var punto := centro + Vector2i(x, z) * Geo.PASO
			if Vector2(punto).length() >= Geo.RADIO or Vector2(punto).length() <= Trazado.MARGEN:
				continue
			var h := float(cambios.get(punto, geo.altura(Vector2(punto))))
			cambios[punto] = clampf(h + delta, Geo.ROCA_MADRE, Geo.TECHO)
			# Las normales compartidas también dependen de la muestra vecina.
			for direccion: Vector2 in [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				var muestra := Vector2(punto) + direccion * Geo.PASO
				for esquina: Vector2 in [Vector2.ZERO, Vector2.LEFT, Vector2.UP, Vector2(-1, -1)]:
					afectados[clave(muestra + esquina)] = true
	for k: Vector2i in afectados:
		if regiones.has(k):
			retirar(k)
			cargar(k)
	return not afectados.is_empty()
