extends SceneTree

const Mapa = preload("res://scripts/mapa.gd")
const Mision = preload("res://scripts/mision.gd")

var _fallos := 0
var _mision: Control
var _interfaz: Control
var _deposito: Control
var _jugador: CharacterBody2D


func _initialize() -> void:
	_ejecutar_pruebas.call_deferred()


func _ejecutar_pruebas() -> void:
	var escena_inicial: String = ProjectSettings.get_setting("application/run/main_scene")
	if change_scene_to_file(escena_inicial) != OK:
		push_error("El juego no pudo abrir la pantalla de inicio")
		quit(1)
		return
	await process_frame
	await process_frame
	var comenzar := current_scene.get_node_or_null("ComenzarPartida") as Button
	if comenzar == null:
		push_error("La pantalla de inicio necesita el botón Comenzar partida")
		quit(1)
		return
	var soldado := current_scene.get_node("Soldado") as Node2D
	var posicion_inicial := soldado.position
	comenzar.pressed.emit()
	_comprobar(comenzar.disabled, "El botón se bloquea durante la animación de inicio")
	await create_timer(0.75).timeout
	_comprobar(soldado.position.x > posicion_inicial.x, "El soldado corre antes de abrir la misión")
	await create_timer(0.85).timeout
	_mision = current_scene
	if _mision == null or _mision.scene_file_path != "res://escenas/mision.tscn":
		push_error("Comenzar partida no abrió la misión")
		quit(1)
		return
	_interfaz = _mision.get_node("Interfaz")
	_deposito = _mision.get_node("Deposito")
	_jugador = _mision.get_node("%Jugador")

	_probar_sonidos_cercanos()
	_comprobar_teclas()
	await _entrar_al_deposito()
	_comprobar(_deposito._estante.size() == 8, "El depósito ofrece dos unidades de cada provisión")
	_comprobar(_deposito._comenzar.disabled, "La misión pide las dos provisiones obligatorias")
	_clic(_deposito._estante[0])
	_comprobar_carga(4, 255.0)
	_clic(_deposito._estante[0], true)
	_comprobar_carga(4, 255.0)
	_comprobar(_deposito._comenzar.disabled, "Un botiquín solo no habilita la salida")
	_clic(_deposito._estante[2])
	_comprobar_carga(7, 210.0)
	_comprobar(not _deposito._estante[0].get_child(0).visible,
		"La unidad guardada desaparece del estante")
	_comprobar(_deposito._mochila[0].get_child(0).visible,
		"La unidad guardada aparece en la mochila")
	_clic(_deposito._estante[4])
	_clic(_deposito._estante[6])
	_comprobar_carga(9, 180.0)
	_comprobar(_deposito._estante[6].get_child(0).visible, "La carga rechazada queda en el estante")
	_comprobar(_deposito._mensaje.text.contains("10 kg"), "La interfaz explica el límite")

	_clic(_deposito._mochila[4])
	_comprobar_carga(9, 180.0)
	_clic(_deposito._mochila[4], true)
	_clic(_deposito._estante[3])
	_comprobar_carga(10, 165.0)
	_comprobar(_mision._inventario.cantidad(1) == 2, "Se pueden guardar las dos baterías")
	_clic(_deposito._mochila[3], true)
	_clic(_deposito._estante[7])
	_comprobar_carga(10, 165.0)
	await _iniciar()
	await _probar_pausa()
	await _primera_entrega(100)
	await _volver_a_base_a()
	_clic(_deposito._estante[4])
	_comprobar(not _deposito._comenzar.disabled, "Solo faltaban las raciones")
	await _iniciar()
	await _ultima_entrega(120)

	_interfaz._accion.pressed.emit()
	_comprobar(_jugador.vidas == 3 and _jugador.position == Mision.INICIO_CAMINATA,
		"El reinicio recupera la posición y las vidas")
	_comprobar(_mision._noche.intensidad == 0.0, "El reinicio recupera el atardecer")
	await _entrar_al_deposito()
	_comprobar(_mision._inventario.puntaje_entregado() == 0, "El reinicio recupera las existencias")
	_clic(_deposito._estante[0])
	_clic(_deposito._estante[2])
	_comprobar_carga(7, 210.0)
	await _iniciar()
	await _primera_entrega(70)
	await _volver_a_base_a()
	_clic(_deposito._estante[4])
	_comprobar(_deposito._comenzar.disabled, "También falta llevar agua")
	_clic(_deposito._estante[6])
	_clic(_deposito._estante[1])
	_comprobar_carga(9, 180.0)
	await _iniciar()
	await _ultima_entrega(160)

	_interfaz._accion.pressed.emit()
	_comprobar(not _mision._patrulla.visible, "La patrulla terrestre se oculta al reiniciar")
	await _entrar_al_deposito()
	_clic(_deposito._estante[0])
	_clic(_deposito._estante[2])
	await _iniciar()
	await _primera_entrega(70)
	await _volver_a_base_a()
	_clic(_deposito._estante[4])
	_clic(_deposito._estante[6])
	await _iniciar()
	await _probar_captura()

	_interfaz._accion.pressed.emit()
	await _entrar_al_deposito()
	_clic(_deposito._estante[0])
	_clic(_deposito._estante[2])
	await _iniciar()
	await _mover("mover_derecha", 60)
	# Si el jugador se queda en la zona marcada, la misión tiene que terminar.
	await _esperar_pasos(1050)
	_comprobar(_jugador.vidas == 0, "Los impactos consumen las tres vidas")
	_comprobar(root.get_node("Sonido")._musica.stream == root.get_node("Sonido").DERROTA,
		"La derrota por impactos selecciona la melodía de fracaso")
	_comprobar(_interfaz._titulo_resultado.text == "Misión fallida", "La derrota muestra el resultado")
	_comprobar(_interfaz._puntos_resultado.text == "0", "Una entrega fallida no suma puntos")
	_comprobar(_interfaz._vidas_resultado.text == "0 de 3", "La derrota muestra las vidas restantes")
	_comprobar(_interfaz._menu.visible, "También se puede volver al menú tras perder")
	_interfaz._menu.pressed.emit()
	await process_frame
	await process_frame
	_comprobar(current_scene.scene_file_path == escena_inicial, "Volver al menú abre la pantalla de inicio")
	_comprobar(not root.get_node("Sonido")._musica.playing, "El menú queda sin música de recorrido")
	_comprobar(not current_scene.get_node("ComenzarPartida").disabled, "El menú permite empezar otra partida")

	print("Pruebas de misión finalizadas. Fallos: %d" % _fallos)
	quit(1 if _fallos > 0 else 0)


