extends Node2D

signal impacto(posicion: Vector2, radio: float)

const Mapa = preload("res://scripts/mapa.gd")
const AVISO_SEGUNDOS := 1.45
const EXPLOSION_SEGUNDOS := 0.50
const RADIO := 72.0
const RADIO_SUPERBOMBA := 132.0
const AVISO_SUPERBOMBA := 1.0
const COLOR_AVISO := Color("#ffe094")
const COLOR_SUPERBOMBA := Color("#ff9eb8")
const PIXEL := Vector2(4, 4)
const INTERVALO_POR_TRAMO := [2.15, 1.90, 1.70]

# Estas coordenadas son posiciones de juego en el mapa, en píxeles.
const ZONAS := [
	Vector2(465, 250), Vector2(685, 162), Vector2(865, 340), Vector2(1060, 250),
	Vector2(1260, 162), Vector2(1430, 320), Vector2(1610, 250), Vector2(1810, 150),
	Vector2(2000, 335), Vector2(2190, 230), Vector2(2370, 145), Vector2(2550, 325),
	Vector2(2730, 220), Vector2(2910, 145), Vector2(3090, 325), Vector2(3270, 220),
	Vector2(3470, 150), Vector2(3660, 335), Vector2(3840, 220), Vector2(4020, 145),
	Vector2(4160, 310), Vector2(4350, 145), Vector2(4610, 310),
]

var _avisos: Array[Dictionary] = []
var _tiempo_hasta_aviso := 0.0
var _turno := 0
var _tramo := 1


func reiniciar(tramo: int = 1) -> void:
	_avisos.clear()
	_tramo = clampi(tramo, 1, 3)
	_tiempo_hasta_aviso = 0.35
	_turno = 0
	queue_redraw()


func lanzar_superbomba(centro: Vector2, velocidad: Vector2 = Vector2.ZERO) -> void:
	var destino := _anticipar_movimiento(centro, velocidad, AVISO_SUPERBOMBA)
	_agregar_aviso(destino, 0.0, RADIO_SUPERBOMBA, AVISO_SUPERBOMBA, COLOR_SUPERBOMBA)


func avanzar(
	delta: float, posicion_jugador: Vector2, lluvia_de_misiles: bool,
	velocidad: Vector2 = Vector2.ZERO
) -> void:
	if lluvia_de_misiles:
		_tiempo_hasta_aviso -= delta
		if _tiempo_hasta_aviso <= 0.0:
			_crear_avisos(posicion_jugador, velocidad)
			_tiempo_hasta_aviso = INTERVALO_POR_TRAMO[_tramo - 1]

	# Recorremos al revés para poder eliminar animaciones terminadas.
	for indice in range(_avisos.size() - 1, -1, -1):
		var aviso := _avisos[indice]
		var edad_anterior: float = aviso.edad
		aviso.edad += delta
		var espera: float = aviso.espera
		if edad_anterior < espera and aviso.edad >= espera:
			impacto.emit(aviso.posicion, aviso.radio)
		if aviso.edad >= espera + EXPLOSION_SEGUNDOS:
			_avisos.remove_at(indice)
	queue_redraw()


func _crear_avisos(jugador: Vector2, velocidad: Vector2) -> void:
	if jugador.x < Mapa.SALIDA.x + 100.0 or jugador.x > Mapa.ENTREGA.x - 120.0:
		return
	# Dos de cada tres ataques anticipan el movimiento. Frenar o doblar permite esquivarlos.
	# El círculo queda fijo al aparecer: la bomba nunca persigue al jugador.
	var principal := jugador
	if _turno % 3 != 2:
		principal = _anticipar_movimiento(jugador, velocidad, AVISO_SEGUNDOS)
	_agregar_aviso(principal, 0.0, RADIO, AVISO_SEGUNDOS, COLOR_AVISO)

	if _tramo >= 2 or jugador.x > Mapa.SALIDA.x + 1000.0:
		var sentido := -1.0 if velocidad.x < 0.0 else 1.0
		var secundaria := _zona_mas_cercana(principal.x + sentido * 180.0)
		# Dejamos una separación entre círculos para conservar una salida.
		if principal.distance_to(secundaria) > RADIO * 2.0 + 24.0:
			_agregar_aviso(secundaria, -0.22, RADIO, AVISO_SEGUNDOS, COLOR_AVISO)
	_turno += 1


