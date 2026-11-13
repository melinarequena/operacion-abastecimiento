extends Node2D

const PIXEL := 4
const PALETA := {
	"#": Color("#252032"), "m": Color("#88585e"), "M": Color("#bc8571"),
	"V": Color("#465266"), "L": Color("#81969d"), "p": Color("#efb08b"),
	"o": Color("#f59262"), "Y": Color("#ffd17b"), "W": Color("#fff0ba"),
}

const AL_COSTADO := [
	"..............###",
	"...........###LV#",
	"........###LV###.",
	"..#######LV###...",
	".#Mmm##LVV#.....",
	"#Mmm##pp###.....",
	"#mm###pp#.......",
	".###.###........",
]

const AL_AIRE := [
	"...####",
	"...#LV#",
	"...#LV#",
	"...#LV#",
	"...#LV#",
	"...#LV#",
	"...#LV#",
	"...#LV#",
	"..##LV#",
	"..#LVV#",
	".##LV##",
	".#ppV#.",
	"##pp##.",
	"#MMm#..",
	"#Mmm#..",
	"#Mmm#..",
	".###...",
]

const DESTELLO := [
	"......Y......",
	"......Y......",
	"..o..YWY..o..",
	"...YYYWYYY...",
	"....YWWWY....",
	".YYWWWWWWWYY.",
	"....YWWWY....",
	"...o.YWY.o...",
	"..o...Y...o..",
	"......o......",
]

var _levantado := false
var _destello := false


func mostrar_pose(levantado: bool, destello: bool = false) -> void:
	_levantado = levantado
	_destello = destello
	queue_redraw()


func _draw() -> void:
	if _levantado:
		_dibujar_pixeles(AL_AIRE, Vector2(28, -100))
	else:
		_dibujar_pixeles(AL_COSTADO, Vector2(-5, -55))
	if _destello:
		_dibujar_pixeles(DESTELLO, Vector2(20, -135))


func _dibujar_pixeles(filas: Array, origen: Vector2) -> void:
	for y in filas.size():
		var fila: String = filas[y]
		for x in fila.length():
			var simbolo := fila[x]
			if PALETA.has(simbolo):
				var posicion := origen + Vector2(x, y) * PIXEL
				draw_rect(Rect2(posicion, Vector2(PIXEL, PIXEL)), PALETA[simbolo])
