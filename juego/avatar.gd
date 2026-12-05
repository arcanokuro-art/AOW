extends Node3D

const Modelo = preload("res://arte/explorador.glb")
const Cel = preload("res://juego/explorador_cel.gdshader")
const Tinta = preload("res://juego/explorador_tinta.gdshader")
const MUSLO := 0.398
const PANTORRILLA := 0.46
const CADERA := MUSLO + PANTORRILLA
const TALON := 0.07
const PUNTERA := -0.16

var torso: Node3D
var brazos: Array[Node3D] = []
var piernas: Array[Node3D] = []
var rodillas: Array[Node3D] = []
var codos: Array[Node3D] = []
var manos: Array[Node3D] = []
var botas: Array[Node3D] = []
var fase := 0.0
var intensidad := 0.0
var carrera := 0.0
var apoyados: Array[bool] = [true, true]

var esqueleto: Skeleton3D
var directores: Array[Node3D] = []
var indices_huesos := PackedInt32Array()
var inversas: Array[Transform3D] = []
var poses_reposo: Array[Transform3D] = []

func _ready() -> void:
	var modelo := Modelo.instantiate()
	add_child(modelo)
	torso = modelo.find_child("Torso", true, false) as Node3D
	for inicial: String in ["I", "D"]:
		var brazo := torso.get_node("Brazo_" + inicial) as Node3D
		var codo := brazo.get_node("Codo_" + inicial) as Node3D
		var pierna := modelo.find_child("Pierna_" + inicial, true, false) as Node3D
		var rodilla := pierna.get_node("Rodilla_" + inicial) as Node3D
		var bota := rodilla.get_node("Bota_" + inicial) as Node3D
		brazos.append(brazo)
		codos.append(codo)
		manos.append(codo.get_node_or_null("Mano_" + inicial) as Node3D)
		piernas.append(pierna)
		rodillas.append(rodilla)
		botas.append(bota)
	for nodo: Node in modelo.find_children("*", "Skeleton3D", true, false):
		esqueleto = nodo as Skeleton3D
		break
	if esqueleto == null:
		push_error("El explorador no contiene un esqueleto.")
		return
	# Los pivotes controlan los huesos: también admite el modelo anterior, sin muñecas.
	directores.assign([torso, brazos[0], codos[0], brazos[1], codos[1],
		piernas[0], rodillas[0], botas[0], piernas[1], rodillas[1], botas[1]])
	for mano: Node3D in manos:
		if mano != null:
			directores.append(mano)
	var relativo := esqueleto.global_transform.affine_inverse()
	for director: Node3D in directores:
		var i := esqueleto.find_bone("Rig_" + str(director.name))
		if i == -1:
			push_error("Explorador: falta el hueso " + str(director.name))
		indices_huesos.append(i)
		inversas.append((relativo * director.global_transform).affine_inverse())
		poses_reposo.append(esqueleto.get_bone_global_rest(i) if i >= 0 else Transform3D.IDENTITY)
	for nodo: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		var instancia := nodo as MeshInstance3D
		for superficie: int in instancia.mesh.get_surface_count():
			var base := instancia.mesh.surface_get_material(superficie) as StandardMaterial3D
			if base == null or base.albedo_texture == null:
				continue
			var tinta := ShaderMaterial.new()
			tinta.shader = Cel
			tinta.set_shader_parameter("ilustracion", base.albedo_texture)
			var zona := 0
			var nombre := base.resource_name.to_lower()
			if "piel" in nombre:
				zona = 1
			elif "cabello" in nombre:
				zona = 2
			tinta.set_shader_parameter("zona", zona)
			if zona == 2:
				var contorno := ShaderMaterial.new()
				contorno.shader = Tinta
				contorno.set_shader_parameter("grosor", 0.00125)
				tinta.next_pass = contorno
			instancia.set_surface_override_material(superficie, tinta)

func actualizar_esqueleto() -> void:
	if not is_instance_valid(esqueleto):
		return
	var relativo := esqueleto.global_transform.affine_inverse()
	for n: int in directores.size():
		var i := indices_huesos[n]
		if i >= 0:
			var movimiento := relativo * directores[n].global_transform * inversas[n]
			esqueleto.set_bone_global_pose(i, movimiento * poses_reposo[n])