func _entrar_al_deposito() -> void:
	_comprobar(not _interfaz._entrada.visible, "La flecha espera a que llegue el militar")
	await _esperar_pasos(105)
	_comprobar(_jugador.position == Mapa.SALIDA, "El militar llega caminando sin tocar el teclado")
	_comprobar(_interfaz._flecha.visible, "La flecha indica la Base A al terminar la caminata")
	var segundos: float = _mision._segundos
	await _mover("mover_derecha", 12)
	_comprobar(_jugador.position.distance_to(Mapa.SALIDA) > Mapa.RADIO_ENTREGA,
		"Se puede caminar fuera del círculo antes de abrir el depósito")
	await _pulsar_entrada()
	_comprobar(_mision._estado == Mision.Estado.ENTRADA and not _deposito.visible,
		"La tecla E no abre la Base A desde fuera del círculo")
	_comprobar(not _interfaz._entrada.visible, "El aviso de entrada se oculta fuera del círculo")
	_interfaz._entrada.pressed.emit()
	_comprobar(not _deposito.visible, "El clic tampoco permite entrar desde fuera del círculo")
	_comprobar(_mision._segundos == segundos, "Caminar antes de la misión no inicia el cronómetro")
	_jugador.position = Mapa.SALIDA + Vector2(Mapa.RADIO_ENTREGA, 0)
	await _esperar_pasos(2)
	_comprobar(_interfaz._entrada.visible and _interfaz._entrada.text.contains("E"),
		"Dentro del círculo aparece el aviso para entrar con E")
	await _pulsar_entrada()
	_comprobar(_deposito.visible and not _interfaz.visible, "La tecla E abre el depósito desde el círculo")


func _pulsar_entrada() -> void:
	var tecla := InputEventKey.new()
	tecla.physical_keycode = KEY_E
	tecla.pressed = true
	Input.parse_input_event(tecla)
	var soltar := InputEventKey.new()
	soltar.physical_keycode = KEY_E
	Input.parse_input_event(soltar)
	await _esperar_pasos(2)


