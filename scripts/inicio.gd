extends "res://scripts/estilo_interfaz.gd"

const ESCENA_MISION := "res://escenas/mision.tscn"
const DURACION_CARRERA := 1.0
const ArteJugador = preload("res://scripts/arte_jugador.gd")
const ArteFusil = preload("res://scripts/arte_fusil.gd")

@onready var _soldado: ArteJugador = $Soldado
@onready var _fusil: ArteFusil = $Soldado/Fusil
@onready var _sonido: AudioStreamPlayer = $SonidoDisparo

var _comenzar: Button


func _ready() -> void:
	var titulo := _etiqueta(
		self, Rect2(60, 157, 1160, 96), "OPERACIÓN ABASTECIMIENTO", 76, TEXTO
	)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_color_override("font_shadow_color", Color("#874e68"))
	titulo.add_theme_constant_override("shadow_offset_y", 5)

	_comenzar = _boton(self, Rect2(491, 489, 298, 66), true)
	_comenzar.name = "ComenzarPartida"
	_comenzar.text = "Comenzar partida"
	_comenzar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_comenzar.pressed.connect(_comenzar_partida)
	_comenzar.grab_focus()

	var pie := _etiqueta(
		self, Rect2(32, 734, 1216, 38),
		"Facultad de Ingeniería del Ejército - Ingeniería de Software Avanzado · Examen final",
		20, SECUNDARIO
	)
	pie.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _comenzar_partida() -> void:
	if _comenzar.disabled:
		return
	_comenzar.disabled = true
	_fusil.mostrar_pose(true)

	var animacion := create_tween()
	animacion.tween_interval(0.20)
	animacion.tween_callback(_disparar_al_aire)
	animacion.tween_interval(0.11)
	animacion.tween_callback(_fusil.mostrar_pose.bind(true, false))
	animacion.tween_interval(0.12)
	animacion.tween_callback(_fusil.mostrar_pose.bind(false, false))
	animacion.tween_method(_correr, _soldado.position.x, 1400.0, DURACION_CARRERA)
	animacion.tween_callback(_abrir_mision)


func _disparar_al_aire() -> void:
	_fusil.mostrar_pose(true, true)
	_sonido.play()


func _correr(x: float) -> void:
	var distancia := x - _soldado.position.x
	_soldado.position.x = x
	# Los pasos usan la distancia en la escala original del sprite.
	_soldado.actualizar(Vector2.RIGHT, distancia / _soldado.scale.x, false)


func _abrir_mision() -> void:
	get_tree().change_scene_to_file(ESCENA_MISION)