func animar(delta: float, movimiento: Vector3, corre: bool, en_suelo: bool) -> void:
	var rapidez := Vector2(movimiento.x, movimiento.z).length()
	var objetivo := clampf(rapidez / 0.72, 0.0, 1.0) if en_suelo else 0.0
	intensidad = move_toward(intensidad, objetivo, delta * 8.0)
	var impulso := smoothstep(2.35, 4.4, rapidez)
	carrera = move_toward(carrera, impulso if corre and en_suelo else 0.0, delta * 3.0)
	var longitud := lerpf(1.71, 2.72, carrera)
	var contacto := lerpf(0.59, 0.36, carrera)
	if rapidez > 0.025 and en_suelo:
		fase = fposmod(fase + delta * rapidez / longitud, 1.0)
	var onda := fase * TAU
	# Una bajada al recibir el peso y una elevación durante el paso / vuelo.
	var rebote := 0.5 - 0.5 * cos(2.0 * TAU * (fase - 0.07))
	var objetivos: Array[Vector2] = []
	var angulos: Array[float] = []
	var altura_cadera := CADERA - intensidad * lerpf(0.035 - 0.019 * rebote, 0.075 - 0.112 * rebote, carrera)
	for i in 2:
		var paso := fposmod(fase + float(i) * 0.5, 1.0)
		apoyados[i] = en_suelo and (intensidad < 0.025 or paso < contacto)
		var pie := trayectoria(paso, contacto, longitud) * intensidad
		var angulo := giro_bota(paso, contacto) * intensidad
		# Si gira, el talón o la punta es el punto que sigue el suelo.
		var pivote := TALON if angulo >= 0.0 else PUNTERA
		pie += Vector2(pivote * (1.0 - cos(angulo)), pivote * sin(angulo))
		objetivos.append(pie)
		angulos.append(angulo)
		var alcance := CADERA - 0.004 * intensidad
		altura_cadera = minf(altura_cadera, pie.y + sqrt(maxf(0.0, alcance * alcance - pie.x * pie.x)))

	torso.position.y = altura_cadera - CADERA
	torso.rotation.x = intensidad * lerpf(-0.051, -0.185, carrera) + intensidad * rebote * 0.016
	var contragiro := cos(onda - 0.10) * intensidad
	torso.rotation.y = contragiro * lerpf(0.083, 0.132, carrera)
	torso.rotation.z = sin(onda - 0.26) * intensidad * lerpf(0.034, 0.020, carrera)
	for i in 2:
		articular_pierna(i, objetivos[i], altura_cadera, angulos[i])
		var lado := -1.0 if i == 0 else 1.0
		var balanceo := contragiro * lado
		var hacia_delante := balanceo * 0.5 + 0.5
		# El codo se pliega por delante al correr; al andar casi cuelga.
		brazos[i].rotation.x = balanceo * lerpf(0.26, 0.62, carrera) - intensidad * lerpf(0.035, 0.235, carrera)
		brazos[i].rotation.z = lado * intensidad * lerpf(0.080, 0.17, carrera)
		codos[i].rotation.x = 0.09 + intensidad * lerpf(0.06 + 0.15 * hacia_delante, 0.96 + 0.27 * hacia_delante, carrera)
		codos[i].rotation.y = lado * intensidad * lerpf(0.055, 0.24, carrera)
		var mano := manos[i]
		if mano != null:
			mano.rotation.x = intensidad * lerpf(-0.045 - 0.10 * balanceo, 0.035 - 0.062 * balanceo, carrera)
			mano.rotation.z = lado * intensidad * lerpf(0.028, 0.075, carrera)
	actualizar_esqueleto()

# En apoyo, el contacto retrocede a la velocidad del cuerpo.
func trayectoria(paso: float, contacto: float, longitud: float) -> Vector2:
	var extremo := longitud * contacto * 0.5
	if paso <= contacto:
		return Vector2(-extremo + longitud * paso, 0.0)
	var t := (paso - contacto) / (1.0 - contacto)
	var curva := smoothstep(0.0, 1.0, t)
	var tangente := longitud * (1.0 - contacto) * t * (1.0 - t) * (1.0 - 2.0 * t)
	# El pie se despega antes de cruzar el cuerpo y extiende la pierna al final.
	var pico := lerpf(0.42, 0.32, carrera)
	var arco := smoothstep(0.0, pico, t) * (1.0 - smoothstep(pico, 1.0, t))
	var elevacion := arco * lerpf(0.125, 0.40, carrera)
	return Vector2(lerpf(extremo, -extremo, curva) + tangente, elevacion)

func giro_bota(paso: float, contacto: float) -> float:
	var talon := lerpf(0.25, 0.34, carrera)
	var despegar := lerpf(-0.38, -0.67, carrera)
	if paso < contacto:
		var t := paso / contacto
		return lerpf(talon, 0.0, smoothstep(0.0, 0.26, t)) + despegar * smoothstep(0.62, 1.0, t)
	var t := (paso - contacto) / (1.0 - contacto)
	return lerpf(despegar, talon, smoothstep(0.08, 0.91, t))

func articular_pierna(i: int, pie: Vector2, altura_cadera: float, giro: float) -> void:
	var vertical := altura_cadera - pie.y
	var d := clampf(Vector2(pie.x, vertical).length(), 0.1, CADERA)
	var muslo := acos(clampf((MUSLO * MUSLO + d * d - PANTORRILLA * PANTORRILLA) / (2.0 * MUSLO * d), -1.0, 1.0))
	var rodilla := acos(clampf((d * d - MUSLO * MUSLO - PANTORRILLA * PANTORRILLA) / (2.0 * MUSLO * PANTORRILLA), -1.0, 1.0))
	piernas[i].position.y = altura_cadera
	piernas[i].rotation.x = atan2(-pie.x, vertical) + muslo
	rodillas[i].rotation.x = -rodilla
	botas[i].rotation.x = giro + rodilla - piernas[i].rotation.x
