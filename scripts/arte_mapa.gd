extends Node2D

const Mapa = preload("res://scripts/mapa.gd")
const ATARDECER = preload("res://assets/atardecer.png")
const FUENTE = preload("res://assets/PixelifySans.ttf")

const CONTORNO := Color("#322638")
const SOMBRA := Color("#8f5864")
const TIERRA := Color("#ba7775")
const ARENA := Color("#d7957d")
const ORO := Color("#f5cf87")
const CREMA := Color("#fff0b8")
const LILA := Color("#9584a2")
const PIZARRA := Color("#52465f")
const VERDE := Color("#657d72")
const TEJA := Color("#a85261")
const AMARILLO_ENTREGA := Color("#ffe45d")

@onready var _circulos_de_bases: Node2D = $CirculosDeBases


func _ready() -> void:
	_circulos_de_bases.draw.connect(_dibujar_circulos_de_bases)


func _draw() -> void:
	_dibujar_atardecer()
	_dibujar_suelo()
	for indice in Mapa.OBSTACULOS.size():
		_dibujar_obstaculo(Mapa.OBSTACULOS[indice], indice)
	_dibujar_base(Mapa.SALIDA, "A", VERDE, true)
	_dibujar_base(Mapa.ENTREGA, "B", TEJA, false)


func _dibujar_atardecer() -> void:
	const ANCHO_FONDO := 1125.0
	for tramo in ceili(Mapa.ANCHO / ANCHO_FONDO):
		draw_set_transform(Vector2(ANCHO_FONDO * (tramo + tramo % 2), 0),
			0, Vector2(1 - 2 * (tramo % 2), 1))
		draw_texture_rect(ATARDECER, Rect2(0, -142, ANCHO_FONDO, 174), false)
	draw_set_transform(Vector2.ZERO)


func _dibujar_suelo() -> void:
	draw_rect(Rect2(0, 22, Mapa.ANCHO, Mapa.ALTO - 22), TIERRA)
	draw_rect(Rect2(0, 22, Mapa.ANCHO, 7), CONTORNO)
	draw_rect(Rect2(0, 29, Mapa.ANCHO, 8), ARENA)
	draw_rect(Rect2(0, Mapa.ALTO - 26, Mapa.ANCHO, 26), SOMBRA)

	# Los tramos escalonados y las motas usan posiciones fijas.
	for x in range(0, int(Mapa.ANCHO), 48):
		var y := 215.0 + snappedf(sin(x * 0.006) * 33.0, 6.0)
		draw_rect(Rect2(x, y - 6, 48, 106), Color("#ca8879"))
		draw_rect(Rect2(x, y, 48, 92), ARENA)
		draw_rect(Rect2(x + 3, y + 9, 19, 3), Color("#e2a285"))
		draw_rect(Rect2(x + 27, y + 78, 15, 3), Color("#c28577"))

	var azar := RandomNumberGenerator.new()
	azar.seed = 72
	for indice in roundi(Mapa.ANCHO * 0.15):
		var punto := Vector2(azar.randi_range(0, int(Mapa.ANCHO / 3) - 2) * 3, azar.randi_range(13, 155) * 3)
		var color := Color("#ac6d72") if indice % 3 == 0 else Color("#c98579")
		draw_rect(Rect2(punto, Vector2(azar.randi_range(1, 4) * 3, 3)), color)
		if indice % 11 == 0:
			_piedritas(punto)
	for x in range(271, int(Mapa.ANCHO) - 200, 174):
		_marca_suelo(Vector2(x, 377 + x % 38))
		_marca_suelo(Vector2(x + 92, 117 - x % 38))
	for x in range(25, int(Mapa.ANCHO), 97):
		_poste(Vector2(x, 28))
		draw_rect(Rect2(x + 8, 21, 89, 3), PIZARRA)
		draw_rect(Rect2(x + 8, 12, 89, 3), PIZARRA)
	for x in range(310, int(Mapa.ANCHO) - 130, 264):
		_arbusto(Vector2(x, 468))
		_arbusto(Vector2(x + 52, 36))


func _poste(punto: Vector2) -> void:
	draw_rect(Rect2(punto + Vector2(-2, -24), Vector2(9, 30)), CONTORNO)
	draw_rect(Rect2(punto + Vector2(0, -22), Vector2(4, 24)), LILA)
	draw_rect(Rect2(punto + Vector2(-4, 4), Vector2(15, 3)), SOMBRA)


