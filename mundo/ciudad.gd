extends Node3D

const Trazado = preload("res://mundo/trazado.gd")
const Arbol = preload("res://mundo/arbol.gd")

const COLORES := {
	"losa": "c2a68c", "piedra": "9d938b", "sillar": "cab4a1",
	"madera": "4d3641", "ocaso": "a4554e", "indigo": "435e79",
	"musgo": "45746b", "yeso": "edcbaa", "rosa": "c28c79",
	"crema": "ebdabe", "cristal": "344d64", "oro": "e7b975",
	"agua": "498c9a", "seto": "517851", "lona": "587b80",
}

static var caja_malla := BoxMesh.new()
static var techo_malla := PrismMesh.new()
static var acabados: Dictionary = {}

var superficies: Dictionary = {}
var cuerpo := StaticBody3D.new()
var origen: Vector2
var calidad: int

func construir(clave: Vector2i, detalle: int) -> void:
	origen = Vector2(clave * Trazado.LOTE)
	calidad = detalle
	add_child(cuerpo)
	var centro := Trazado.centro_lote(clave)
	if Trazado.construible(centro):
		barrio(clave, centro)
	if centro.length() < 100.0:
		plaza(centro)
	if absf(centro.length() - Trazado.MURALLA) < 75.0:
		muralla()
	for tono: String in superficies:
		var superficie: SurfaceTool = superficies[tono]
		var visual := MeshInstance3D.new()
		visual.mesh = superficie.commit()
		visual.material_override = material(tono)
		add_child(visual)

func material(tono: String) -> StandardMaterial3D:
	if not acabados.has(tono):
		var acabado := StandardMaterial3D.new()
		acabado.albedo_color = Color(COLORES[tono])
		acabado.roughness = 0.87
		if tono == "oro":
			acabado.emission_enabled = true
			acabado.emission = Color("cb8f42")
			acabado.emission_energy_multiplier = 0.33
		acabados[tono] = acabado
	return acabados[tono]

func es_de_region(p: Vector2) -> bool:
	return Vector2i((p / Trazado.LOTE).floor()) == Vector2i(origen / Trazado.LOTE)

func pieza(p: Vector2, altura: float, tamano: Vector3, tono: String, giro := 0.0, colision := false, tejado := false) -> void:
	var pos := Vector3(p.x - origen.x, Trazado.COTA + altura, p.y - origen.y)
	var orientacion := Basis(Vector3.UP, giro)
	if not superficies.has(tono):
		var superficie := SurfaceTool.new()
		superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
		superficies[tono] = superficie
	superficies[tono].append_from(techo_malla if tejado else caja_malla, 0, Transform3D(orientacion.scaled_local(tamano), pos))
	if colision:
		var forma := BoxShape3D.new()
		forma.size = tamano
		var nodo := CollisionShape3D.new()
		nodo.shape = forma
		nodo.transform = Transform3D(orientacion, pos)
		cuerpo.add_child(nodo)

func barrio(clave: Vector2i, centro: Vector2) -> void:
	var selector := posmod(clave.x * 11 + clave.y * 19, 17)
	if selector < 3:
		jardin(centro)
		return
	var pisos := 10.0 if selector % 3 else 14.0
	var ancho := 17.0 + float(selector % 4)
	var fondo := 12.0 + float(selector % 3)
	var giro := PI if centro.y < 0 else 0.0
	if absf(centro.x) < absf(centro.y) and selector % 4 == 1:
		giro = PI / 2.0 if centro.x > 0 else -PI / 2.0
	casa(centro + Vector2(-10, 0), ancho, fondo, pisos, selector, giro)
	casa(centro + Vector2(10, 3), 12.0, 11.0, 7.0, selector + 1, giro)
	farol(centro + Vector2(0, -19))

