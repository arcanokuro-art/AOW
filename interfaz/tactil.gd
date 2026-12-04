extends Control

const Jugador = preload("res://juego/jugador.gd")
var jugador: Jugador
var movimiento := -1
var mirada := -1
var inicio := Vector2.ZERO
var palanca := Vector2.ZERO
var botones: Array[Dictionary] = []
var pulsados: Dictionary = {}

func registrar(boton: Button, pulsar: Callable, soltar: Callable) -> void:
	boton.mouse_filter = Control.MOUSE_FILTER_IGNORE
	botones.append({"boton": boton, "pulsar": pulsar, "soltar": soltar})

func _input(evento: InputEvent) -> void:
	if not evento is InputEventScreenTouch or not is_visible_in_tree():
		return
	if not evento.pressed and pulsados.has(evento.index):
		var enlace: Dictionary = pulsados[evento.index]
		pulsados.erase(evento.index)
		enlace.boton.set_pressed_no_signal(false)
		if enlace.soltar.is_valid():
			enlace.soltar.call()
		get_viewport().set_input_as_handled()
	elif evento.pressed:
		for enlace in botones:
			if enlace.boton.get_global_rect().has_point(evento.position):
				get_viewport().set_input_as_handled()
				if enlace.soltar.is_valid():
					pulsados[evento.index] = enlace
					enlace.boton.set_pressed_no_signal(true)
				enlace.pulsar.call()
				break

func reiniciar() -> void:
	movimiento = -1
	mirada = -1
	palanca = Vector2.ZERO
	for enlace in pulsados.values():
		enlace.boton.set_pressed_no_signal(false)
	pulsados.clear()
	queue_redraw()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	var centro := inicio if movimiento >= 0 else Vector2(110, size.y - 115)
	draw_circle(centro, 56.0, Color(0.14, 0.22, 0.19, 0.62))
	draw_arc(centro, 56.0, 0.0, TAU, 48, Color(1, 1, 1, 0.45), 2, true)
	draw_circle(centro + palanca, 21.0, Color(1, 1, 1, 0.58))

func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventScreenTouch:
		if evento.pressed and evento.position.x < size.x * 0.43 and movimiento < 0:
			movimiento = evento.index
			inicio = evento.position
		elif evento.pressed and evento.position.x >= size.x * 0.43 and mirada < 0:
			mirada = evento.index
		elif not evento.pressed and evento.index == movimiento:
			movimiento = -1
			palanca = Vector2.ZERO
			jugador.tocar_movimiento = Vector2.ZERO
		elif not evento.pressed and evento.index == mirada:
			mirada = -1
		queue_redraw()
	elif evento is InputEventScreenDrag:
		if evento.index == movimiento:
			palanca = (evento.position - inicio).limit_length(56.0)
			jugador.tocar_movimiento = palanca / 56.0
			queue_redraw()
		elif evento.index == mirada:
			jugador.mirar(evento.relative * 1.5)
