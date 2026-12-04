extends CharacterBody3D

signal carrera_cambiada(activa: bool)

const Avatar = preload("res://juego/avatar.gd")
const Geo = preload("res://mundo/geografia.gd")

const ALTURA := 1.70
const ALTURA_OJOS := 1.52
const DISTANCIA_CAMARA := 2.98

var vista := Node3D.new()
var brazo := SpringArm3D.new()
var avatar := Avatar.new()
var tercera_persona := false
var camara := Camera3D.new()
var creativo := false
var volando := false
var salud := 100
var sensibilidad := 0.0024
var tocar_movimiento := Vector2.ZERO
var tocar_salto := false
var carrera_activada := false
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
	avatar.position.y = -ALTURA / 2.0
	add_child(avatar)
	avatar.hide()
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

func alternar_carrera() -> void:
	carrera_activada = not carrera_activada
	carrera_cambiada.emit(carrera_activada)

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("alternar_carrera"):
		alternar_carrera()
	var ejes := tocar_movimiento + Input.get_vector("mover_izquierda", "mover_derecha", "mover_adelante", "mover_atras")
	var direccion := basis * Vector3(ejes.x, 0, ejes.y).limit_length()
	var corre := carrera_activada or Input.is_physical_key_pressed(KEY_SHIFT)
	var salta := tocar_salto or Input.is_physical_key_pressed(KEY_SPACE)
	var baja := tocar_bajar or Input.is_physical_key_pressed(KEY_CTRL)
	if creativo and salta and not baja:
		volando = true
	var rapidez := (34.0 if corre else 14.0) if volando else (5.4 if corre else 2.4)
	var marcha := Vector2(velocity.x, velocity.z)
	var objetivo := Vector2(direccion.x, direccion.z) * rapidez
	var aceleracion := 28.0 if objetivo.is_zero_approx() else 22.0
	marcha = objetivo if volando else marcha.move_toward(objetivo, aceleracion * delta)
	velocity.x = marcha.x
	velocity.z = marcha.y
	if volando:
		velocity.y = (float(salta) - float(baja)) * rapidez
	elif is_on_floor():
		velocity.y = 6.6 if salta else -0.1
	else:
		velocity.y -= 19.6 * delta
	var caida := velocity.y
	move_and_slide()
	if is_on_floor() and baja:
		volando = false
	if tercera_persona:
		var avance := get_real_velocity()
		if Vector2(avance.x, avance.z).length_squared() > 0.15:
			var rumbo := basis.inverse() * avance
			avatar.rotation.y = lerp_angle(avatar.rotation.y, atan2(-rumbo.x, -rumbo.z), minf(delta * 12.0, 1.0))
		avatar.animar(delta, avance, corre, is_on_floor() and not volando)
		apoyar_avatar()
	position.y = clampf(position.y, Geo.ROCA_MADRE + ALTURA / 2.0 + 0.01, Geo.TECHO - ALTURA / 2.0 - 0.01)
	if not creativo and is_on_floor() and caida < -14:
		salud = maxi(0, salud - ceili((-caida - 14) * 4))

func apoyar_avatar() -> void:
	avatar.position.y = -ALTURA / 2.0
	if not is_on_floor() or volando:
		return
	var ajuste := -INF
	for i in avatar.botas.size():
		if not avatar.apoyados[i]:
			continue
		var bota := avatar.botas[i]
		# Se corrige el punto de la suela que más penetraría la superficie.
		for profundidad: float in [-0.16, 0.07]:
			var suela := bota.to_global(Vector3(0, 0, profundidad))
			var muestra := PhysicsRayQueryParameters3D.create(suela + Vector3.UP * 0.47, suela - Vector3.UP * 0.4)
			muestra.exclude = [get_rid()]
			var superficie := get_world_3d().direct_space_state.intersect_ray(muestra)
			if not superficie.is_empty():
				ajuste = maxf(ajuste, superficie.position.y - suela.y)
	if is_finite(ajuste):
		avatar.position.y += clampf(ajuste, -0.24, 0.24)