func casa(p: Vector2, ancho: float, fondo: float, alto: float, variante: int, giro: float) -> void:
	var paredes: Array[String] = ["yeso", "rosa", "crema"]
	var tejados: Array[String] = ["ocaso", "indigo", "musgo"]
	var frente := Vector2(-sin(giro), -cos(giro))
	var lado := frente.orthogonal()
	pieza(p, alto * 0.5, Vector3(ancho, alto, fondo), paredes[variante % 3], giro, true)
	pieza(p, alto + 1.55, Vector3(ancho + 1.4, 3.3, fondo + 1.1), tejados[variante % 3], giro, false, true)
	pieza(p, 0.44, Vector3(ancho + 0.32, 0.88, fondo + 0.26), "piedra", giro)
	pieza(p, alto * 0.57, Vector3(ancho + 0.14, 0.30, fondo + 0.15), "madera", giro)
	pieza(p + frente * (fondo * 0.5 + 0.10), 1.32, Vector3(1.9, 2.64, 0.23), "madera", giro)
	if calidad == 0:
		return
	pieza(p - frente * 1.9 + lado * 2.8, alto + 2.7, Vector3(1.12, 3.1, 1.05), "piedra", giro)
	for nivel in 2:
		for i in [-1, 1]:
			var ventana := p + frente * (fondo * 0.5 + 0.09) + lado * float(i) * ancho * 0.29
			var y := alto * (0.31 + nivel * 0.42)
			pieza(ventana, y, Vector3(1.7, 1.95, 0.28), "madera", giro)
			pieza(ventana + frente * 0.17, y, Vector3(1.25, 1.55, 0.12), "cristal", giro)
			pieza(ventana + frente * 0.24, y, Vector3(0.08, 1.54, 0.08), "sillar", giro)

func jardin(p: Vector2) -> void:
	pieza(p, 0.17, Vector3(23, 0.32, 24), "losa")
	for lado: float in [-1.0, 1.0]:
		pieza(p + Vector2(lado * 10.5, 0), 0.56, Vector3(1.1, 1.1, 21), "seto")
		arbol(p + Vector2(lado * 5.5, 3.0), 7.0)
	banco(p + Vector2(0, -6))

func arbol(p: Vector2, alto: float) -> void:
	var copa := MeshInstance3D.new()
	copa.mesh = Arbol.obtener_malla()
	copa.position = Vector3(p.x - origen.x, Trazado.COTA, p.y - origen.y)
	copa.scale = Vector3.ONE * alto
	add_child(copa)

func plaza(centro: Vector2) -> void:
	if not Trazado.plaza(centro):
		return
	for esquina: Vector2 in [Vector2(-36, -36), Vector2(36, -36), Vector2(-36, 36), Vector2(36, 36)]:
		if not es_de_region(esquina):
			continue
		fuente(esquina)
		arbol(esquina + esquina.sign() * 12.0, 8.2)
		farol(esquina - esquina.sign() * 11.0)
		banco(esquina + Vector2(0, 8))
	for puesto: Vector2 in [Vector2(-34, -55), Vector2(-17, -55), Vector2(17, -55), Vector2(34, -55),
			Vector2(-34, 55), Vector2(-17, 55), Vector2(17, 55), Vector2(34, 55)]:
		if es_de_region(puesto):
			mercado(puesto)
	pieza(centro, 0.025, Vector3(5, 0.035, 5), "sillar", PI / 4)

func fuente(p: Vector2) -> void:
	pieza(p, 0.28, Vector3(8, 0.56, 8), "piedra")
	pieza(p, 0.55, Vector3(7, 0.12, 7), "agua")
	for lado: float in [-1.0, 1.0]:
		pieza(p + Vector2(lado * 3.75, 0), 0.65, Vector3(0.55, 1.3, 8), "sillar", 0.0, true)
		pieza(p + Vector2(0, lado * 3.75), 0.65, Vector3(7, 1.3, 0.55), "sillar", 0.0, true)
	pieza(p, 1.28, Vector3(1.25, 2.55, 1.25), "sillar")
	pieza(p, 2.48, Vector3(2.5, 0.35, 2.5), "piedra")
	pieza(p, 2.69, Vector3(1.85, 0.13, 1.85), "agua")

func banco(p: Vector2) -> void:
	pieza(p, 0.56, Vector3(2.6, 0.15, 0.68), "madera")
	pieza(p + Vector2(0, 0.34), 0.855, Vector3(2.6, 0.45, 0.14), "madera")
	for lado: float in [-1.0, 1.0]:
		pieza(p + Vector2(lado * 0.96, 0), 0.28, Vector3(0.17, 0.56, 0.42), "piedra")

