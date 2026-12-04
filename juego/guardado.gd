extends RefCounted

const ARCHIVO := "user://primer-piso.dat"
const AJUSTES := "user://ajustes.dat"

static func leer(ruta: String) -> Dictionary:
	for candidato in [ruta, ruta + ".anterior"]:
		var archivo := FileAccess.open(candidato, FileAccess.READ)
		if archivo == null:
			continue
		var datos: Variant = archivo.get_var(false)
		if datos is Dictionary:
			return datos
	return {}

static func escribir(ruta: String, datos: Dictionary) -> bool:
	var temporal := ruta + ".tmp"
	var anterior := ruta + ".anterior"
	var archivo := FileAccess.open(temporal, FileAccess.WRITE)
	if archivo == null:
		return false
	archivo.store_var(datos, false)
	archivo.flush()
	var correcto := archivo.get_error() == OK
	archivo.close()
	if not correcto:
		return false
	if FileAccess.file_exists(ruta):
		if DirAccess.rename_absolute(ruta, anterior) != OK:
			return false
	return DirAccess.rename_absolute(temporal, ruta) == OK
