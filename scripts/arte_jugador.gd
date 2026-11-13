extends Node2D

const PIXEL := 4
const PALETA := {
	"#": Color("#252032"), "O": Color("#434153"), "V": Color("#495a63"),
	"G": Color("#607f75"), "g": Color("#8ca891"), "L": Color("#b4c69c"),
	"S": Color("#cd8472"), "P": Color("#efb08b"), "p": Color("#ffe1aa"),
	"M": Color("#7d4a56"), "m": Color("#bf7b64"), "A": Color("#f3bc75"),
	"B": Color("#7598a5"), "W": Color("#fff2cc"),
}
const COLORES_UNIFORME_NEGRO := {
	"O": Color("#292b3c"), "V": Color("#34394b"), "G": Color("#353946"),
	"g": Color("#575c70"), "L": Color("#737a8f"), "M": Color("#292a39"),
	"m": Color("#474b5c"), "A": Color("#646c82"), "B": Color("#62697e"),
}

# Cada carácter pinta un píxel. Las piezas comparten la misma paleta.
const CABEZA := [
	".....#######....",
	"...##ggggLLg#...",
	"..#gGGggLLggg#..",
	".#gGGGGggggggg#.",
	".#GGGVGGgggggg#.",
	".#GGVGGGGgGGG##.",
	"..##O####GGG#OP#",
	"..#OSPPpp###PpP#",
	"..#OPSPPPP#WpPP#",
	"...#OPSPPP##pPP#",
	"....##SPPPPPPPP#",
	".....#OSPPPPPS#.",
	"......########..",
]

const CUERPO := [
	"......########.....",
	"...###mGgPPVGg##...",
	"..#mmMGgGGGGGgG#...",
	".#mAmMGGGGGGgGGG#..",
	".#mmMMGGGgGggGV#...",
	".#mMOMVGGGGVVG#....",
	".#mMMOVGGGGGG#.....",
	"..###OVVVOVG#......",
	".....#OAAAOO#......",
	".....########......",
]

const BOTA := [
	".####...",
	"#GVVO#..",
	"#VOGV#..",
	"#VOOO#..",
	"#O#OV##.",
	"#OOOOOB#",
	".######.",
]

const BRAZO := [
	".####..",
	"#gGGV#.",
	"#GGGV#.",
	".#VOG#.",
	"..#PSP#",
	"..#PpP#",
	"...###.",
]

@export var uniforme_negro := false

var _cabeza: ImageTexture
var _cuerpo: ImageTexture
var _bota: ImageTexture
var _brazo: ImageTexture
var _lado := 1.0
var _fase := 0.0
var _herido := false
var _en_movimiento := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cabeza = _crear_textura(CABEZA)
	_cuerpo = _crear_textura(CUERPO)
	_bota = _crear_textura(BOTA)
	_brazo = _crear_textura(BRAZO)


func actualizar(direccion: Vector2, distancia: float, herido: bool) -> void:
	if absf(direccion.x) > 0.1:
		_lado = signf(direccion.x)
	_en_movimiento = distancia > 0.25
	if _en_movimiento:
		_fase += distancia * 0.085
	_herido = herido
	queue_redraw()


func reiniciar() -> void:
	_lado = 1.0
	_fase = 0.0
	actualizar(Vector2.ZERO, 0.0, false)


func _draw() -> void:
	# La posición del personaje coincide con sus pies y con su colisión.
	draw_rect(Rect2(-21, -4, 42, 11), Color("#70495a"))
	draw_rect(Rect2(-15, -7, 30, 17), Color("#70495a"))
	draw_set_transform(Vector2.ZERO, 0, Vector2(_lado, 1))
	var paso := roundi(sin(_fase) * 4.0) if _en_movimiento else 0
	var rebote := -floorf(absf(paso) * 0.5)
	var tinta := Color("#ff817d") if _herido else Color.WHITE
	_dibujar_pieza(_bota, Vector2(-4 + paso, -6 + rebote), tinta.darkened(0.22))
	_dibujar_pieza(_bota, Vector2(-7 - paso, -6), tinta)
	_dibujar_pieza(_cuerpo, Vector2(-11, -14 + rebote), tinta)
	_dibujar_pieza(_brazo, Vector2(paso - 1, -12 + rebote), tinta)
	_dibujar_pieza(_cabeza, Vector2(-8, -24 + rebote), tinta)
	draw_set_transform(Vector2.ZERO)


func _dibujar_pieza(textura: Texture2D, ubicacion: Vector2, tinta: Color) -> void:
	draw_texture_rect(textura, Rect2(ubicacion * PIXEL, textura.get_size() * PIXEL), false, tinta)


func _crear_textura(filas: Array) -> ImageTexture:
	var ancho := 0
	for fila: String in filas:
		ancho = maxi(ancho, fila.length())
	var imagen := Image.create_empty(ancho, filas.size(), false, Image.FORMAT_RGBA8)
	for y in filas.size():
		var fila: String = filas[y]
		for x in fila.length():
			var simbolo := fila[x]
			if PALETA.has(simbolo):
				var color: Color = PALETA[simbolo]
				if uniforme_negro:
					color = COLORES_UNIFORME_NEGRO.get(simbolo, color)
				imagen.set_pixel(x, y, color)
	return ImageTexture.create_from_image(imagen)