func _anticipar_movimiento(origen: Vector2, velocidad: Vector2, espera: float) -> Vector2:
	var destino := origen + velocidad * espera
	destino.x = clampf(destino.x, Mapa.SALIDA.x + 120.0, Mapa.ENTREGA.x - 120.0)
	destino.y = clampf(destino.y, 42.0, Mapa.ALTO - 42.0)
	return destino


func _agregar_aviso(centro: Vector2, edad: float, radio: float, espera: float, color: Color) -> void:
	_avisos.append({"posicion": centro, "edad": edad, "radio": radio, "espera": espera, "color": color})


func _zona_mas_cercana(x: float) -> Vector2:
	var elegida: Vector2 = ZONAS[0]
	for zona: Vector2 in ZONAS:
		if absf(zona.x - x) < absf(elegida.x - x):
			elegida = zona
	return elegida


func _draw() -> void:
	for aviso in _avisos:
		var edad: float = aviso.edad
		if edad < 0.0:
			continue
		var centro: Vector2 = aviso.posicion
		var espera: float = aviso.espera
		if edad < espera:
			_dibujar_aviso(centro, edad / espera, aviso.radio, aviso.color)
		else:
			_dibujar_explosion(centro, (edad - espera) / EXPLOSION_SEGUNDOS, aviso.radio)


func _dibujar_aviso(centro: Vector2, avance: float, radio: float, color: Color) -> void:
	centro = centro.snapped(PIXEL)
	var pulso := 0.20 + 0.15 * avance + 0.07 * sin(avance * 27.0)
	_disco_pixelado(centro, radio, Color(0.42, 0.07, 0.22, pulso + 0.18), color)
	draw_rect(Rect2(centro + Vector2(-8, -2), Vector2(16, 4)), color)
	draw_rect(Rect2(centro + Vector2(-2, -8), Vector2(4, 16)), color)
	draw_rect(Rect2(centro + Vector2(-30, 25), Vector2(60, 7)), Color("#43263f"))
	draw_rect(Rect2(centro + Vector2(-28, 27), Vector2(56 * avance, 3)), color)

	if avance > 0.52:
		var altura := (1.0 - avance) * 270.0
		var destello := (centro - Vector2(altura * 0.35, altura)).snapped(PIXEL)
		var escala := radio / RADIO
		_disco_pixelado(destello, 11 * escala, Color("#f38469"), Color("#a45062"))
		draw_rect(Rect2(destello - Vector2(4, 4) * escala, Vector2(8, 12) * escala), Color("#fff4bf"))
		for chispa in 4:
			var punto := destello - Vector2(chispa * 4, chispa * 8 + 10)
			draw_rect(Rect2(punto, PIXEL), color)


func _dibujar_explosion(centro: Vector2, avance: float, radio_impacto: float) -> void:
	centro = centro.snapped(PIXEL)
	var radio := radio_impacto * (0.58 + avance * 0.50)
	var humo := Color(0.35, 0.19, 0.29, 1.0 - avance)
	var fuego := Color(0.98, 0.46, 0.35, 1.0 - avance)
	_disco_pixelado(centro, radio, humo, fuego)
	_disco_pixelado(centro + Vector2(0, -14), radio * (1.0 - avance) * 0.68,
		Color("#ffe29a"), fuego)
	for indice in 10:
		var direccion := Vector2.from_angle(indice * TAU / 10.0)
		var punto := (centro + direccion * radio * (1.0 + avance * 0.5)).snapped(PIXEL)
		draw_rect(Rect2(punto, PIXEL), Color(COLOR_AVISO, 1.0 - avance))


func _disco_pixelado(centro: Vector2, radio: float, relleno: Color, borde: Color) -> void:
	var filas := floori(radio / PIXEL.y)
	for fila in range(-filas, filas + 1):
		var y := fila * PIXEL.y
		var ancho := snappedf(sqrt(maxf(0, radio * radio - y * y)), PIXEL.x)
		draw_rect(Rect2(centro + Vector2(-ancho, y), Vector2(2 * ancho, PIXEL.y)), relleno)
		if absi(fila) == filas:
			draw_rect(Rect2(centro + Vector2(-ancho, y), Vector2(maxf(PIXEL.x, 2 * ancho), PIXEL.y)), borde)
		else:
			draw_rect(Rect2(centro + Vector2(-ancho, y), PIXEL), borde)
			draw_rect(Rect2(centro + Vector2(ancho - PIXEL.x, y), PIXEL), borde)
