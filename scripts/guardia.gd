extends Node2D

signal deteccion

const ArteJugador = preload("res://scripts/arte_jugador.gd")

const CENTRO_PATRULLA := Vector2(1120, 267)
const RADIO_LUZ := 57.0
const DISTANCIA_LUZ := 108.0
const VELOCIDAD_PERSEGUIDOR := 151.0
const DISTANCIA_CAPTURA := 25.0
const PASO_RASTRO := 12.0
const PUNTOS_ANTES_DE_DETECTAR := 15
const BLANCO := Color("#f5f4ff")
const ROSA := Color("#ff9eb8")

@onready var _guardia: ArteJugador = $Guardia
@onready var _perseguidor: ArteJugador = $Perseguidor

var _tiempo := 0.0
var _centro_luz := Vector2.ZERO
var _mano := Vector2.ZERO
var _rastro: Array[Vector2] = []


func _ready() -> void:
	_guardia.draw.connect(_dibujar_linterna)
	_perseguidor.draw.connect(_dibujar_alerta)


func reiniciar(activo: bool) -> void:
	_tiempo = 0.0
	_rastro.clear()
	_guardia.reiniciar()
	_perseguidor.reiniciar()
	_perseguidor.hide()
	visible = activo
	_actualizar_patrulla()


func avanzar(delta: float, jugador: Vector2) -> bool:
	_tiempo += delta
	_actualizar_patrulla()
	_registrar_paso(jugador)

	if not _perseguidor.visible and jugador.distance_to(_centro_luz) <= RADIO_LUZ:
		_perseguidor.position = _rastro.pop_front()
		_perseguidor.show()
		deteccion.emit()

	if _perseguidor.visible:
		_mover_perseguidor(delta, jugador)
		return _perseguidor.position.distance_to(jugador) <= DISTANCIA_CAPTURA
	return false


func _actualizar_patrulla() -> void:
	var fase := _tiempo * 1.24
	var anterior := _guardia.position
	_guardia.position = CENTRO_PATRULLA + Vector2(sin(fase) * 74.0, cos(fase * 0.8) * 25.0)
	var movimiento := _guardia.position - anterior
	var lado := 1.0 if cos(fase) >= 0.0 else -1.0
	_guardia.actualizar(Vector2(lado, 0), movimiento.length(), false)
	_mano = _guardia.position + Vector2(24.0 * lado, -42.0)
	var direccion := Vector2(lado, sin(fase * 1.5) * 0.65).normalized()
	_centro_luz = (_guardia.position + direccion * DISTANCIA_LUZ).snapped(Vector2(3, 3))
	queue_redraw()


func _registrar_paso(jugador: Vector2) -> void:
	if _rastro.is_empty() or _rastro.back().distance_to(jugador) >= PASO_RASTRO:
		_rastro.append(jugador)
	if not _perseguidor.visible and _rastro.size() > PUNTOS_ANTES_DE_DETECTAR:
		_rastro.pop_front()


func _mover_perseguidor(delta: float, jugador: Vector2) -> void:
	# Recorre las posiciones anteriores del jugador para bordear los obstáculos.
	var anterior := _perseguidor.position
	var distancia := VELOCIDAD_PERSEGUIDOR * delta
	while not _rastro.is_empty():
		var hasta_el_paso := _perseguidor.position.distance_to(_rastro.front())
		if hasta_el_paso > distancia:
			break
		_perseguidor.position = _rastro.pop_front()
		distancia -= hasta_el_paso

	var destino: Vector2 = jugador if _rastro.is_empty() else _rastro.front()
	_perseguidor.position = _perseguidor.position.move_toward(destino, distancia)
	var paso := _perseguidor.position - anterior
	_perseguidor.actualizar(paso.normalized(), paso.length(), false)


func _draw() -> void:
	var borde := PackedVector2Array()
	for indice in 32:
		var punto := _centro_luz + Vector2.from_angle(indice * TAU / 32) * RADIO_LUZ
		borde.append(punto.snapped(Vector2(3, 3)))
	var lateral := _mano.direction_to(_centro_luz).orthogonal() * RADIO_LUZ
	draw_colored_polygon(PackedVector2Array([
		_mano, _centro_luz + lateral, _centro_luz - lateral,
	]), Color(BLANCO, 0.24))
	draw_colored_polygon(borde, Color(BLANCO, 0.22))
	borde.append(borde[0])
	draw_polyline(borde, Color(BLANCO, 0.95), 2.0)


func _dibujar_linterna() -> void:
	var lado := signf(_mano.x - _guardia.position.x)
	_guardia.draw_rect(Rect2(19 * lado - 5, -46, 18, 9), Color("#191a28"))
	_guardia.draw_rect(Rect2(24 * lado - 3, -44, 6, 5), BLANCO)


func _dibujar_alerta() -> void:
	_perseguidor.draw_rect(Rect2(-5, -122, 10, 25), Color("#241a30"))
	_perseguidor.draw_rect(Rect2(-2, -119, 4, 12), ROSA)
	_perseguidor.draw_rect(Rect2(-2, -104, 4, 4), ROSA)


