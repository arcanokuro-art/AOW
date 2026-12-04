extends CharacterBody3D

const Geo = preload("res://mundo/geografia.gd")

const ALTURA := 1.70
const ALTURA_OJOS := 1.52
const DISTANCIA_CAMARA := 3.25

var vista := Node3D.new()
var brazo := SpringArm3D.new()
var avatar := Node3D.new()
var tercera_persona := false
var camara := Camera3D.new()
var creativo := false
var salud := 100
var sensibilidad := 0.0024
var tocar_movimiento := Vector2.ZERO
var tocar_salto := false
var tocar_correr := false
var tocar_bajar := false

func _ready() -> void:
	var cuerpo := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.36
	capsula.height = ALTURA
	cuerpo.shape = capsula
	add_child(cuerpo)
	vista.position.y = ALTURA_OJOS - ALTURA / 2.0
	vista.rotation.x = -0.12
	add_child(vista)
	var esfera := SphereShape3D.new()
	esfera.radius = 0.16
	brazo.shape = esfera
	brazo.add_excluded_object(get_rid())
	brazo.spring_length = 0.0
	vista.add_child(brazo)
	vista.add_child(camara)
	add_child(avatar)
	avatar.hide()
	crear_avatar()
	floor_snap_length = 0.35

func mirar(delta: Vector2) -> void:
	rotate_y(-delta.x * sensibilidad)
	vista.rotation.x = clampf(vista.rotation.x - delta.y * sensibilidad, -1.53, 1.53)

func nombre_vista() -> String:
	return "Tercera persona" if tercera_persona else "Primera persona"

func cambiar_vista() -> void:
	tercera_persona = not tercera_persona
	camara.reparent(brazo if tercera_persona else vista, false)
	camara.position = Vector3.ZERO
	brazo.spring_length = DISTANCIA_CAMARA if tercera_persona else 0.0
	avatar.visible = tercera_persona

func crear_avatar() -> void:
	pieza(Vector3(0.27, 0.28, 0.25), Vector3(0, 1.56, 0), Color("b58260"))
	pieza(Vector3(0.40, 0.55, 0.23), Vector3(0, 1.13, 0), Color("526947"))
	for lado in [-1.0, 1.0]:
		pieza(Vector3(0.12, 0.52, 0.15), Vector3(lado * 0.27, 1.13, 0), Color("677e52"))
		pieza(Vector3(0.16, 0.73, 0.17), Vector3(lado * 0.105, 0.485, 0), Color("393948"))
		pieza(Vector3(0.17, 0.12, 0.25), Vector3(lado * 0.105, 0.06, -0.04), Color("463931"))

func pieza(tamano: Vector3, centro: Vector3, color: Color) -> void:
	var nodo := MeshInstance3D.new()
	var malla := BoxMesh.new()
	malla.size = tamano
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	malla.material = material
	nodo.mesh = malla
	nodo.position = centro - Vector3.UP * ALTURA / 2.0
	avatar.add_child(nodo)

func _physics_process(delta: float) -> void:
	var ejes := tocar_movimiento
	if not OS.has_feature("android"):
		ejes += Vector2(
			float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
			float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	var direccion := basis * Vector3(ejes.x, 0, ejes.y).limit_length()
	var corre := tocar_correr or Input.is_physical_key_pressed(KEY_SHIFT)
	var salta := tocar_salto or Input.is_physical_key_pressed(KEY_SPACE)
	var baja := tocar_bajar or Input.is_physical_key_pressed(KEY_CTRL)
	var rapidez := (34.0 if corre else 14.0) if creativo else (9.0 if corre else 5.2)
	velocity.x = direccion.x * rapidez
	velocity.z = direccion.z * rapidez
	if creativo:
		velocity.y = (float(salta) - float(baja)) * rapidez
	elif is_on_floor():
		velocity.y = 6.6 if salta else -0.1
	else:
		velocity.y -= 19.6 * delta
	var caida := velocity.y
	move_and_slide()
	position.y = clampf(position.y, Geo.ROCA_MADRE + ALTURA / 2.0 + 0.01, Geo.TECHO - ALTURA / 2.0 - 0.01)
	if not creativo and is_on_floor() and caida < -14:
		salud = maxi(0, salud - ceili((-caida - 14) * 4))
