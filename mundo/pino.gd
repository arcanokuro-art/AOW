extends RefCounted

static var malla: ArrayMesh

static func obtener_malla() -> ArrayMesh:
	if malla != null:
		return malla
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	anillos(superficie, 0.0, 0.82, 0.029, 0.014, Color("674937"), 0)
	anillos(superficie, 0.25, 0.69, 0.244, 0.010, Color("215c4d"), 1)
	anillos(superficie, 0.43, 0.85, 0.193, 0.008, Color("337855"), 2)
	anillos(superficie, 0.63, 1.0, 0.137, 0.0, Color("489061"), 3)
	superficie.generate_normals()
	superficie.index()
	malla = superficie.commit()
	var acabado := StandardMaterial3D.new()
	acabado.vertex_color_use_as_albedo = true
	acabado.roughness = 0.96
	malla.surface_set_material(0, acabado)
	return malla

static func anillos(superficie: SurfaceTool, base: float, punta: float, ancho: float, copa: float, tono: Color, nivel: int) -> void:
	var inferior: Array[Vector3] = []
	var borde: Array[Vector3] = []
	var superior: Array[Vector3] = []
	for i in 8:
		var angulo := TAU * i / 8.0 + nivel * 0.27
		var rumbo := Vector3(cos(angulo), 0, sin(angulo))
		var variacion := 1.0 if nivel == 0 or i % 2 == 0 else 0.77
		inferior.append(rumbo * ancho * 0.48 + Vector3.UP * base)
		borde.append(rumbo * ancho * variacion + Vector3.UP * (base if nivel == 0 else lerpf(base, punta, 0.12)))
		superior.append(rumbo * copa + Vector3.UP * punta)
	for i in 8:
		var j := (i + 1) % 8
		if nivel > 0:
			triangulo(superficie, inferior[i], inferior[j], borde[i], tono.darkened(0.25))
			triangulo(superficie, borde[i], inferior[j], borde[j], tono.darkened(0.25))
		var color := tono.lerp(Color("a7c781"), 0.055 * float(i % 3))
		triangulo(superficie, borde[i], borde[j], superior[i], color)
		if copa > 0.0:
			triangulo(superficie, superior[i], borde[j], superior[j], color)

static func triangulo(superficie: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	superficie.set_color(color)
	superficie.add_vertex(a)
	superficie.set_color(color)
	superficie.add_vertex(b)
	superficie.set_color(color)
	superficie.add_vertex(c)
