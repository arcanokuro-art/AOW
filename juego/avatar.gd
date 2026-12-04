extends Node3D

const LADOS := 10
const DUNAS := Color("bb8b55")
const MAR := Color("324955")
const MANGA := Color("425b66")
const CUERO := Color("4d3532")
const PANTALON := Color("2d3748")
const PIEL := Color("ca9575")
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

func _ready() -> void:
	add_child(torso)
	# Las secciones se solapan en codos y rodillas para que la ropa conserve su silueta al moverse.
	prenda(torso, Vector3.ZERO, [
		Vector3(0.80, 0.144, 0.090), Vector3(0.85, 0.179, 0.108), Vector3(1.015, 0.151, 0.091),
		Vector3(1.17, 0.191, 0.108), Vector3(1.275, 0.198, 0.096), Vector3(1.33, 0.079, 0.065),
	], MAR)
	prenda(torso, Vector3.ZERO, [
		Vector3(0.963, 0.160, 0.101), Vector3(1.001, 0.160, 0.102), Vector3(1.015, 0.152, 0.095),
	], CUERO)
	prenda(torso, Vector3(0, 0, -0.012), [
		Vector3(1.285, 0.067, 0.061), Vector3(1.36, 0.069, 0.060),
		Vector3(1.404, 0.051, 0.052),
	], DUNAS)
	detalle(torso, Vector3(0.020, 1.00, -0.107), Vector3(0.067, 0.047, 0.020), DUNAS)
	detalle(torso, Vector3(0.012, 1.15, -0.113), Vector3(0.022, 0.28, 0.016), DUNAS).rotation.z = -0.51
	detalle(torso, Vector3(-0.031, 1.135, 0.115), Vector3(0.20, 0.31, 0.112), CUERO)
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
	detalle(torso, Vector3(-0.045, 1.594, -0.084), Vector3(0.096, 0.083, 0.038), PELO).rotation.z = -0.52
	detalle(torso, Vector3(0.061, 1.613, -0.079), Vector3(0.072, 0.063, 0.045), PELO).rotation.z = 0.62
	for lado: float in [-1.0, 1.0]:
		detalle(torso, Vector3(lado * 0.095, 1.484, -0.014), Vector3(0.023, 0.056, 0.036), PIEL)
		var ojo := detalle(torso, Vector3(lado * 0.037, 1.522, -0.095), Vector3(0.026, 0.015, 0.012), Color("eee1ca"))
		ojo.rotation.y = -lado * 0.22
		detalle(torso, Vector3(lado * 0.033, 1.522, -0.102), Vector3(0.011, 0.014, 0.006), Color("30313a"))
	detalle(torso, Vector3(0, 1.484, -0.108), Vector3(0.027, 0.031, 0.031), PIEL)
	detalle(torso, Vector3(0, 1.453, -0.085), Vector3(0.032, 0.006, 0.011), Color("875b54"))

func extremidades(lado: float) -> void:
	var brazo := articulacion(torso, Vector3(lado * 0.183, 1.268, 0))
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
	var pierna := articulacion(self, Vector3(lado * 0.086, 0.858, 0))
	piernas.append(pierna)
	prenda(pierna, Vector3.ZERO, [
		Vector3(-0.425, 0.056, 0.053), Vector3(-0.34, 0.063, 0.064),
		Vector3(-0.17, 0.076, 0.082), Vector3(0.022, 0.079, 0.082),
	], PANTALON)
	var rodilla := articulacion(pierna, Vector3(0, -0.398, 0))
	rodillas.append(rodilla)
	prenda(rodilla, Vector3.ZERO, [
		Vector3(-0.310, 0.048, 0.052), Vector3(-0.18, 0.059, 0.063),
		Vector3(-0.09, 0.065, 0.063), Vector3(0.033, 0.056, 0.055),
	], PANTALON)
	var bota := articulacion(rodilla, Vector3(0, -0.46, 0))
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
	var objetivo := clampf(rapidez / 1.5, 0.0, 1.0) if en_suelo else 0.0
	intensidad = move_toward(intensidad, objetivo, delta * 8.0)
	carrera = move_toward(carrera, float(corre and rapidez > 1.5 and en_suelo), delta * 6.0)
	if rapidez > 0.1 and en_suelo:
		fase = fposmod(fase + delta * lerpf(11.0, 16.0, carrera), TAU)
	var paso := sin(fase) * intensidad
	torso.position.y = -absf(cos(fase)) * intensidad * lerpf(0.023, 0.036, carrera)
	torso.rotation.x = -0.18 * carrera
	torso.rotation.y = paso * 0.085
	for i in 2:
		var alterno := paso if i == 0 else -paso
		piernas[i].rotation.x = alterno * lerpf(0.55, 0.82, carrera)
		rodillas[i].rotation.x = -maxf(0.0, -alterno) * lerpf(0.57, 1.08, carrera)
		botas[i].rotation.x = -(piernas[i].rotation.x + rodillas[i].rotation.x) * 0.87
		brazos[i].rotation.x = -alterno * lerpf(0.52, 0.9, carrera)
		codos[i].rotation.x = -0.10 - intensidad * lerpf(0.25, 0.95, carrera)
