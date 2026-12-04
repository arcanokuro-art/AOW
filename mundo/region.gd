extends Node3D

const MaterialTerreno = preload("res://mundo/terreno.gdshader")
const Geo = preload("res://mundo/geografia.gd")

func construir(geo: Geo, clave: Vector2i, cambios: Dictionary, calidad: int) -> void:
	var centro := Vector2(clave * Geo.LADO)
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	var agua := SurfaceTool.new()
	agua.begin(Mesh.PRIMITIVE_TRIANGLES)
	var puntos: Array[Vector3] = []
	var ancho := Geo.LADO / Geo.PASO + 1
	for z in ancho:
		for x in ancho:
			var p := Vector2(x, z) * Geo.PASO
			var absoluto := Vector2i(centro + p)
			var h := float(cambios.get(absoluto, geo.altura(Vector2(absoluto))))
			puntos.append(Vector3(p.x, h, p.y))
	var tiene_agua := false
	for z in ancho - 1:
		for x in ancho - 1:
			var i := z * ancho + x
			var a := puntos[i]
			var b := puntos[i + 1]
			var c := puntos[i + ancho]
			var d := puntos[i + ancho + 1]
			triangulo(superficie, geo, centro, a, b, c)
			triangulo(superficie, geo, centro, b, d, c)
			if minf(minf(a.y, b.y), minf(c.y, d.y)) < 0.0:
				tiene_agua = true
				for v: Vector3 in [a, b, c, b, d, c]:
					agua.set_normal(Vector3.UP)
					agua.add_vertex(Vector3(v.x, 0, v.z))
	superficie.index()
	var material := ShaderMaterial.new()
	material.shader = MaterialTerreno
	material.set_shader_parameter("origen_region", centro)
	var terreno := MeshInstance3D.new()
	terreno.mesh = superficie.commit()
	terreno.material_override = material
	add_child(terreno)
	terreno.create_trimesh_collision()
	if tiene_agua:
		var capa := MeshInstance3D.new()
		capa.mesh = agua.commit()
		var azul := StandardMaterial3D.new()
		azul.albedo_color = Color(0.13, 0.48, 0.61, 0.78 if calidad > 0 else 1.0)
		if calidad > 0:
			azul.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		azul.roughness = 0.32
		capa.material_override = azul
		add_child(capa)
	vegetacion(geo, centro, cambios, calidad)

func triangulo(malla: SurfaceTool, geo: Geo, centro: Vector2, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	var p := centro + Vector2(a.x, a.z)
	var color := geo.color(p, a.y, normal)
	for v in [a, b, c]:
		malla.set_color(color)
		malla.set_normal(normal)
		malla.add_vertex(v)

func vegetacion(geo: Geo, centro: Vector2, cambios: Dictionary, calidad: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(centro) ^ geo.relieve.seed
	var escalas: Array[Vector3] = []
	var ubicaciones: Array[Vector3] = []
	for i in 12 + 10 * calidad:
		var local := Vector2(rng.randf_range(2, 46), rng.randf_range(2, 46))
		var p := centro + local
		var h := geo.altura(p)
		var muestra := Vector2i((p / Geo.PASO).round()) * Geo.PASO
		if h < 2.5 or h > 70 or cambios.has(muestra):
			continue
		var humedad := geo.bosque.get_noise_2d(p.x, p.y)
		var escala := Vector3(0.4, 0.28, 0.4)
		if humedad > 0.08:
			var alto := rng.randf_range(2.8, 6.8)
			escala = Vector3(alto * 0.42, alto, alto * 0.42)
		elif humedad > -0.04:
			escala = Vector3(0.85, 0.75, 0.85)
		ubicaciones.append(Vector3(local.x, h - 0.15, local.y))
		escalas.append(escala)
	instancias(ubicaciones, escalas, false)
	instancias(ubicaciones, escalas, true)

func instancias(ubicaciones: Array[Vector3], escalas: Array[Vector3], troncos: bool) -> void:
	var forma := CylinderMesh.new()
	forma.top_radius = 0.05 if troncos else 0.12
	forma.bottom_radius = 0.12 if troncos else 0.72
	forma.height = 1.0
	forma.radial_segments = 6
	forma.rings = 1
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("634632") if troncos else Color("3c6942")
	forma.material = material
	var lote := MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_3D
	lote.mesh = forma
	lote.instance_count = ubicaciones.size()
	for i in ubicaciones.size():
		var escala := escalas[i]
		var pos := ubicaciones[i] + Vector3.UP * escala.y * (0.18 if troncos else 0.68)
		var dimensiones := escala * Vector3(0.7, 0.38, 0.7) if troncos else escala * Vector3(1, 0.83, 1)
		lote.set_instance_transform(i, Transform3D(Basis.from_scale(dimensiones), pos))
	var grupo := MultiMeshInstance3D.new()
	grupo.multimesh = lote
	grupo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grupo)
