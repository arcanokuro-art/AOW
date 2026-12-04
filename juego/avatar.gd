extends Node3D

const Modelo = preload("res://arte/aventurero.glb")
const Tinta = preload("res://juego/avatar_tinta.gdshader")
const MUSLO := 0.398
const PANTORRILLA := 0.46
const CADERA := MUSLO + PANTORRILLA

var torso: Node3D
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
	var modelo := Modelo.instantiate()
	add_child(modelo)
	aplicar_tinta(modelo, {})
	torso = modelo.get_node("Torso")
	for inicial: String in ["I", "D"]:
		var brazo := torso.get_node("Brazo_" + inicial) as Node3D
		var codo := brazo.get_node("Codo_" + inicial) as Node3D
		var pierna := modelo.get_node("Pierna_" + inicial) as Node3D
		var rodilla := pierna.get_node("Rodilla_" + inicial) as Node3D
		var bota := rodilla.get_node("Bota_" + inicial) as Node3D
		brazos.append(brazo)
		codos.append(codo)
		piernas.append(pierna)
		rodillas.append(rodilla)
		botas.append(bota)

# Solo cambia el material del avatar. No altera mallas, articulaciones ni el mundo.
func aplicar_tinta(nodo: Node, cache: Dictionary[Material, ShaderMaterial]) -> void:
	if nodo is MeshInstance3D and nodo.mesh != null:
		for superficie in nodo.mesh.get_surface_count():
			var base := nodo.mesh.surface_get_material(superficie) as StandardMaterial3D
			if base == null or base.albedo_texture != null:
				continue
			if not cache.has(base):
				var tinta := ShaderMaterial.new()
				tinta.shader = Tinta
				tinta.set_shader_parameter("color_base", base.albedo_color)
				var nombre := base.resource_name.to_lower()
				tinta.set_shader_parameter("piel", "piel" in nombre or "rubor" in nombre)
				tinta.set_shader_parameter("detalle_rostro",
					"iris" in nombre or "ojo" in nombre or "reflejo" in nombre)
				cache[base] = tinta
			nodo.set_surface_override_material(superficie, cache[base])
	for hijo in nodo.get_children():
		aplicar_tinta(hijo, cache)

func animar(delta: float, movimiento: Vector3, corre: bool, en_suelo: bool) -> void:
	var rapidez := Vector2(movimiento.x, movimiento.z).length()
	var objetivo := clampf(rapidez / 0.9, 0.0, 1.0) if en_suelo else 0.0
	intensidad = move_toward(intensidad, objetivo, delta * 6.0)
	carrera = move_toward(carrera, float(corre and rapidez > 0.9 and en_suelo), delta * 3.0)
	var longitud := lerpf(1.56, 2.55, carrera)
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
