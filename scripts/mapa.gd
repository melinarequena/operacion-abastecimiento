extends Node2D

const ANCHO := 4950.0
const ALTO := 500.0
const SALIDA := Vector2(165, 250)
const ENTREGA := Vector2(4820, 250)
const RADIO_ENTREGA := 46.0

const OBSTACULOS := [
	Rect2(390, 300, 128, 49), Rect2(615, 86, 126, 54), Rect2(785, 234, 123, 48),
	Rect2(995, 365, 135, 57), Rect2(1160, 123, 140, 46), Rect2(1390, 235, 118, 57),
	Rect2(1560, 350, 128, 58), Rect2(1725, 152, 150, 48), Rect2(1945, 240, 118, 57),
	Rect2(2120, 76, 128, 51), Rect2(2250, 340, 142, 50), Rect2(2465, 212, 125, 52),
	Rect2(2620, 102, 135, 45), Rect2(2755, 364, 151, 50), Rect2(2945, 248, 132, 54),
	Rect2(3160, 116, 147, 50), Rect2(3335, 335, 132, 48), Rect2(3520, 220, 130, 51),
	Rect2(3695, 100, 116, 55), Rect2(3860, 325, 133, 56), Rect2(4045, 218, 117, 53),
	Rect2(4260, 110, 124, 50), Rect2(4455, 337, 132, 52),
]


func _ready() -> void:
	for obstaculo: Rect2 in OBSTACULOS:
		_agregar_colision(obstaculo.grow(-5))
	_agregar_colision(Rect2(-30, -30, ANCHO + 60, 59))
	_agregar_colision(Rect2(-30, ALTO - 29, ANCHO + 60, 59))
	_agregar_colision(Rect2(-30, 0, 55, ALTO))
	_agregar_colision(Rect2(ANCHO - 25, 0, 55, ALTO))


func _agregar_colision(area: Rect2) -> void:
	var cuerpo := StaticBody2D.new()
	var colision := CollisionShape2D.new()
	var rectangulo := RectangleShape2D.new()
	rectangulo.size = area.size
	colision.shape = rectangulo
	cuerpo.position = area.get_center()
	cuerpo.add_child(colision)
	add_child(cuerpo)
