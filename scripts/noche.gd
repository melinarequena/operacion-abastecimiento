extends Node2D

const Mapa = preload("res://scripts/mapa.gd")
const DURACION_TRANSICION := 2.0
const ESTRELLAS := Color("#c3d6ff")
const LUNA := Color("#f4e6bc")

@onready var _luz_del_mapa: ShaderMaterial = get_parent().material

var intensidad := 0.0


func reiniciar() -> void:
	_aplicar_intensidad(0.0)


func avanzar(delta: float, progreso: float) -> void:
	if intensidad == 1.0 or (intensidad == 0.0 and progreso < 0.5):
		return
	# Una vez que empieza a oscurecer, retroceder no detiene la transición.
	_aplicar_intensidad(move_toward(intensidad, 1.0, delta / DURACION_TRANSICION))


func _aplicar_intensidad(valor: float) -> void:
	intensidad = valor
	_luz_del_mapa.set_shader_parameter("noche", intensidad)
	modulate.a = intensidad


func _draw() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 236
	for indice in 122:
		var punto := Vector2(azar.randi_range(4, int(Mapa.ANCHO / 4) - 4) * 4,
			azar.randi_range(-21, -12) * 4)
		var tamano := 4.0 if indice % 7 == 0 else 2.0
		var color := Color(ESTRELLAS, 0.9 if tamano == 4.0 else 0.58)
		draw_rect(Rect2(punto, Vector2(tamano, tamano)), color)
	_dibujar_luna(Vector2(2112, -62))


func _dibujar_luna(centro: Vector2) -> void:
	# Franjas de cuatro píxeles para conservar el contorno escalonado.
	for fila in range(-4, 5):
		var y := float(fila * 4)
		var ancho := snappedf(sqrt(324.0 - y * y), 4.0)
		draw_rect(Rect2(centro + Vector2(-ancho, y), Vector2(ancho * 2, 4)), LUNA)
	draw_rect(Rect2(centro + Vector2(-8, -4), Vector2(4, 4)), Color("#d9cba7"))
	draw_rect(Rect2(centro + Vector2(4, 4), Vector2(8, 4)), Color("#d9cba7"))
