extends CharacterBody3D

const Geo = preload("res://mundo/geografia.gd")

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
	capsula.height = 1.8
	cuerpo.shape = capsula
	add_child(cuerpo)
	camara.position.y = 0.62
	camara.rotation.x = -0.12
	add_child(camara)
	floor_snap_length = 0.35

func mirar(delta: Vector2) -> void:
	rotate_y(-delta.x * sensibilidad)
	camara.rotation.x = clampf(camara.rotation.x - delta.y * sensibilidad, -1.53, 1.53)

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
	position.y = clampf(position.y, Geo.ROCA_MADRE + 0.91, Geo.TECHO - 0.91)
	if not creativo and is_on_floor() and caida < -14:
		salud = maxi(0, salud - ceili((-caida - 14) * 4))