func _entrar_en_destino(destino: Vector2) -> void:
	await _pulsar_entrada()
	_comprobar(_mision._estado == Mision.Estado.RECORRIDO,
		"La tecla E fuera del círculo no completa el recorrido")
	Input.action_press("mover_abajo")
	for paso in 180:
		await physics_frame
		if _jugador.position.distance_to(destino) <= Mapa.RADIO_ENTREGA:
			break
	Input.action_release("mover_abajo")
	await _esperar_pasos(2)
	_comprobar(_mision._estado == Mision.Estado.RECORRIDO,
		"Entrar al círculo no carga ni entrega provisiones automáticamente")
	_comprobar(_interfaz._entrada.visible, "La base de destino muestra el aviso de entrada")
	await _pulsar_entrada()


func _clic(control: Control, doble: bool = false) -> void:
	var evento := InputEventMouseButton.new()
	evento.button_index = MOUSE_BUTTON_LEFT
	evento.pressed = true
	evento.double_click = doble
	control.gui_input.emit(evento)


func _iniciar() -> void:
	var segundos: float = _mision._segundos
	var origen := _jugador.position
	_comprobar(not _deposito._comenzar.disabled, "El pedido completo habilita la salida")
	_deposito._comenzar.pressed.emit()
	_comprobar(not _deposito.visible and _interfaz.visible, "Comenzar devuelve al mapa")
	_comprobar(_interfaz._cuenta.text == "3", "La cuenta empieza en tres")
	_comprobar(not root.get_node("Sonido")._musica.playing, "La música espera la señal de salida")
	_comprobar(not _interfaz._pausa.visible, "La cuenta regresiva oculta el botón de pausa")
	await _pulsar_entrada()
	_comprobar(_mision._estado == Mision.Estado.CUENTA_REGRESIVA,
		"La tecla E no vuelve a abrir el depósito durante la cuenta regresiva")
	await _mover("mover_derecha", 64)
	_comprobar(_interfaz._cuenta.text == "2", "La cuenta pasa por dos")
	await _mover("mover_derecha", 60)
	_comprobar(_interfaz._cuenta.text == "1", "La cuenta pasa por uno")
	_comprobar(_jugador.position == origen, "El jugador espera quieto hasta la señal")
	_comprobar(_mision._segundos == segundos, "El cronómetro espera hasta la señal")
	await _esperar_pasos(63)
	_comprobar(_interfaz._cuenta.text == "¡CORRÉ!", "La cuenta termina con la señal de salida")
	_comprobar(_mision._estado == Mision.Estado.RECORRIDO, "La señal habilita el movimiento")
	_comprobar(root.get_node("Sonido")._musica.playing, "La música acompaña el recorrido")
	_comprobar(root.get_node("Sonido")._musica.stream == root.get_node("Sonido")._bucle_recorrido,
		"Una partida nueva recupera la música de acción después del resultado")


func _comprobar_teclas() -> void:
	var controles := [
		["mover_izquierda", KEY_A, KEY_LEFT],
		["mover_derecha", KEY_D, KEY_RIGHT],
		["mover_arriba", KEY_W, KEY_UP],
		["mover_abajo", KEY_S, KEY_DOWN],
	]
	for control in controles:
		var letra := InputEventKey.new()
		letra.physical_keycode = control[1]
		var flecha := InputEventKey.new()
		flecha.keycode = control[2]
		_comprobar(InputMap.action_has_event(control[0], letra), "WASD para " + control[0])
		_comprobar(InputMap.action_has_event(control[0], flecha), "Flecha para " + control[0])
	var entrada := InputEventKey.new()
	entrada.physical_keycode = KEY_E
	_comprobar(InputMap.action_has_event("entrar_base", entrada), "E para entrar a las bases")


func _probar_pausa() -> void:
	_interfaz._pausa.pressed.emit()
	_comprobar(root.get_node("Sonido")._musica.stream_paused, "La pausa también pausa la música")
	_comprobar(not _interfaz._estadisticas.visible, "La pausa oculta las estadísticas")
	var posicion_inicial := _jugador.position
	var tiempo_inicial: float = _mision._segundos
	await _mover("mover_derecha", 25)
	_comprobar(_jugador.position == posicion_inicial, "En pausa se detiene el movimiento")
	_comprobar(_mision._segundos == tiempo_inicial, "En pausa se detiene el cronómetro")
	_interfaz._accion.pressed.emit()
	_comprobar(not root.get_node("Sonido")._musica.stream_paused, "Continuar reanuda la música")
	_comprobar(not _interfaz._tarjeta_resultado.visible, "Al continuar se oculta la tarjeta de pausa")


