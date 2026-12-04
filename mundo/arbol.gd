extends RefCounted

static var malla: ArrayMesh

static func obtener_malla() -> ArrayMesh:
	if malla != null:
		return malla
	var tronco := CylinderMesh.new()
	tronco.height = 0.82
	tronco.bottom_radius = 0.043
	tronco.top_radius = 0.017
	tronco.radial_segments = 7
	var copa := SphereMesh.new()
	copa.radial_segments = 9
	copa.rings = 5
	var madera := StandardMaterial3D.new()
	madera.albedo_color = Color("69513b")
	var tallo := SurfaceTool.new()
	tallo.append_from(tronco, 0, Transform3D(Basis.IDENTITY, Vector3(0, 0.41, 0)))
	malla = tallo.commit()
	malla.surface_set_material(0, madera)
	for datos: Array in [
		[Vector3(-0.12, 0.68, 0.03), Vector3(0.31, 0.38, 0.34), "4c8053"],
		[Vector3(0.11, 0.73, 0.04), Vector3(0.32, 0.39, 0.35), "68934f"],
		[Vector3(0.01, 0.79, -0.12), Vector3(0.36, 0.36, 0.33), "568c59"],
		[Vector3(0.02, 0.86, 0.04), Vector3(0.30, 0.28, 0.29), "82a961"],
	]:
		var superficie := SurfaceTool.new()
		superficie.append_from(copa, 0, Transform3D(Basis.from_scale(datos[1]), datos[0]))
		superficie.commit(malla)
		var acabado := StandardMaterial3D.new()
		acabado.albedo_color = Color(datos[2])
		malla.surface_set_material(malla.get_surface_count() - 1, acabado)
	return malla
