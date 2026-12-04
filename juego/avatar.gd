extends Node3D

var torso := Node3D.new()
var brazos: Array[Node3D] = []
var piernas: Array[Node3D] = []
var rodillas: Array[Node3D] = []
var codos: Array[Node3D] = []

var fase := 0.0
var intensidad := 0.0
var carrera := 0.0

func _ready() -> void:
	var piel := material(Color("c38e6f"))
	var pelo := material(Color("292434"))
	var chaqueta := material(Color("31726e"))
	var borde := material(Color("254e57"))
	var correa := material(Color("ae7648"))
	var pantalon := material(Color("353b56"))
	var bota := material(Color("49343a"))
	add_child(torso)
	pieza(torso, Vector3(0, 1.10, 0), Vector3(0.39, 0.46, 0.26), chaqueta)
	pieza(torso, Vector3(0, 0.91, 0), Vector3(0.33, 0.19, 0.25), borde)
	pieza(torso, Vector3(0, 1.36, 0), Vector3(0.15, 0.16, 0.15), piel)
	pieza(torso, Vector3(0, 1.52, -0.01), Vector3(0.25, 0.30, 0.24), piel)
	pieza(torso, Vector3(0, 1.575, 0.027), Vector3(0.266, 0.25, 0.275), pelo)
	pieza(torso, Vector3(0, 1.14, 0.16), Vector3(0.30, 0.34, 0.19), correa)
	pieza(torso, Vector3(0, 1.26, 0.222), Vector3(0.29, 0.12, 0.12), bota)
	for lado: float in [-1.0, 1.0]:
		pieza(torso, Vector3(lado * 0.056, 1.535, -0.116), Vector3(0.033, 0.022, 0.02), pelo)
		pieza(torso, Vector3(lado * 0.12, 1.51, -0.003), Vector3(0.052, 0.08, 0.063), piel)
		var brazo := articulacion(torso, Vector3(lado * 0.20, 1.26, 0))
		brazos.append(brazo)
		brazo.rotation.z = lado * 0.12
		pieza(brazo, Vector3(0, -0.13, 0), Vector3(0.145, 0.31, 0.15), chaqueta)
		var codo := articulacion(brazo, Vector3(0, -0.255, 0))
		codos.append(codo)
		pieza(codo, Vector3(0, -0.095, 0), Vector3(0.112, 0.23, 0.125), borde)
		pieza(codo, Vector3(0, -0.225, 0), Vector3(0.10, 0.13, 0.10), piel)
		var pierna := articulacion(self, Vector3(lado * 0.095, 0.87, 0))
		piernas.append(pierna)
		pieza(pierna, Vector3(0, -0.19, 0), Vector3(0.17, 0.43, 0.19), pantalon)
		var rodilla := articulacion(pierna, Vector3(0, -0.408, 0))
		rodillas.append(rodilla)
		pieza(rodilla, Vector3(0, -0.15, 0), Vector3(0.14, 0.36, 0.15), pantalon)
		pieza(rodilla, Vector3(0, -0.333, 0), Vector3(0.145, 0.22, 0.16), bota)
		pieza(rodilla, Vector3(0, -0.40, -0.063), Vector3(0.158, 0.124, 0.27), bota)

func material(color: Color) -> StandardMaterial3D:
	var acabado := StandardMaterial3D.new()
	acabado.albedo_color = color
	acabado.roughness = 0.9
	return acabado

func articulacion(padre: Node3D, origen: Vector3) -> Node3D:
	var articulada := Node3D.new()
	articulada.position = origen
	padre.add_child(articulada)
	return articulada

func pieza(padre: Node3D, centro: Vector3, tamano: Vector3, acabado: Material) -> void:
	var nodo := MeshInstance3D.new()
	var malla := SphereMesh.new()
	malla.radial_segments = 10
	malla.rings = 6
	malla.material = acabado
	nodo.mesh = malla
	nodo.position = centro
	nodo.scale = tamano
	padre.add_child(nodo)

func animar(delta: float, movimiento: Vector3, corre: bool, en_suelo: bool) -> void:
	var rapidez := Vector2(movimiento.x, movimiento.z).length()
	var objetivo := clampf(rapidez / 1.5, 0.0, 1.0) if en_suelo else 0.0
	intensidad = move_toward(intensidad, objetivo, delta * 8.0)
	carrera = move_toward(carrera, float(corre and rapidez > 1.5 and en_suelo), delta * 6.0)
	if rapidez > 0.1 and en_suelo:
		fase = fposmod(fase + delta * lerpf(11.0, 16.0, carrera), TAU)
	var paso := sin(fase) * intensidad
	torso.position.y = -absf(cos(fase)) * intensidad * lerpf(0.03, 0.075, carrera)
	torso.rotation.x = -0.18 * carrera
	torso.rotation.y = paso * 0.085
	for i in 2:
		var alterno := paso if i == 0 else -paso
		piernas[i].rotation.x = alterno * lerpf(0.58, 0.94, carrera)
		rodillas[i].rotation.x = -maxf(0.0, -alterno) * lerpf(0.55, 1.1, carrera)
		brazos[i].rotation.x = -alterno * lerpf(0.52, 0.9, carrera)
		codos[i].rotation.x = -0.10 - intensidad * lerpf(0.25, 0.95, carrera)
