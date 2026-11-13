extends CharacterBody2D

const ArteJugador = preload("res://scripts/arte_jugador.gd")
const VIDAS_MAXIMAS := 3
const TIEMPO_INVULNERABLE := 0.85

@onready var _arte: ArteJugador = $Arte

var vidas := VIDAS_MAXIMAS
var _invulnerabilidad := 0.0


func reiniciar(origen: Vector2) -> void:
	position = origen
	velocity = Vector2.ZERO
	vidas = VIDAS_MAXIMAS
	_invulnerabilidad = 0.0
	_arte.reiniciar()


func avanzar(delta: float, rapidez: float) -> void:
	_invulnerabilidad = maxf(0.0, _invulnerabilidad - delta)
	var direccion := Input.get_vector(
		"mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo"
	)
	velocity = direccion * rapidez
	move_and_slide()
	var destello := _invulnerabilidad > 0.0 and int(_invulnerabilidad * 18.0) % 2 == 0
	_arte.actualizar(direccion, get_real_velocity().length() * delta, destello)


func caminar_hasta(destino: Vector2, delta: float, rapidez: float) -> bool:
	var anterior := position
	position = position.move_toward(destino, delta * rapidez)
	var paso := position - anterior
	_arte.actualizar(paso.normalized(), paso.length(), false)
	return position == destino


func detener() -> void:
	velocity = Vector2.ZERO
	_arte.actualizar(Vector2.ZERO, 0.0, false)


func perder_todas_las_vidas() -> void:
	vidas = 0


func recibir_impacto() -> bool:
	if _invulnerabilidad > 0.0 or vidas == 0:
		return false
	vidas -= 1
	_invulnerabilidad = TIEMPO_INVULNERABLE
	return true