func farol(p: Vector2) -> void:
	pieza(p, 1.55, Vector3(0.17, 3.1, 0.17), "madera")
	pieza(p, 3.18, Vector3(0.44, 0.55, 0.44), "oro")
	pieza(p, 3.51, Vector3(0.58, 0.17, 0.58), "piedra")

func mercado(p: Vector2) -> void:
	pieza(p, 0.66, Vector3(4.0, 1.32, 1.35), "madera", 0.0, true)
	for esquina: Vector2 in [Vector2(-2, -1.1), Vector2(2, -1.1), Vector2(-2, 1.1), Vector2(2, 1.1)]:
		pieza(p + esquina, 1.47, Vector3(0.14, 2.94, 0.14), "madera")
	pieza(p, 3.15, Vector3(4.8, 0.90, 3.0), "lona" if p.x < 0 else "ocaso", 0.0, false, true)
	pieza(p, 2.8, Vector3(4.85, 0.18, 3.05), "crema")

func muralla() -> void:
	var abertura := asin(Trazado.SEMIPUERTA / Trazado.MURALLA)
	for cuadrante in 4:
		var eje := cuadrante * PI / 2.0
		var inicio := eje + abertura
		var paso := (PI / 2.0 - 2.0 * abertura) / 64.0
		for tramo in 64:
			var angulo := inicio + (tramo + 0.5) * paso
			var p := Vector2.from_angle(angulo) * Trazado.MURALLA
			if not es_de_region(p):
				continue
			var largo := 2.0 * Trazado.MURALLA * sin(paso * 0.5) + 0.24
			var giro := -angulo - PI / 2.0
			pieza(p, 5.3, Vector3(largo, 10.9, 6), "piedra", giro, true)
			pieza(p, 10.9, Vector3(largo, 0.8, 6.45), "sillar", giro)
			if calidad > 0:
				for i in 7:
					var merlon := p + Vector2.from_angle(angulo).orthogonal() * (i - 3) * largo / 7.0
					pieza(merlon, 11.72, Vector3(2.6, 1.12, 5.9), "piedra", giro)
			if tramo % 8 == 4:
				torre(p, 14.5)
		var centro := Vector2.from_angle(eje) * Trazado.MURALLA
		if es_de_region(centro):
			puerta(centro, eje)

func puerta(p: Vector2, eje: float) -> void:
	var tangente := Vector2.from_angle(eje).orthogonal()
	var giro := -eje - PI / 2.0
	for lado: float in [-1.0, 1.0]:
		torre(p + tangente * lado * 14.5, 17.0)
		pieza(p + tangente * lado * 9.4, 3.4, Vector3(2, 6.8, 7), "sillar", giro, true)
	pieza(p, 8.4, Vector3(22, 3.2, 7.1), "piedra", giro, true)
	pieza(p, 10.35, Vector3(23.0, 0.7, 7.5), "sillar", giro)
	pieza(p, 12, Vector3(22.0, 3.0, 8.1), "indigo", giro, false, true)
	var nombres: Array[String] = ["Este", "Sur", "Oeste", "Norte"]
	var cardinal := posmod(roundi(eje / (PI / 2.0)), nombres.size())
	var letrero := Label3D.new()
	letrero.text = "Puerta " + nombres[cardinal]
	letrero.font_size = 56
	letrero.pixel_size = 0.022
	letrero.outline_size = 7
	letrero.rotation.y = -eje - PI / 2.0
	var interior := p - Vector2.from_angle(eje) * 3.65 - origen
	letrero.position = Vector3(interior.x, Trazado.COTA + 8.8, interior.y)
	add_child(letrero)

func torre(p: Vector2, alto: float) -> void:
	pieza(p, alto * 0.5, Vector3(10, alto, 10), "piedra", 0.0, true)
	pieza(p, alto, Vector3(11.2, 1.05, 11.2), "sillar")
	pieza(p, alto + 1.8, Vector3(11.9, 3.7, 11.9), "ocaso", 0.0, false, true)
