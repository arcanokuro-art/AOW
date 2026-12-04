extends RefCounted

const RADIO := 50000.0
const FONDO := -1010.0
const ROCA_MADRE := -1000.0
const TECHO := 5000.0
const LADO := 48
const PASO := 3

var relieve := FastNoiseLite.new()
var detalle := FastNoiseLite.new()
var bosque := FastNoiseLite.new()

func _init(semilla: int) -> void:
	relieve.seed = semilla
	relieve.frequency = 0.0018
	detalle.seed = semilla + 1
	detalle.frequency = 0.028
	bosque.seed = semilla + 2
	bosque.frequency = 0.012

func altura(p: Vector2) -> float:
	var montes := pow(absf(relieve.get_noise_2d(p.x, p.y)), 1.45) * 168.0
	var base := 8.0 + montes + detalle.get_noise_2d(p.x, p.y) * 7.0
	var rio := absf(p.x - (95.0 + sin(p.y * 0.004) * 74.0))
	var lago := maxf(0.0, 1.0 - p.distance_to(Vector2(155, -290)) / 120.0)
	base = lerpf(-6.0, base, smoothstep(9.0, 40.0, rio))
	base = lerpf(base, -12.0, smoothstep(0.0, 0.6, lago))
	return clampf(base - smoothstep(46800.0, RADIO, p.length()) * 250.0, ROCA_MADRE, TECHO)

func color(p: Vector2, h: float, normal: Vector3) -> Color:
	if h < 2.4:
		return Color("c9ad76")
	if normal.y < 0.68 or h > 72.0:
		return Color("847a71")
	var mezcla := clampf(bosque.get_noise_2d(p.x, p.y) + 0.5, 0.0, 1.0)
	return Color("425b36").lerp(Color("96a458"), mezcla)