func _primera_entrega(puntos_esperados: int) -> void:
	# Cruzamos por arriba frenando ante las bombas y bajamos al círculo de la Base B.
	await _mover("mover_arriba", 90)
	var mitad := (Mapa.SALIDA.x + Mapa.ENTREGA.x) / 2.0
	await _mover("mover_derecha", 900, mitad - 12.0)
	_comprobar(_mision._noche.intensidad == 0.0, "Antes de la mitad todavía hay luz")
	await _mover("mover_derecha", 120, mitad + 12.0)
	_comprobar(_mision._noche.intensidad > 0.0 and _mision._noche.intensidad < 1.0,
		"En la mitad del recorrido empieza a oscurecer")
	await _mover("mover_derecha", 1600, Mapa.ENTREGA.x)
	_comprobar(is_equal_approx(_mision._noche.intensidad, 1.0), "La segunda mitad termina de noche")
	await _entrar_en_destino(Mapa.ENTREGA)
	_comprobar(_mision._estado == Mision.Estado.ENTREGA_PARCIAL, "La primera entrega permite regresar")
	_comprobar(not _interfaz._menu.visible, "Una entrega parcial conserva su acción de regreso")
	_comprobar(not root.get_node("Sonido")._musica.playing, "La música se detiene al entrar a una base")
	_comprobar(_mision._inventario.peso_total() == 0, "La primera entrega vacía la mochila")
	_comprobar(_mision._inventario.puntaje_entregado() == puntos_esperados, "Se registra la primera entrega")


func _volver_a_base_a() -> void:
	_interfaz._accion.pressed.emit()
	await _esperar_pasos(185)
	_comprobar(_mision._drones.visible and _mision._tramo == Mision.Tramo.REGRESO,
		"Los drones aparecen durante el regreso")
	_comprobar(is_equal_approx(_mision._noche.intensidad, 1.0), "El regreso es de noche")
	await _pulsar_entrada()
	_comprobar(_mision._estado == Mision.Estado.RECORRIDO,
		"Durante el regreso, E dentro de la Base B no saltea la vuelta a la Base A")
	_probar_deteccion()
	_probar_bombas_en_regreso()
	await _mover("mover_arriba", 90)
	await _mover("mover_izquierda", 950, Mapa.SALIDA.x)
	await _entrar_en_destino(Mapa.SALIDA)
	_comprobar(_mision._estado == Mision.Estado.DEPOSITO and _deposito.visible,
		"Una pulsación de E dentro de la Base A abre el depósito al regresar")
	_comprobar(not _deposito._estante[0].get_child(0).visible, "Un ítem entregado ya no está en el depósito")
	_comprobar(_deposito._estante[1].get_child(0).visible, "La otra unidad sigue en el depósito")


func _probar_bombas_en_regreso() -> void:
	var posicion_original := _jugador.position
	var peligros: Node2D = _mision._peligros
	# Dentro del mapa deben caer bombas aunque ningún dron detecte al jugador.
	_jugador.position = Vector2(Mapa.ENTREGA.x - 220, 31)
	peligros.reiniciar(_mision._tramo)
	_mision._avanzar_recorrido(0.36)
	var hay_bombas := false
	for aviso: Dictionary in peligros._avisos:
		if aviso.radio == peligros.RADIO and aviso.color == peligros.COLOR_AVISO:
			hay_bombas = true
	_comprobar(hay_bombas, "Durante el regreso caen bombas sin depender de la detección de un dron")
	_comprobar(_mision._drones.visible, "Los drones siguen activos junto a las bombas del regreso")
	_jugador.position = posicion_original
	peligros.reiniciar(_mision._tramo)
	_mision._camara.force_update_scroll()


func _probar_sonidos_cercanos() -> void:
	var sonido := root.get_node("Sonido")
	sonido.detener_recorrido()
	sonido.iniciar_persecucion()
	sonido.avanzar(0.0)
	_comprobar(sonido._amenazas.playing and sonido._amenazas.pitch_scale < 1.0,
		"La persecución inicia una alarma de peligro con tono propio")
	sonido.detener_recorrido()
	_comprobar(not sonido._en_persecucion, "Terminar el recorrido cancela la alarma intermitente")
	sonido.explosion(Vector2(800, 0), Vector2.ZERO)
	_comprobar(not sonido._amenazas.playing, "Las explosiones lejanas no generan ruido")
	sonido.explosion(Vector2(40, 0), Vector2.ZERO)
	_comprobar(sonido._amenazas.playing, "Una explosión cercana tiene sonido")
	sonido.alerta(Vector2.ZERO, Vector2.ZERO)
	_comprobar(sonido._amenazas.stream == sonido.EXPLOSION,
		"Las amenazas simultáneas respetan la espera para no saturar el audio")
	sonido.detener_recorrido()


