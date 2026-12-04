extends Control

const Inventario = preload("res://scripts/inventario.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Jugador = preload("res://scripts/jugador.gd")
const Peligros = preload("res://scripts/peligros.gd")
const Interfaz = preload("res://scripts/interfaz.gd")
const Deposito = preload("res://scripts/deposito.gd")
const Noche = preload("res://scripts/noche.gd")
const Drones = preload("res://scripts/drones.gd")
const Guardia = preload("res://scripts/guardia.gd")

const INICIO_CAMINATA := Vector2(39, 319)
const VELOCIDAD_CAMINATA := 93.0
const SEGUNDOS_CUENTA := 3.0

enum Estado {
	LLEGADA, ENTRADA, DEPOSITO, CUENTA_REGRESIVA, RECORRIDO,
	PAUSA, ENTREGA_PARCIAL, VICTORIA, RESULTADO,
}
enum Tramo { PRIMERA_ENTREGA = 1, REGRESO, ENTREGA_FINAL }

@onready var _interfaz: Interfaz = $Interfaz
@onready var _deposito: Deposito = $Deposito
@onready var _jugador: Jugador = %Jugador
@onready var _peligros: Peligros = %Peligros
@onready var _camara: Camera2D = %Camara
@onready var _noche: Noche = %Noche
@onready var _drones: Drones = %Drones
@onready var _patrulla: Guardia = %PatrullaTerrestre
@onready var _sonido: Node = get_node("/root/Sonido")

var _inventario: Inventario
var _estado := Estado.LLEGADA
var _tramo := Tramo.PRIMERA_ENTREGA
var _segundos := 0.0
var _inicio_tramo := 0.0
var _rapidez := 0.0
var _cuenta_restante := 0.0


func _ready() -> void:
	_camara.limit_right = int(Mapa.ANCHO)
	_interfaz.entrada_pulsada.connect(_entrar_base)
	_interfaz.accion_pulsada.connect(_accion_principal)
	_interfaz.menu_solicitado.connect(_volver_al_menu)
	_deposito.unidad_cambiada.connect(_cambiar_provision)
	_deposito.mision_solicitada.connect(_comenzar_mision)
	_peligros.impacto.connect(_aplicar_impacto)
	_drones.deteccion.connect(_detectar_dron)
	_patrulla.deteccion.connect(_interfaz.mostrar_persecucion)
	_patrulla.deteccion.connect(_sonido.iniciar_persecucion)
	_preparar_mision()


func _physics_process(delta: float) -> void:
	match _estado:
		Estado.LLEGADA:
			if _jugador.caminar_hasta(Mapa.SALIDA, delta, VELOCIDAD_CAMINATA):
				_jugador.detener()
				_estado = Estado.ENTRADA
				_actualizar_entrada()
		Estado.ENTRADA:
			_jugador.avanzar(delta, _inventario.velocidad())
			_actualizar_entrada()
		Estado.CUENTA_REGRESIVA:
			_avanzar_cuenta(delta)
		Estado.RECORRIDO:
			_avanzar_recorrido(delta)


func _avanzar_recorrido(delta: float) -> void:
	_segundos += delta
	if _segundos - _inicio_tramo >= 0.75:
		_interfaz.ocultar_cuenta()
	_jugador.avanzar(delta, _rapidez)
	var de_regreso := _tramo == Tramo.REGRESO
	var entrega_final := _tramo == Tramo.ENTREGA_FINAL
	if de_regreso or entrega_final:
		_drones.avanzar(delta, _jugador.position)
	_peligros.avanzar(delta, _jugador.position, true, _jugador.get_real_velocity())
	var capturado := false
	if entrega_final and _jugador.vidas > 0:
		capturado = _patrulla.avanzar(delta, _jugador.position)
		if capturado:
			_jugador.perder_todas_las_vidas()
	_sonido.avanzar(delta)
	var progreso := clampf(inverse_lerp(Mapa.SALIDA.x, Mapa.ENTREGA.x, _jugador.position.x), 0, 1)
	_noche.avanzar(delta, progreso)
	_interfaz.actualizar_recorrido(_jugador.vidas, 1.0 - progreso if de_regreso else progreso)

	if _jugador.vidas == 0:
		_terminar_mision(false, capturado)
		return

	_actualizar_entrada()


func _input(evento: InputEvent) -> void:
	if (_estado == Estado.ENTRADA or _estado == Estado.RECORRIDO) and evento.is_action_pressed("entrar_base"):
		_entrar_base()
		get_viewport().set_input_as_handled()
		return
	if not evento.is_action_pressed("ui_cancel"):
		return
	if _estado == Estado.RECORRIDO or _estado == Estado.PAUSA:
		_accion_principal()
		get_viewport().set_input_as_handled()


func _preparar_mision() -> void:
	_sonido.detener_recorrido()
	_estado = Estado.LLEGADA
	_tramo = Tramo.PRIMERA_ENTREGA
	_inventario = Inventario.new()
	_segundos = 0.0
	_jugador.reiniciar(INICIO_CAMINATA)
	_peligros.reiniciar()
	_noche.reiniciar()
	_drones.reiniciar(false)
	_patrulla.reiniciar(false)
	_camara.force_update_scroll()
	_deposito.hide()
	_interfaz.mostrar_llegada(_inventario)
	_mostrar_objetivo()


func _entrar_base() -> void:
	if _estado != Estado.ENTRADA and _estado != Estado.RECORRIDO:
		return
	if not _esta_en_base_destino():
		return
	_sonido.clic()
	_jugador.detener()
	_interfaz.ocultar_entrada()
	if _estado == Estado.RECORRIDO:
		_llegar_a_base()
	else:
		_abrir_deposito()


func _base_destino() -> Vector2:
	if _estado == Estado.ENTRADA or _tramo == Tramo.REGRESO:
		return Mapa.SALIDA
	return Mapa.ENTREGA


func _esta_en_base_destino() -> bool:
	return _jugador.position.distance_to(_base_destino()) <= Mapa.RADIO_ENTREGA


func _actualizar_entrada() -> void:
	if _esta_en_base_destino():
		var posicion_en_mapa := _jugador.get_canvas_transform() * _base_destino()
		_interfaz.mostrar_entrada(posicion_en_mapa, _estado == Estado.RECORRIDO)
	else:
		_interfaz.ocultar_entrada()


func _abrir_deposito() -> void:
	_estado = Estado.DEPOSITO
	_interfaz.hide()
	_deposito.abrir(_inventario, _tramo == Tramo.ENTREGA_FINAL)


func _cambiar_provision(indice: int, unidad: int, guardar: bool) -> void:
	if _estado != Estado.DEPOSITO:
		return
	var cambio_aceptado := _inventario.cambiar_unidad(indice, unidad, guardar)
	if cambio_aceptado:
		_sonido.clic()
	_deposito.actualizar(_inventario)
	if not cambio_aceptado:
		_deposito.mostrar_limite()


func _comenzar_mision() -> void:
	if _estado != Estado.DEPOSITO or not _inventario.cumple_pedido(_tramo == Tramo.ENTREGA_FINAL):
		return
	_deposito.hide()
	_interfaz.show()
	_preparar_salida()


func _preparar_salida() -> void:
	_estado = Estado.CUENTA_REGRESIVA
	_rapidez = _inventario.velocidad()
	_cuenta_restante = SEGUNDOS_CUENTA
	_inicio_tramo = _segundos
	_peligros.reiniciar(_tramo)
	_drones.reiniciar(_tramo != Tramo.PRIMERA_ENTREGA, _tramo == Tramo.ENTREGA_FINAL)
	_patrulla.reiniciar(_tramo == Tramo.ENTREGA_FINAL)
	_interfaz.mostrar_cuenta(ceili(SEGUNDOS_CUENTA), _inventario)


func _avanzar_cuenta(delta: float) -> void:
	_cuenta_restante -= delta
	if _cuenta_restante <= 0.0001:
		_continuar_mision()
		_interfaz.actualizar_cuenta(0)
	else:
		_interfaz.actualizar_cuenta(ceili(_cuenta_restante - 0.0001))


func _accion_principal() -> void:
	match _estado:
		Estado.RECORRIDO:
			_estado = Estado.PAUSA
			_sonido.pausar_musica()
			_jugador.detener()
			_interfaz.mostrar_pausa()
		Estado.PAUSA:
			_continuar_mision()
		Estado.ENTREGA_PARCIAL:
			_mostrar_objetivo()
			_preparar_salida()
		Estado.VICTORIA:
			_mostrar_resultado(true, false)
		Estado.RESULTADO:
			_preparar_mision()


func _continuar_mision() -> void:
	_estado = Estado.RECORRIDO
	_sonido.iniciar_musica()
	_interfaz.mostrar_recorrido()


func _volver_al_menu() -> void:
	if _estado != Estado.VICTORIA and _estado != Estado.RESULTADO:
		return
	_sonido.detener_recorrido()
	get_tree().change_scene_to_file("res://escenas/inicio.tscn")


func _aplicar_impacto(centro: Vector2, radio: float) -> void:
	_sonido.explosion(centro, _jugador.position)
	if _jugador.position.distance_squared_to(centro) <= radio * radio:
		_jugador.recibir_impacto()


func _detectar_dron(centro: Vector2) -> void:
	_peligros.lanzar_superbomba(centro, _jugador.get_real_velocity())
	_sonido.alerta(centro, _jugador.position)


func _llegar_a_base() -> void:
	_sonido.detener_recorrido()
	_jugador.detener()
	_peligros.reiniciar()
	match _tramo:
		Tramo.PRIMERA_ENTREGA:
			_inventario.entregar_mochila()
			_tramo = Tramo.REGRESO
			_estado = Estado.ENTREGA_PARCIAL
			_interfaz.actualizar_mochila(_inventario)
			_interfaz.actualizar_recorrido(_jugador.vidas, 1.0)
			_interfaz.mostrar_entrega_parcial()
		Tramo.REGRESO:
			_drones.reiniciar(false)
			_tramo = Tramo.ENTREGA_FINAL
			_mostrar_objetivo()
			_interfaz.actualizar_recorrido(_jugador.vidas, 0.0)
			_abrir_deposito()
		Tramo.ENTREGA_FINAL:
			_inventario.entregar_mochila()
			_interfaz.actualizar_mochila(_inventario)
			_terminar_mision(true)


func _mostrar_objetivo() -> void:
	match _tramo:
		Tramo.PRIMERA_ENTREGA:
			_interfaz.mostrar_objetivo(_tramo, "Llevá el botiquín y la batería de radio a la Base B.")
		Tramo.REGRESO:
			_interfaz.mostrar_objetivo(
				_tramo, "Volvé a la Base A. Esquivá bombas y drones.", true
			)
		Tramo.ENTREGA_FINAL:
			_interfaz.mostrar_objetivo(
				_tramo, "Completá la entrega en la Base B. Evitá los haces verdes y la linterna blanca."
			)


func _terminar_mision(victoria: bool, capturado: bool = false) -> void:
	_sonido.reproducir_resultado(victoria)
	_jugador.detener()
	if victoria:
		_estado = Estado.VICTORIA
		_interfaz.actualizar_recorrido(_jugador.vidas, 1.0)
		_interfaz.mostrar_victoria()
	else:
		_mostrar_resultado(false, capturado)


func _mostrar_resultado(victoria: bool, capturado: bool) -> void:
	_estado = Estado.RESULTADO
	_interfaz.mostrar_resultado(victoria, _inventario, _segundos, _jugador.vidas, capturado)
