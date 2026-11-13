extends RefCounted

const PALETA := {
	"#": Color("#251d35"), "p": Color("#f8bb9c"), "R": Color("#e47b75"),
	"r": Color("#a95268"), "W": Color("#fff0d6"), "o": Color("#e6ac68"),
	"O": Color("#a87957"), "G": Color("#87a58b"), "g": Color("#536c65"),
	"B": Color("#8dd0d2"), "b": Color("#558d9a"), "Y": Color("#ffe294"),
}

const CORAZON := [
	".##.##..", "#pp#RR#.", "#pRRRR#.", "#RRRRr#.", ".#RRr#..", "..#r#...", "...#....",
]
const MOCHILA := [
	"...##...", "..#OO#..", ".#OOOo#.", "#oOOOoO#", "#ooOooO#", "#OOOOOO#", "#OoOOoO#", ".######.",
]
const PAUSA := [
	"WW.WW", "WW.WW", "WW.WW", "WW.WW", "WW.WW", "WW.WW", "WW.WW",
]
const FLECHA := [
	"...####...", "...#YY#...", "...#YY#...", "####YY####",
	"#YYYYYYYY#", ".#YYYYYY#.", "..#YYYY#..", "...#YY#...", "....##....",
]
const PROVISIONES := [
	["..####..", ".#oooo#.", "########", "#WWRWWW#", "#WRRRWW#", "#WWRWWW#", "#pppppp#", "########"],
	["..###...", "..#Y#...", ".######.", ".#GGGg#.", ".#GYGg#.", ".#YYGg#.", ".#GYGg#.", ".######."],
	[".######.", "#YYOoOO#", "#OOOOOO#", "#OOYOOO#", "#OYYYOO#", "#oOoOoO#", "#OOOOOO#", ".######."],
	["...##...", "..#BB#..", "..#bb#..", ".#WBBb#.", ".#BBYb#.", ".#BBYb#.", ".#bbbb#.", "..####.."],
]


static func crear_icono(filas: Array) -> ImageTexture:
	var imagen := Image.create_empty(filas[0].length(), filas.size(), false, Image.FORMAT_RGBA8)
	for y in filas.size():
		var fila: String = filas[y]
		for x in fila.length():
			var simbolo := fila[x]
			if PALETA.has(simbolo):
				imagen.set_pixel(x, y, PALETA[simbolo])
	return ImageTexture.create_from_image(imagen)