func _probar_deteccion() -> void:
	# Hacemos pasar el punto de prueba por el área verde sin mover al jugador real.
	var drones: Node2D = _mision._drones
	var peligros: Node2D = _mision._peligros
	var centro: Vector2 = drones._centro_haz(0)
	drones.avanzar(0.0, centro)
	_comprobar(peligros._avisos.size() == 1, "El haz verde dispara una sola alerta de superbomba")
	if not peligros._avisos.is_empty():
		_comprobar(peligros._avisos[0].radio == peligros.RADIO_SUPERBOMBA, "La superbomba tiene un área mayor")
		drones.avanzar(0.0, centro)
		_comprobar(peligros._avisos.size() == 1, "La detección repetida respeta la espera del dron")
		var impactos: Array[Vector2] = []
		var registrar_impacto := func(posicion: Vector2, _radio: float) -> void:
			impactos.append(posicion)
		peligros.impacto.connect(registrar_impacto)
		peligros.avanzar(0.99, _jugador.position, false)
		_comprobar(impactos.is_empty(), "La superbomba permite esquivar durante el aviso de 1 segundo")
		peligros.avanzar(0.02, _jugador.position, false)
		_comprobar(impactos == [centro], "La superbomba impacta al segundo donde ocurrió la detección")
		peligros.impacto.disconnect(registrar_impacto)


func _ultima_entrega(puntos_esperados: int) -> void:
	_comprobar(_mision._drones.visible and _mision._patrulla.visible,
		"La última entrega tiene drones y patrulla terrestre")
	await _mover("mover_arriba", 90)
	await _mover("mover_derecha", 1600, Mapa.ENTREGA.x)
	await _entrar_en_destino(Mapa.ENTREGA)
	_comprobar(_mision._estado == Mision.Estado.VICTORIA, "La última entrega abre el cartel de victoria")
	var sonido := root.get_node("Sonido")
	_comprobar(sonido._musica.playing and sonido._musica.stream == sonido.VICTORIA,
		"Ganar reproduce la melodía de victoria")
	_comprobar(sonido._musica.stream.loop_mode == AudioStreamWAV.LOOP_DISABLED,
		"La melodía de victoria se reproduce una sola vez")
	var reproduccion: AudioStreamPlayback = sonido._musica.get_stream_playback()
	_comprobar(_interfaz._titulo_resultado.text == "¡HAS GANADO!", "Se muestra el título de victoria")
	_comprobar(_interfaz._titulo_resultado.get_theme_font_size("font_size") >= 64,
		"La victoria final tiene un título más grande que las entregas parciales")
	_comprobar(_interfaz._menu.visible, "La victoria permite volver al menú")
	_comprobar(_interfaz._aviso_resultado.visible and _interfaz._aviso_resultado.text.ends_with("base B"),
		"La victoria muestra el mensaje de entrega")
	_comprobar(not _interfaz._lista_mochila.visible and not _interfaz._estadisticas.visible,
		"Las estadísticas esperan el clic del jugador")
	_comprobar(_interfaz._accion.text == "Ver estadísticas", "La victoria ofrece abrir las estadísticas")
	_interfaz._accion.pressed.emit()
	_comprobar(_interfaz._lista_mochila.visible and _interfaz._estadisticas.visible,
		"El botón abre el resumen de la partida")
	_comprobar(sonido._musica.get_stream_playback() == reproduccion,
		"Abrir las estadísticas no reinicia la melodía de victoria")
	_comprobar(_interfaz._titulo_resultado.text == "¡HAS GANADO!",
		"El recorrido termina en una entrega de %d puntos" % puntos_esperados)
	_comprobar(_interfaz._puntos_resultado.text == str(puntos_esperados),
		"El resultado refleja las provisiones entregadas")
	_comprobar(_interfaz._vidas_resultado.text == "%d de 3" % _jugador.vidas,
		"El resultado muestra las vidas restantes")
	_comprobar(_interfaz._tiempo_resultado.text == "%.1f s" % _mision._segundos,
		"El resultado muestra el tiempo de la partida")
	for indice in _interfaz._filas_provisiones.size():
		var cantidad: int = _mision._inventario.cantidad_entregada(indice)
		_comprobar(_interfaz._filas_provisiones[indice].visible == (cantidad > 0),
			"La lista incluye solo las provisiones entregadas")
		if cantidad > 0:
			_comprobar(_interfaz._cantidades[indice].text == "× %d" % cantidad,
				"La lista indica cuántas unidades se cargaron")


