extends Node3D

const MaterialTerreno = preload("res://mundo/terreno.gdshader")
const Arbol = preload("res://mundo/arbol.gd")
const Ciudad = preload("res://mundo/ciudad.gd")
const Trazado = preload("res://mundo/trazado.gd")
const Pino = preload("res://mundo/pino.gd")
const Geo = preload("res://mundo/geografia.gd")

func construir(geo: Geo, clave: Vector2i, cambios: Dictionary, calidad: int) -> void:
	var centro := Vector2(clave * Geo.LADO)
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	var agua := SurfaceTool.new()
	agua.begin(Mesh.PRIMITIVE_TRIANGLES)
	var puntos: Array[Vector3] = []
	var normales: Array[Vector3] = []
	var colores: Array[Color] = []
	var ancho := Geo.LADO / Geo.PASO + 1
	var dimension_muestras := ancho + 2
	var alturas := PackedFloat32Array()
	for z in range(-1, ancho + 1):
		for x in range(-1, ancho + 1):
			var muestra := Vector2i(centro) + Vector2i(x, z) * Geo.PASO
			alturas.append(geo.altura_muestra(muestra, cambios))
	for z in ancho:
		for x in ancho:
			var p := Vector2(x, z) * Geo.PASO
			var absoluto := Vector2i(centro + p)
			var muestra := (z + 1) * dimension_muestras + x + 1
			var h := alturas[muestra]
			var dx := alturas[muestra + 1] - alturas[muestra - 1]
			var dz := alturas[muestra + dimension_muestras] - alturas[muestra - dimension_muestras]
			var normal := Vector3(-dx, 2.0 * Geo.PASO, -dz).normalized()
			normales.append(normal)
			colores.append(geo.color(Vector2(absoluto), h, normal))
			puntos.append(Vector3(p.x, h, p.y))
	var tiene_agua := false
	for z in ancho - 1:
		for x in ancho - 1:
			var i := z * ancho + x
			var a := puntos[i]
			var b := puntos[i + 1]
			var c := puntos[i + ancho]
			var d := puntos[i + ancho + 1]
			for indice: int in [i, i + 1, i + ancho, i + 1, i + ancho + 1, i + ancho]:
				superficie.set_color(colores[indice])
				superficie.set_normal(normales[indice])
				superficie.add_vertex(puntos[indice])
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
	var radio := Trazado.centro_lote(clave).length()
	if radio < Trazado.RADIO + 70.0:
		var ciudad := Ciudad.new()
		add_child(ciudad)
		ciudad.construir(clave, calidad)
	if radio > Trazado.RADIO - 35.0:
		instanciar_arboles(ubicar_pinos(geo, centro, puntos, ancho, calidad), Pino.obtener_malla(), "Pinos")
		instanciar_arboles(ubicar_pinos(geo, centro, puntos, ancho, calidad, true), Arbol.obtener_malla(), "ArbolesFrondosos")

# Interpola sobre los mismos triángulos que usa la malla y su colisión.
func altura_en_malla(p: Vector2, puntos: Array[Vector3], ancho: int) -> float:
	var cuadricula := p / Geo.PASO
	var celda := Vector2i(cuadricula.floor()).clamp(Vector2i.ZERO, Vector2i.ONE * (ancho - 2))
	var t := cuadricula - Vector2(celda)
	var i := celda.y * ancho + celda.x
	var b := puntos[i + 1].y
	var c := puntos[i + ancho].y
	if t.x + t.y <= 1.0:
		var a := puntos[i].y
		return a + (b - a) * t.x + (c - a) * t.y
	var d := puntos[i + ancho + 1].y
	return d + (c - d) * (1.0 - t.x) + (b - d) * (1.0 - t.y)

func suelo_para_pino(local: Vector2, h: float, radio: float, puntos: Array[Vector3], ancho: int) -> bool:
	for i in 8:
		var rumbo := Vector2.from_angle(TAU * i / 8.0)
		var borde := altura_en_malla(local + rumbo * radio, puntos, ancho)
		if absf(borde - h) > 0.77 or borde < 2.1:
			return false
	return true

func ubicar_pinos(geo: Geo, centro: Vector2, puntos: Array[Vector3], ancho: int, calidad: int, frondosos := false) -> Array[Transform3D]:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(centro) ^ geo.relieve.seed
	var transformaciones: Array[Transform3D] = []
	var ocupados: Array[Vector2] = []
	for i in 11 + 7 * calidad:
		var local := Vector2(rng.randf_range(3, Geo.LADO - 3), rng.randf_range(3, Geo.LADO - 3))
		var p := centro + local
		var h := altura_en_malla(local, puntos, ancho)
		var alto := rng.randf_range(4.6, 7.9)
		var azimut := rng.randf_range(0, TAU)
		if p.length_squared() > Geo.RADIO * Geo.RADIO or p.length_squared() < pow(Trazado.RADIO + 4.0, 2.0) or h < 2.8 or h > 69.0:
			continue
		var humedad := geo.bosque.get_noise_2d(p.x, p.y)
		# Cada candidato pertenece a una sola especie, con la misma distribución determinista.
		var hoja_ancha := humedad < 0.15 and h < 49.0
		if humedad < -0.18 or not suelo_para_pino(local, h, alto * 0.244, puntos, ancho):
			continue
		var cerca := false
		for otro in ocupados:
			if otro.distance_squared_to(local) < 9.0:
				cerca = true
				break
		if cerca:
			continue
		ocupados.append(local)
		if frondosos == hoja_ancha:
			var orientacion := Basis(Vector3.UP, azimut).scaled(Vector3.ONE * alto)
			transformaciones.append(Transform3D(orientacion, Vector3(local.x, h - 0.055, local.y)))
	return transformaciones

func instanciar_arboles(transformaciones: Array[Transform3D], malla: Mesh, nombre: String) -> void:
	if transformaciones.is_empty():
		return
	var lote := MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_3D
	lote.mesh = malla
	lote.instance_count = transformaciones.size()
	for i in transformaciones.size():
		lote.set_instance_transform(i, transformaciones[i])
	var grupo := MultiMeshInstance3D.new()
	grupo.name = nombre
	grupo.multimesh = lote
	grupo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grupo)
