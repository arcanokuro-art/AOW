extends Node3D

const LADOS := 16
const MUSLO := 0.398
const PANTORRILLA := 0.46
const CADERA := MUSLO + PANTORRILLA
const DUNAS := Color("c79859")
const MAR := Color("254d50")
const MANGA := Color("355b61")
const CUERO := Color("4d3532")
const PANTALON := Color("303743")
const PIEL := Color("c98d73")
const PELO := Color("29242d")

var torso := Node3D.new()
var brazos: Array[Node3D] = []
var piernas: Array[Node3D] = []
var rodillas: Array[Node3D] = []
var codos: Array[Node3D] = []
var botas: Array[Node3D] = []
var fase := 0.0
var intensidad := 0.0
var carrera := 0.0
var apoyados: Array[bool] = [true, true]

func _ready() -> void:
	add_child(torso)
	# Las secciones se solapan en codos y rodillas para que la ropa conserve su silueta al moverse.
	prenda(torso, Vector3.ZERO, [
		Vector3(0.765, 0.168, 0.119), Vector3(0.845, 0.162, 0.107), Vector3(1.015, 0.140, 0.091),
		Vector3(1.17, 0.173, 0.103), Vector3(1.265, 0.168, 0.085), Vector3(1.33, 0.076, 0.065),
	], MAR)
	prenda(torso, Vector3.ZERO, [
		Vector3(0.965, 0.149, 0.102), Vector3(0.997, 0.149, 0.102), Vector3(1.014, 0.144, 0.096),
	], CUERO)
	var bufanda := Color("a74647")
	prenda(torso, Vector3(0, 0, -0.012), [
		Vector3(1.271, 0.097, 0.104), Vector3(1.31, 0.085, 0.082),
		Vector3(1.347, 0.066, 0.066), Vector3(1.375, 0.053, 0.052),
	], bufanda)
	prenda(torso, Vector3(-0.055, 0, -0.097), [
		Vector3(1.147, 0.021, 0.020), Vector3(1.211, 0.037, 0.026),
		Vector3(1.306, 0.037, 0.032),
	], bufanda)
	detalle(torso, Vector3(0.020, 1.00, -0.107), Vector3(0.067, 0.047, 0.020), DUNAS)
	detalle(torso, Vector3(0.012, 1.15, -0.113), Vector3(0.022, 0.28, 0.016), DUNAS).rotation.z = -0.51
	detalle(torso, Vector3(-0.031, 1.132, 0.122), Vector3(0.19, 0.27, 0.095), CUERO)
	detalle(torso, Vector3(-0.031, 1.22, 0.177), Vector3(0.205, 0.10, 0.023), DUNAS)
	detalle(torso, Vector3(0.153, 0.91, 0.032), Vector3(0.12, 0.15, 0.13), CUERO)
	cabeza()
	for lado: float in [-1.0, 1.0]:
		extremidades(lado)

func cabeza() -> void:
	prenda(torso, Vector3(0, 0, -0.017), [
		Vector3(1.378, 0.045, 0.043), Vector3(1.409, 0.068, 0.063), Vector3(1.466, 0.095, 0.082),
		Vector3(1.54, 0.101, 0.086), Vector3(1.61, 0.091, 0.078), Vector3(1.634, 0.058, 0.049),
	], PIEL)
	prenda(torso, Vector3(0, 0, 0.010), [
		Vector3(1.546, 0.102, 0.077), Vector3(1.613, 0.107, 0.088), Vector3(1.664, 0.073, 0.067),
		Vector3(1.70, 0.019, 0.026),
	], PELO)
	var flequillo := articulacion(torso, Vector3(-0.037, 1.593, -0.064))
	flequillo.rotation.z = -0.61
	prenda(flequillo, Vector3.ZERO, [
		Vector3(-0.075, 0.008, 0.007), Vector3(-0.046, 0.025, 0.022),
		Vector3(0.018, 0.041, 0.029), Vector3(0.047, 0.027, 0.021),
	], PELO)
	var mechon := articulacion(torso, Vector3(0.057, 1.603, -0.058))
	mechon.rotation.z = 0.41
	prenda(mechon, Vector3.ZERO, [
		Vector3(-0.061, 0.007, 0.009), Vector3(-0.028, 0.026, 0.025),
		Vector3(0.034, 0.037, 0.027), Vector3(0.052, 0.023, 0.017),
	], PELO)
	for lado: float in [-1.0, 1.0]:
		detalle(torso, Vector3(lado * 0.095, 1.484, -0.014), Vector3(0.023, 0.056, 0.036), PIEL)
		var ojo := detalle(torso, Vector3(lado * 0.037, 1.522, -0.095), Vector3(0.026, 0.015, 0.012), Color("eee1ca"))
		ojo.rotation.y = -lado * 0.22
		detalle(torso, Vector3(lado * 0.033, 1.522, -0.102), Vector3(0.011, 0.014, 0.006), Color("30313a"))
	detalle(torso, Vector3(0, 1.484, -0.108), Vector3(0.027, 0.031, 0.031), PIEL)
	detalle(torso, Vector3(0, 1.453, -0.085), Vector3(0.032, 0.006, 0.011), Color("875b54"))