func _probar_captura() -> void:
	var patrulla: Node2D = _mision._patrulla
	patrulla.reiniciar(true)
	_jugador.position = Vector2(1050, 292)
	await _esperar_pasos(6)
	_comprobar(not patrulla._perseguidor.visible, "Fuera de la luz no empieza la persecución")
	await _mover("mover_derecha", 28)
	_jugador.position = patrulla._centro_luz
	await _esperar_pasos(3)
	_comprobar(patrulla._perseguidor.visible, "Entrar en la luz blanca activa al perseguidor")
	_comprobar(root.get_node("Sonido")._en_persecucion, "El perseguidor activa la alarma de peligro")
	_comprobar(patrulla._perseguidor.position.x < _jugador.position.x,
		"El perseguidor aparece detrás del jugador")
	_comprobar(_jugador.vidas > 1, "La captura se prueba con más de una vida")
	await _esperar_pasos(130)
	_comprobar(_jugador.vidas == 0, "Al alcanzar al jugador se pierden todas las vidas")
	var sonido := root.get_node("Sonido")
	_comprobar(sonido._musica.stream == sonido.DERROTA,
		"La captura también reproduce la melodía de fracaso")
	_comprobar(sonido._musica.stream.loop_mode == AudioStreamWAV.LOOP_DISABLED,
		"La melodía de derrota se reproduce una sola vez")
	_comprobar(not root.get_node("Sonido")._en_persecucion, "La captura detiene la alarma de peligro")
	_comprobar(_interfaz._titulo_resultado.text == "Te alcanzaron", "La derrota explica la captura")


func _mover(accion: StringName, pasos: int, destino_x: float = INF) -> void:
	Input.action_press(accion)
	var hacia_derecha := accion == "mover_derecha"
	var tiene_destino := is_finite(destino_x)
	var limite_pasos := pasos * 4 if tiene_destino else pasos
	for paso in limite_pasos:
		if tiene_destino and _mision._estado == Mision.Estado.RECORRIDO:
			_esquivar_bombas(hacia_derecha)
		await physics_frame
		if tiene_destino and ((_jugador.position.x >= destino_x) if hacia_derecha else (_jugador.position.x <= destino_x)):
			break
	Input.action_release(accion)
	if tiene_destino:
		Input.action_release("mover_izquierda")
		Input.action_release("mover_derecha")


func _esquivar_bombas(hacia_derecha: bool) -> void:
	# La prueba debe frenar o retroceder ante los avisos, igual que un jugador.
	# Mantener una tecla apretada ya no permite completar los tres tramos.
	var sentido := 1.0 if hacia_derecha else -1.0
	var elegida := 0.0
	var mejor_puntaje := -INF
	for direccion: float in [sentido, 0.0, -sentido]:
		var puntaje := direccion * sentido
		for aviso: Dictionary in _mision._peligros._avisos:
			var restante: float = aviso.espera - aviso.edad
			if restante <= 0.0:
				continue
			var futura := _jugador.position + Vector2(direccion * _mision._rapidez * restante, 0)
			if futura.distance_to(aviso.posicion) < aviso.radio + 16.0:
				puntaje -= 100.0
		if puntaje > mejor_puntaje:
			mejor_puntaje = puntaje
			elegida = direccion
	Input.action_release("mover_izquierda")
	Input.action_release("mover_derecha")
	if elegida != 0.0:
		Input.action_press("mover_derecha" if elegida > 0.0 else "mover_izquierda")


func _esperar_pasos(cantidad: int) -> void:
	for paso in cantidad:
		await physics_frame


func _comprobar_carga(peso: int, rapidez: float) -> void:
	_comprobar(_mision._inventario.peso_total() == peso, "Carga de %d kg" % peso)
	_comprobar(_mision._inventario.velocidad() == rapidez, "Velocidad de %.0f px/s" % rapidez)


func _comprobar(condicion: bool, descripcion: String) -> void:
	if not condicion:
		_fallos += 1
		push_error(descripcion)
