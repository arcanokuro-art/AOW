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

func altura_muestra(punto: Vector2i, cambios: Dictionary) -> float:
	if cambios.has(punto):
		return float(cambios[punto])
	return altura(Vector2(punto))

func color(p: Vector2, h: float, normal: Vector3) -> Color:
	var manchas := bosque.get_noise_2d(p.x, p.y)
	var pradera := Color("4b7850").lerp(Color("99b76a"), smoothstep(-0.40, 0.45, manchas))
	var suelo := Color("865238").lerp(Color("bc895f"), smoothstep(-0.42, 0.48, manchas))
	var arenisca := Color("d6ae7e")
	var roca := Color("857485")
	var veta := detalle.get_noise_2d(p.x * 0.42, p.y * 0.42)
	var expuesto := 1.0 - smoothstep(0.54, 0.91, normal.y + veta * 0.16)
	var montana := smoothstep(58.0, 84.0, h)
	var vegetado := pradera.lerp(suelo, expuesto)
	vegetado = vegetado.lerp(roca, maxf(montana, 1.0 - smoothstep(0.28, 0.58, normal.y)))
	return arenisca.lerp(vegetado, smoothstep(0.8, 3.7, h))