func extremidades(lado: float) -> void:
	var brazo := articulacion(torso, Vector3(lado * 0.159, 1.246, 0))
	brazos.append(brazo)
	brazo.rotation.z = lado * 0.10
	prenda(brazo, Vector3.ZERO, [
		Vector3(-0.286, 0.051, 0.051), Vector3(-0.243, 0.057, 0.054), Vector3(-0.11, 0.064, 0.060),
		Vector3(-0.028, 0.079, 0.072), Vector3(0.035, 0.065, 0.063),
	], MANGA)
	var codo := articulacion(brazo, Vector3(0, -0.259, 0))
	codos.append(codo)
	prenda(codo, Vector3.ZERO, [
		Vector3(-0.225, 0.038, 0.039), Vector3(-0.16, 0.047, 0.044),
		Vector3(-0.074, 0.053, 0.05), Vector3(0.030, 0.048, 0.048),
	], MANGA)
	prenda(codo, Vector3.ZERO, [
		Vector3(-0.311, 0.018, 0.020), Vector3(-0.280, 0.038, 0.026),
		Vector3(-0.230, 0.034, 0.035), Vector3(-0.206, 0.029, 0.029),
	], PIEL)
	prenda(codo, Vector3.ZERO, [
		Vector3(-0.233, 0.039, 0.041), Vector3(-0.19, 0.043, 0.043),
	], CUERO)
	var pierna := articulacion(self, Vector3(lado * 0.086, CADERA, 0))
	piernas.append(pierna)
	prenda(pierna, Vector3.ZERO, [
		Vector3(-0.425, 0.056, 0.053), Vector3(-0.34, 0.063, 0.064),
		Vector3(-0.17, 0.076, 0.082), Vector3(0.022, 0.079, 0.082),
	], PANTALON)
	var rodilla := articulacion(pierna, Vector3(0, -MUSLO, 0))
	rodillas.append(rodilla)
	prenda(rodilla, Vector3.ZERO, [
		Vector3(-0.310, 0.048, 0.052), Vector3(-0.18, 0.059, 0.063),
		Vector3(-0.09, 0.065, 0.063), Vector3(0.033, 0.056, 0.055),
	], PANTALON)
	var bota := articulacion(rodilla, Vector3(0, -PANTORRILLA, 0))
	botas.append(bota)
	prenda(bota, Vector3.ZERO, [
		Vector3(0.032, 0.062, 0.064), Vector3(0.095, 0.057, 0.058),
		Vector3(0.17, 0.059, 0.061), Vector3(0.232, 0.066, 0.066),
	], CUERO)
	prenda(bota, Vector3(0, 0, -0.060), [
		Vector3(0.0, 0.069, 0.130), Vector3(0.036, 0.073, 0.134),
		Vector3(0.069, 0.070, 0.126), Vector3(0.115, 0.055, 0.088),
	], CUERO)
	prenda(bota, Vector3(0, 0, -0.06), [
		Vector3(0.0, 0.071, 0.133), Vector3(0.023, 0.072, 0.135),
	], Color("302638"))

func articulacion(padre: Node3D, origen: Vector3) -> Node3D:
	var nodo := Node3D.new()
	nodo.position = origen
	padre.add_child(nodo)
	return nodo

func material(color: Color) -> StandardMaterial3D:
	var acabado := StandardMaterial3D.new()
	acabado.albedo_color = color
	acabado.roughness = 0.94
	return acabado

func detalle(padre: Node3D, centro: Vector3, tamano: Vector3, color: Color) -> MeshInstance3D:
	var malla := BoxMesh.new()
	malla.size = tamano
	var nodo := MeshInstance3D.new()
	nodo.mesh = malla
	nodo.material_override = material(color)
	nodo.position = centro
	padre.add_child(nodo)
	return nodo