func _arbusto(punto: Vector2) -> void:
	_bloque(punto, Rect2(-24, -7, 48, 10), SOMBRA)
	_bloque(punto, Rect2(-21, -17, 42, 17), CONTORNO)
	_bloque(punto, Rect2(-13, -23, 26, 17), CONTORNO)
	_bloque(punto, Rect2(-17, -14, 33, 11), VERDE)
	_bloque(punto, Rect2(-8, -20, 19, 8), Color("#91a285"))
	_bloque(punto, Rect2(7, -11, 8, 5), Color("#aab28a"))


func _piedritas(punto: Vector2) -> void:
	_bloque(punto, Rect2(0, 0, 9, 3), SOMBRA)
	_bloque(punto, Rect2(3, -3, 6, 3), Color("#e0a689"))
	_bloque(punto, Rect2(15, 3, 5, 3), SOMBRA)


func _marca_suelo(punto: Vector2) -> void:
	var color := Color("#ac6d72")
	_bloque(punto, Rect2(-15, -3, 30, 6), color)
	_bloque(punto, Rect2(-9, -6, 18, 12), color)
	_bloque(punto, Rect2(-3, -9, 6, 18), color)


func _dibujar_obstaculo(area: Rect2, indice: int) -> void:
	var posicion := area.position.snapped(Vector2(3, 3))
	var ancho := roundf(area.size.x / 3.0) * 3.0
	var alto := roundf(area.size.y / 3.0) * 3.0
	_bloque(posicion, Rect2(6, 12, ancho + 3, alto - 3), SOMBRA)
	if indice % 3 == 0:
		var cantidad := 3
		var ancho_caja := ancho / cantidad
		for columna in cantidad:
			_caja(posicion + Vector2(columna * ancho_caja, 0), Vector2(ancho_caja - 3, alto))
	elif indice % 3 == 1:
		_roca(posicion, ancho, alto)
	else:
		_caja(posicion, Vector2(ancho * 0.59, alto), VERDE)
		_barril(posicion + Vector2(ancho * 0.59 + 2, 3), Vector2(ancho * 0.19, alto - 3))
		_barril(posicion + Vector2(ancho * 0.80 + 2, 0), Vector2(ancho * 0.19, alto))


func _roca(punto: Vector2, ancho: float, alto: float) -> void:
	_bloque(punto, Rect2(0, 14, ancho, alto - 20), CONTORNO)
	_bloque(punto, Rect2(10, 5, ancho - 21, alto - 5), CONTORNO)
	_bloque(punto, Rect2(27, 0, ancho - 51, alto - 3), CONTORNO)
	_bloque(punto, Rect2(4, 17, ancho - 9, alto - 25), PIZARRA)
	_bloque(punto, Rect2(14, 8, ancho - 29, alto - 19), LILA)
	_bloque(punto, Rect2(29, 4, ancho - 55, alto - 22), LILA)
	_bloque(punto, Rect2(34, 7, ancho - 66, 6), Color("#c5a6ac"))
	_bloque(punto, Rect2(ancho - 45, 21, 24, 10), Color("#796982"))
	_bloque(punto, Rect2(25, alto - 15, 34, 6), PIZARRA)


func _caja(punto: Vector2, medida: Vector2, color: Color = Color("#b97861")) -> void:
	draw_rect(Rect2(punto, medida), CONTORNO)
	draw_rect(Rect2(punto + Vector2(3, 3), medida - Vector2(6, 6)), color)
	_bloque(punto, Rect2(3, 3, medida.x - 6, 5), color.lightened(0.26))
	_bloque(punto, Rect2(3, medida.y - 9, medida.x - 6, 6), color.darkened(0.30))
	_bloque(punto, Rect2(8, 8, 4, medida.y - 15), color.darkened(0.30))
	_bloque(punto, Rect2(medida.x - 11, 8, 4, medida.y - 15), color.darkened(0.30))
	_bloque(punto, Rect2(medida.x / 2 - 6, medida.y / 2 - 3, 12, 6), ORO)


func _barril(punto: Vector2, medida: Vector2) -> void:
	_bloque(punto, Rect2(0, 5, medida.x, medida.y - 9), CONTORNO)
	_bloque(punto, Rect2(3, 0, medida.x - 6, medida.y), CONTORNO)
	_bloque(punto, Rect2(3, 6, medida.x - 6, medida.y - 12), TEJA)
	_bloque(punto, Rect2(5, 3, medida.x - 10, 5), Color("#df8c78"))
	_bloque(punto, Rect2(3, medida.y - 12, medida.x - 6, 4), ORO)
	_bloque(punto, Rect2(6, 12, 3, medida.y - 28), Color("#df8c78"))


