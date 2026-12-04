extends Node2D

signal deteccion(centro: Vector2)

const PATRULLAS := [
	Vector2(540, 250), Vector2(1110, 250), Vector2(1730, 250),
	Vector2(2360, 250), Vector2(3040, 250), Vector2(3750, 250),
	Vector2(4380, 250),
]
const ALCANCE_HAZ := Vector2(84, 72)
const ALTURA := 120.0
const ESPERA_ENTRE_BOMBAS := 3.3
const VERDE := Color("#9ef794")
const ALERTA := Color("#ff9eb8")
const PIXEL := Vector2(4, 4)

var _tiempo := 0.0
var _esperas: Array[float] = []
var _velocidad_barrido := 0.85


func reiniciar(activos: bool, entrega_final: bool = false) -> void:
	_tiempo = 0.0
	_velocidad_barrido = 1.05 if entrega_final else 0.85
	_esperas.resize(PATRULLAS.size())
	_esperas.fill(0.0)
	visible = activos
	queue_redraw()


func avanzar(delta: float, jugador: Vector2) -> void:
	_tiempo += delta
	for indice in PATRULLAS.size():
		_esperas[indice] = maxf(0.0, _esperas[indice] - delta)
		var centro := _centro_haz(indice)
		var distancia := (jugador - centro) / ALCANCE_HAZ
		if _esperas[indice] == 0.0 and distancia.length_squared() <= 1.0:
			_esperas[indice] = ESPERA_ENTRE_BOMBAS
			deteccion.emit(jugador.snapped(PIXEL))
	queue_redraw()


func _centro_haz(indice: int) -> Vector2:
	var fase := _tiempo * _velocidad_barrido + indice * 1.7
	# El haz barre de un borde al otro; ya no queda un carril superior o inferior sin vigilar.
	return (PATRULLAS[indice] + Vector2(sin(fase * 0.6) * 78, sin(fase) * 184)).snapped(PIXEL)


func _draw() -> void:
	for indice in PATRULLAS.size():
		var centro := _centro_haz(indice)
		var dron := centro - Vector2(0, ALTURA)
		var detecto := _esperas[indice] > ESPERA_ENTRE_BOMBAS - 0.40
		var color := ALERTA if detecto else VERDE
		_dibujar_haz(centro, dron, color)
		_dibujar_dron(dron, color)


func _dibujar_haz(centro: Vector2, dron: Vector2, color: Color) -> void:
	var borde := PackedVector2Array()
	for indice in 24:
		var punto := centro + Vector2.from_angle(indice * TAU / 24) * ALCANCE_HAZ
		borde.append(punto.snapped(PIXEL))
	draw_colored_polygon(PackedVector2Array([
		dron + Vector2(-6, 8), dron + Vector2(6, 8),
		centro + Vector2(ALCANCE_HAZ.x, 0), centro + Vector2(0, ALCANCE_HAZ.y),
		centro - Vector2(ALCANCE_HAZ.x, 0),
	]), Color(color, 0.22))
	draw_colored_polygon(borde, Color(color, 0.21))
	borde.append(borde[0])
	draw_polyline(borde, Color(color, 0.86), 2.0)


func _dibujar_dron(centro: Vector2, color: Color) -> void:
	var contorno := Color("#181b30")
	draw_rect(Rect2(centro + Vector2(-30, -7), Vector2(60, 11)), contorno)
	draw_rect(Rect2(centro + Vector2(-13, -11), Vector2(26, 25)), contorno)
	draw_rect(Rect2(centro + Vector2(-10, -8), Vector2(20, 17)), Color("#646e8c"))
	draw_rect(Rect2(centro + Vector2(-8, -7), Vector2(16, 4)), Color("#a2b0cc"))
	draw_rect(Rect2(centro + Vector2(-5, 3), Vector2(10, 7)), color)
	var rotor := 16.0 if int(_tiempo * 22.0) % 2 == 0 else 22.0
	for lado in [-1, 1]:
		var punta := centro + Vector2(lado * 23, -9)
		draw_rect(Rect2(punta - Vector2(rotor / 2.0, 0), Vector2(rotor, 4)), Color("#a2b0cc"))
		draw_rect(Rect2(punta + Vector2(-2, 8), Vector2(4, 4)), color)
