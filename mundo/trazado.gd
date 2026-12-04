extends RefCounted

const RADIO := 1500.0
const COTA := 22.0
const PLAZA := 64.0
const LOTE := 48
const MURALLA := 1497.0
const SEMIPUERTA := 10.0
const MARGEN := 1530.0

static func plaza(p: Vector2) -> bool:
	return maxf(absf(p.x), absf(p.y)) <= PLAZA

static func avenida(p: Vector2) -> bool:
	return minf(absf(p.x), absf(p.y)) <= 9.0

static func construible(centro: Vector2) -> bool:
	return centro.length() <= MURALLA - 35.0 and maxf(absf(centro.x), absf(centro.y)) >= PLAZA + 20.0

static func centro_lote(clave: Vector2i) -> Vector2:
	return Vector2(clave * LOTE) + Vector2.ONE * (LOTE / 2.0)