func _dibujar_base(centro: Vector2, letra: String, color: Color, es_salida: bool) -> void:
	var punto := centro + Vector2(-116, -181)
	_bloque(punto, Rect2(9, 146, 226, 18), SOMBRA)
	_bloque(punto, Rect2(12, 55, 205, 99), CONTORNO)
	_bloque(punto, Rect2(17, 61, 195, 88), color.darkened(0.12))
	for x in range(24, 208, 15):
		_bloque(punto, Rect2(x, 83, 3, 63), color.lightened(0.13))
	_bloque(punto, Rect2(6, 146, 217, 8), CONTORNO)
	_dibujar_techo(punto, color)
	_dibujar_puerta(punto)
	_ventana(punto + Vector2(24, 92))
	_ventana(punto + Vector2(158, 92))
	_antena(punto + Vector2(166, 42), es_salida)

	_caja(punto + Vector2(-7, 129), Vector2(39, 32))
	_caja(punto + Vector2(26, 141), Vector2(32, 24), VERDE)
	_barril(punto + Vector2(203, 123), Vector2(24, 37))
	_barril(punto + Vector2(223, 130), Vector2(24, 37))
	_bloque(punto, Rect2(233, 68, 6, 45), CONTORNO)
	_bloque(punto, Rect2(215, 58, 42, 29), CONTORNO)
	_bloque(punto, Rect2(218, 61, 36, 23), ORO)
	draw_string(FUENTE, punto + Vector2(230, 81), letra,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 22, CONTORNO)


func _dibujar_techo(punto: Vector2, color: Color) -> void:
	for fila in 7:
		var margen := float(6 - fila) * 10.0
		_bloque(punto, Rect2(margen, 38 + fila * 6, 230 - 2 * margen, 7), CONTORNO)
		_bloque(punto, Rect2(margen + 4, 39 + fila * 6, 222 - 2 * margen, 5), color.lightened(0.24))
	_bloque(punto, Rect2(0, 79, 230, 10), CONTORNO)
	_bloque(punto, Rect2(4, 79, 222, 4), LILA)
	for x in range(21, 220, 26):
		_bloque(punto, Rect2(x, 71, 12, 3), color.lightened(0.48))


func _dibujar_puerta(punto: Vector2) -> void:
	_bloque(punto, Rect2(73, 100, 82, 50), CONTORNO)
	_bloque(punto, Rect2(78, 105, 72, 44), PIZARRA)
	for y in range(106, 147, 7):
		_bloque(punto, Rect2(81, y, 66, 3), LILA)
	_bloque(punto, Rect2(72, 149, 84, 6), Color("#caa296"))


func _ventana(punto: Vector2) -> void:
	_bloque(punto, Rect2(0, 0, 45, 29), CONTORNO)
	_bloque(punto, Rect2(4, 4, 37, 19), ORO)
	_bloque(punto, Rect2(7, 4, 8, 14), CREMA)
	_bloque(punto, Rect2(21, 4, 4, 19), PIZARRA)
	_bloque(punto, Rect2(-3, 24, 51, 5), LILA)


func _antena(punto: Vector2, es_salida: bool) -> void:
	_bloque(punto, Rect2(-9, -6, 21, 8), CONTORNO)
	_bloque(punto, Rect2(-3, -41, 7, 38), CONTORNO)
	_bloque(punto, Rect2(-1, -40, 3, 34), LILA)
	_bloque(punto, Rect2(-18, -36, 36, 4), CONTORNO)
	_bloque(punto, Rect2(-13, -27, 26, 4), CONTORNO)
	_bloque(punto, Rect2(-4, -46, 9, 6), ORO if es_salida else Color("#ff776f"))


func _dibujar_circulos_de_bases() -> void:
	# Los dos círculos conservan su color durante el cambio a la noche.
	for centro: Vector2 in [Mapa.SALIDA, Mapa.ENTREGA]:
		var puntos := PackedVector2Array()
		for indice in 32:
			var direccion := Vector2.from_angle(indice * TAU / 32)
			puntos.append((centro + direccion * Mapa.RADIO_ENTREGA).snapped(Vector2(3, 3)))
		for punto in puntos:
			_circulos_de_bases.draw_rect(Rect2(punto - Vector2(5, 5), Vector2(10, 10)), CONTORNO)
		for punto in puntos:
			_circulos_de_bases.draw_rect(Rect2(punto - Vector2(3, 3), Vector2(7, 7)), AMARILLO_ENTREGA)


func _bloque(origen: Vector2, area: Rect2, color: Color) -> void:
	draw_rect(Rect2(origen + area.position, area.size), color)