# Cada sección define altura y radios transversal y longitudinal.
func prenda(padre: Node3D, centro: Vector3, secciones: Array[Vector3], color: Color) -> void:
	var perfil: Array[Vector3] = [Vector3(secciones.front().x, 0, 0)]
	perfil.append_array(secciones)
	perfil.append(Vector3(secciones.back().x, 0, 0))
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tramo in perfil.size() - 1:
		for i in LADOS:
			var j := (i + 1) % LADOS
			var a := punto_seccion(perfil[tramo], i)
			var b := punto_seccion(perfil[tramo], j)
			var c := punto_seccion(perfil[tramo + 1], i)
			var d := punto_seccion(perfil[tramo + 1], j)
			if a != b:
				for v: Vector3 in [a, b, c]:
					superficie.add_vertex(v)
			if c != d:
				for v: Vector3 in [c, b, d]:
					superficie.add_vertex(v)
	superficie.index()
	superficie.generate_normals()
	var nodo := MeshInstance3D.new()
	nodo.mesh = superficie.commit()
	nodo.material_override = material(color)
	nodo.position = centro
	padre.add_child(nodo)

func punto_seccion(seccion: Vector3, lado: int) -> Vector3:
	var rumbo := Vector2.from_angle(TAU * lado / LADOS + PI / LADOS)
	return Vector3(rumbo.x * seccion.y, seccion.x, rumbo.y * seccion.z)

func animar(delta: float, movimiento: Vector3, corre: bool, en_suelo: bool) -> void:
	var rapidez := Vector2(movimiento.x, movimiento.z).length()
	var objetivo := clampf(rapidez / 0.9, 0.0, 1.0) if en_suelo else 0.0
	intensidad = move_toward(intensidad, objetivo, delta * 6.0)
	carrera = move_toward(carrera, float(corre and rapidez > 0.9 and en_suelo), delta * 3.0)
	var longitud := lerpf(1.36, 2.36, carrera)
	var contacto := lerpf(0.62, 0.46, carrera)
	if rapidez > 0.08 and en_suelo:
		fase = fposmod(fase + delta * rapidez / longitud, 1.0)
	var objetivos: Array[Vector2] = []
	var altura_cadera := CADERA - 0.016 * intensidad
	for i in 2:
		var paso := fposmod(fase + float(i) * 0.5, 1.0)
		apoyados[i] = intensidad < 0.025 or paso < contacto
		var pie := trayectoria(paso, contacto, longitud) * intensidad
		objetivos.append(pie)
		var alcance := CADERA - 0.004 * intensidad
		altura_cadera = minf(altura_cadera, pie.y + sqrt(maxf(0.0, alcance * alcance - pie.x * pie.x)))
	torso.position.y = altura_cadera - CADERA
	torso.rotation.x = -0.052 * intensidad - 0.16 * carrera
	var contragiro := sin(fase * TAU) * intensidad
	torso.rotation.y = contragiro * 0.095
	torso.rotation.z = -contragiro * 0.036
	var balanceo := clampf(objetivos[0].x / (longitud * contacto * 0.5), -1.0, 1.0)
	for i in 2:
		articular_pierna(i, objetivos[i], altura_cadera)
		var alterno := balanceo if i == 0 else -balanceo
		brazos[i].rotation.x = alterno * lerpf(0.31, 0.67, carrera)
		codos[i].rotation.x = -0.13 - intensidad * lerpf(0.22, 0.92, carrera)

# En apoyo, el pie retrocede a la velocidad del cuerpo y se queda en el mismo punto del mundo.
func trayectoria(paso: float, contacto: float, longitud: float) -> Vector2:
	var extremo := longitud * contacto * 0.5
	if paso <= contacto:
		return Vector2(-extremo + longitud * paso, 0.0)
	var t := (paso - contacto) / (1.0 - contacto)
	var curva := t * t * (3.0 - 2.0 * t)
	var tangente := longitud * (1.0 - contacto) * t * (1.0 - t) * (1.0 - 2.0 * t)
	var elevacion := pow(sin(t * PI), 2.0) * lerpf(0.12, 0.27, carrera)
	return Vector2(lerpf(extremo, -extremo, curva) + tangente, elevacion)

func articular_pierna(i: int, pie: Vector2, altura_cadera: float) -> void:
	var vertical := altura_cadera - pie.y
	var d := clampf(Vector2(pie.x, vertical).length(), 0.1, CADERA)
	var muslo := acos(clampf((MUSLO * MUSLO + d * d - PANTORRILLA * PANTORRILLA) / (2.0 * MUSLO * d), -1.0, 1.0))
	var rodilla := acos(clampf((d * d - MUSLO * MUSLO - PANTORRILLA * PANTORRILLA) / (2.0 * MUSLO * PANTORRILLA), -1.0, 1.0))
	piernas[i].position.y = altura_cadera
	piernas[i].rotation.x = atan2(-pie.x, vertical) + muslo
	rodillas[i].rotation.x = -rodilla
	botas[i].rotation.x = rodilla - piernas[i].rotation.x
