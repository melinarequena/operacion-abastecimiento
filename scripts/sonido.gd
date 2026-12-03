extends Node

# Tres canales: música, interfaz y amenazas. Nunca se acumulan explosiones.
const MUSICA = preload("res://assets/sonidos/recorrido.wav")
const CLIC = preload("res://assets/sonidos/clic.wav")
const ALERTA = preload("res://assets/sonidos/alerta.wav")
const EXPLOSION = preload("res://assets/sonidos/explosion.wav")
const ALCANCE_SONIDO := 420.0
const ESPERA_ENTRE_AMENAZAS_MS := 350

var _musica := AudioStreamPlayer.new()
var _interfaz := AudioStreamPlayer.new()
var _amenazas := AudioStreamPlayer.new()
var _ultimo_clic := -1000
var _ultima_amenaza := -1000
var _en_persecucion := false
var _hasta_alarma := 0.0


func _ready() -> void:
	var bucle := MUSICA.duplicate() as AudioStreamWAV
	bucle.loop_mode = AudioStreamWAV.LOOP_FORWARD
	bucle.loop_begin = 0
	bucle.loop_end = roundi(bucle.get_length() * bucle.mix_rate)
	_musica.stream = bucle
	_musica.volume_db = -25.0
	_interfaz.stream = CLIC
	_interfaz.volume_db = -18.0
	for canal in [_musica, _interfaz, _amenazas]:
		add_child(canal)


func clic() -> void:
	var ahora := Time.get_ticks_msec()
	if ahora - _ultimo_clic < 60:
		return
	_ultimo_clic = ahora
	_interfaz.play()


func iniciar_musica() -> void:
	_musica.stream_paused = false
	if not _musica.playing:
		_musica.play()


func pausar_musica() -> void:
	_musica.stream_paused = true
	_amenazas.stop()


func detener_recorrido() -> void:
	_musica.stop()
	_musica.stream_paused = false
	_amenazas.stop()
	_ultima_amenaza = -1000
	_en_persecucion = false
	_hasta_alarma = 0.0


func iniciar_persecucion() -> void:
	_en_persecucion = true
	_hasta_alarma = 0.0
	# La primera alarma tiene prioridad sobre el efecto anterior.
	_ultima_amenaza = -1000


func avanzar(delta: float) -> void:
	if not _en_persecucion:
		return
	_hasta_alarma -= delta
	if _hasta_alarma <= 0.0:
		_efecto_cercano(ALERTA, 0.0, -12.0, 0.82)
		_hasta_alarma = 1.8


func explosion(centro: Vector2, jugador: Vector2) -> void:
	_efecto_cercano(EXPLOSION, centro.distance_to(jugador), -10.0)


func alerta(centro: Vector2, jugador: Vector2) -> void:
	_efecto_cercano(ALERTA, centro.distance_to(jugador), -15.0)


func _efecto_cercano(efecto: AudioStream, distancia: float, volumen: float, tono: float = 1.0) -> void:
	var ahora := Time.get_ticks_msec()
	if distancia >= ALCANCE_SONIDO or ahora - _ultima_amenaza < ESPERA_ENTRE_AMENAZAS_MS:
		return
	_ultima_amenaza = ahora
	_amenazas.stream = efecto
	_amenazas.pitch_scale = tono
	_amenazas.volume_db = lerpf(volumen, -34.0, distancia / ALCANCE_SONIDO)
	_amenazas.play()
