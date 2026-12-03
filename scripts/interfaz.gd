extends "res://scripts/estilo_interfaz.gd"

signal accion_pulsada
signal entrada_pulsada
signal menu_solicitado

const Inventario = preload("res://scripts/inventario.gd")
const ArteInterfaz = preload("res://scripts/arte_interfaz.gd")
const ANCHO_RESULTADO := 546.0
const ALTO_FILA := 40.0

@onready var _visor: SubViewportContainer = $MarcoMapa/Visor

var _mapa: Rect2
var _accion: Button
var _menu: Button
var _pausa: Button
var _entrada: Button
var _flecha: TextureRect
var _carga: Label
var _objetivo: Label
var _corazones: Array[TextureRect] = []
var _progreso: ProgressBar
var _velo: ColorRect
var _tarjeta_resultado: Panel
var _titulo_resultado: Label
var _aviso_resultado: Label
var _lista_mochila: VBoxContainer
var _filas_provisiones: Array[Panel] = []
var _cantidades: Array[Label] = []
var _estadisticas: Control
var _puntos_resultado: Label
var _vidas_resultado: Label
var _tiempo_resultado: Label
var _cuenta: Label


func _ready() -> void:
	_mapa = _visor.get_global_rect()
	_armar_cabecera()
	_armar_indicadores()
	_armar_recorrido()
	_armar_resultado()
	_armar_entrada()


func _process(_delta: float) -> void:
	if _flecha.visible:
		var salto := snappedf(sin(Time.get_ticks_msec() * 0.008) * 8.0, 4.0)
		_flecha.position.y = _entrada.position.y - 43.0 + salto


func mostrar_llegada(inventario: Inventario) -> void:
	_ocultar_resultado()
	_entrada.hide()
	_flecha.hide()
	_cuenta.hide()
	_pausa.hide()
	actualizar_mochila(inventario)
	actualizar_recorrido(3, 0.0)


func mostrar_entrada(posicion_en_mapa: Vector2, en_recorrido: bool) -> void:
	_pausa.visible = en_recorrido
	var centro := _mapa.position + posicion_en_mapa
	_entrada.position = Vector2(
		clampf(centro.x - _entrada.size.x / 2.0, _mapa.position.x + 8, _mapa.end.x - _entrada.size.x - 8),
		maxf(centro.y - 195, _mapa.position.y + 50)
	)
	_flecha.position.x = _entrada.position.x + (_entrada.size.x - _flecha.size.x) / 2.0
	_entrada.show()
	_flecha.show()


func ocultar_entrada() -> void:
	_entrada.hide()
	_flecha.hide()


func actualizar_mochila(inventario: Inventario) -> void:
	_carga.text = "%d / %d kg" % [inventario.peso_total(), Inventario.CAPACIDAD_KG]


func mostrar_cuenta(numero: int, inventario: Inventario) -> void:
	_ocultar_resultado()
	_pausa.hide()
	_entrada.hide()
	_flecha.hide()
	actualizar_mochila(inventario)
	actualizar_cuenta(numero)


func actualizar_cuenta(numero: int) -> void:
	_cuenta.text = str(numero) if numero > 0 else "¡CORRÉ!"
	_cuenta.show()


func mostrar_recorrido() -> void:
	_ocultar_resultado()
	_pausa.show()


func ocultar_cuenta() -> void:
	_cuenta.hide()


func actualizar_recorrido(vidas: int, avance: float) -> void:
	for indice in _corazones.size():
		_corazones[indice].modulate = Color.WHITE if indice < vidas else Color("#73596f")
	_progreso.value = avance


func mostrar_objetivo(tramo: int, texto: String, hacia_base_a: bool = false) -> void:
	_objetivo.text = "%d/3   ·   %s" % [tramo, texto]
	_objetivo.modulate = Color.WHITE
	_progreso.fill_mode = ProgressBar.FILL_END_TO_BEGIN if hacia_base_a else ProgressBar.FILL_BEGIN_TO_END
	_progreso.value = 0.0


func mostrar_persecucion() -> void:
	_objetivo.text = "3/3   ·   ¡Te detectaron! Seguí corriendo hacia la Base B."
	_objetivo.modulate = ROJO


func mostrar_pausa() -> void:
	_preparar_tarjeta()
	ocultar_cuenta()
	ocultar_entrada()
	_pausa.hide()
	_accion.text = "Continuar"
	_titulo_resultado.text = "Misión en pausa"
	_aviso_resultado.hide()
	_lista_mochila.hide()
	_estadisticas.hide()
	_mostrar_tarjeta(151.0)


func mostrar_entrega_parcial() -> void:
	_preparar_tarjeta()
	ocultar_cuenta()
	ocultar_entrada()
	_pausa.hide()
	_lista_mochila.hide()
	_estadisticas.hide()
	_titulo_resultado.text = "Primera entrega recibida"
	_aviso_resultado.text = "Volvé a la Base A por lo que falta.\nEsquivá bombas y drones."
	_aviso_resultado.show()
	_accion.text = "Volver a la Base A"
	_mostrar_tarjeta(224.0)


func mostrar_victoria() -> void:
	_preparar_tarjeta()
	ocultar_cuenta()
	ocultar_entrada()
	_pausa.hide()
	_lista_mochila.hide()
	_estadisticas.hide()
	_titulo_resultado.text = "¡HAS GANADO!"
	_titulo_resultado.position = Vector2(24, 28)
	_titulo_resultado.size = Vector2(672, 96)
	_titulo_resultado.add_theme_font_size_override("font_size", 72)
	_titulo_resultado.add_theme_color_override("font_color", AMBAR)
	_aviso_resultado.text = "Has logrado llevar provisiones de forma exitosa hasta la base B"
	_aviso_resultado.position = Vector2(56, 137)
	_aviso_resultado.size = Vector2(608, 68)
	_aviso_resultado.show()
	_accion.text = "Ver estadísticas"
	_menu.show()
	_mostrar_tarjeta(308.0, 720.0)
	_accion.grab_focus()


func mostrar_resultado(
	victoria: bool, inventario: Inventario, segundos: float, vidas: int, capturado: bool
) -> void:
	_preparar_tarjeta()
	ocultar_cuenta()
	ocultar_entrada()
	_pausa.hide()
	_titulo_resultado.text = "¡HAS GANADO!" if victoria else "Misión fallida"
	if victoria:
		_titulo_resultado.add_theme_font_size_override("font_size", 46)
		_titulo_resultado.add_theme_color_override("font_color", AMBAR)
	if capturado:
		_titulo_resultado.text = "Te alcanzaron"
	_aviso_resultado.hide()
	_accion.text = "Volver a intentar"
	_menu.show()
	var filas_visibles := 0
	for indice in Inventario.PROVISIONES.size():
		var cantidad := inventario.cantidad_entregada(indice)
		_filas_provisiones[indice].visible = cantidad > 0
		_cantidades[indice].text = "× %d" % cantidad
		if cantidad > 0:
			filas_visibles += 1
	_lista_mochila.show()

	_puntos_resultado.text = str(inventario.puntaje_entregado())
	_vidas_resultado.text = "%d de 3" % vidas
	_tiempo_resultado.text = "%.1f s" % segundos
	_estadisticas.position.y = _lista_mochila.position.y + filas_visibles * ALTO_FILA + 22.0
	_estadisticas.show()
	_mostrar_tarjeta(_estadisticas.position.y + _estadisticas.size.y + 87.0)


func _mostrar_tarjeta(alto: float, ancho: float = ANCHO_RESULTADO) -> void:
	_tarjeta_resultado.size = Vector2(ancho, alto)
	_tarjeta_resultado.position = (_mapa.get_center() - _tarjeta_resultado.size / 2.0).round()
	_accion.position.y = alto - _accion.size.y - 19.0
	if _menu.visible:
		var ancho_boton := (ancho - 72.0) / 2.0
		_accion.position.x = 28.0
		_accion.size.x = ancho_boton
		_menu.position = Vector2(44.0 + ancho_boton, _accion.position.y)
		_menu.size = Vector2(ancho_boton, _accion.size.y)
	else:
		_accion.position.x = (ancho - 260.0) / 2.0
		_accion.size.x = 260.0
	_velo.show()
	_tarjeta_resultado.show()


func _preparar_tarjeta() -> void:
	# La pausa y las entregas parciales conservan su tamaño habitual.
	_menu.hide()
	_titulo_resultado.add_theme_font_size_override("font_size", 37)
	_titulo_resultado.add_theme_color_override("font_color", TEXTO)
	_titulo_resultado.position = Vector2(20, 14)
	_titulo_resultado.size = Vector2(506, 54)
	_aviso_resultado.position = Vector2(24, 72)
	_aviso_resultado.size = Vector2(498, 74)


func _ocultar_resultado() -> void:
	_menu.hide()
	_velo.hide()
	_tarjeta_resultado.hide()


func _armar_cabecera() -> void:
	var titulo := _etiqueta(self, Rect2(29, 21, 895, 56), "OPERACIÓN ABASTECIMIENTO", 48, TEXTO)
	titulo.add_theme_color_override("font_shadow_color", Color("#874e68"))
	titulo.add_theme_constant_override("shadow_offset_y", 4)
	_objetivo = _etiqueta(self, Rect2(32, 80, 1000, 32), "", 20, SECUNDARIO)


func _armar_indicadores() -> void:
	var tablero := _panel(self, Rect2(_mapa.end.x - 264, _mapa.position.y + 12, 252, 46),
		Color(PANEL, 0.94))
	var mochila := ArteInterfaz.crear_icono(ArteInterfaz.MOCHILA)
	_icono(tablero, Rect2(11, 11, 24, 24), mochila)
	_carga = _etiqueta(tablero, Rect2(41, 0, 95, 46), "", 19, TEXTO)

	var corazon := ArteInterfaz.crear_icono(ArteInterfaz.CORAZON)
	for indice in 3:
		_corazones.append(_icono(tablero, Rect2(129 + indice * 25, 12, 24, 21), corazon))

	_pausa = Button.new()
	_pausa.add_theme_stylebox_override("normal", _caja(Color("#392b46"), BORDE))
	_pausa.add_theme_stylebox_override("hover", _caja(Color("#523b59"), AMBAR))
	_pausa.add_theme_stylebox_override("pressed", _caja(Color("#211928"), BORDE))
	_pausa.add_theme_stylebox_override("focus", _caja(Color.TRANSPARENT, AMBAR))
	_ubicar(tablero, _pausa, Rect2(209, 5, 36, 36))
	_pausa.mouse_filter = Control.MOUSE_FILTER_STOP
	_pausa.tooltip_text = "Pausar"
	_pausa.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_pausa.pressed.connect(func() -> void: accion_pulsada.emit())
	_pausa.pressed.connect(get_node("/root/Sonido").clic)
	var pausa := ArteInterfaz.crear_icono(ArteInterfaz.PAUSA)
	_icono(_pausa, Rect2(13, 11, 10, 14), pausa)


func _armar_recorrido() -> void:
	_etiqueta(self, Rect2(33, 742, 28, 24), "A", 20, LIMA)
	_etiqueta(self, Rect2(_mapa.end.x - 13, 742, 20, 24), "B", 20, AMBAR)
	_progreso = ProgressBar.new()
	_progreso.max_value = 1.0
	_progreso.step = 0.0
	_progreso.show_percentage = false
	_progreso.add_theme_stylebox_override("background", _caja(Color("#352942"), BORDE))
	_progreso.add_theme_stylebox_override("fill", _caja(AMBAR, AMBAR))
	_ubicar(self, _progreso, Rect2(58, 750, _mapa.size.x - 53, 6))


func _armar_resultado() -> void:
	_velo = ColorRect.new()
	_velo.color = Color(0.12, 0.08, 0.16, 0.71)
	_ubicar(self, _velo, _mapa)
	_tarjeta_resultado = _panel(self, Rect2(0, 0, ANCHO_RESULTADO, 151), PANEL)
	_titulo_resultado = _etiqueta(_tarjeta_resultado, Rect2(20, 14, 506, 54), "", 37, TEXTO)
	_titulo_resultado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso_resultado = _etiqueta(_tarjeta_resultado, Rect2(24, 72, 498, 74), "", 21, SECUNDARIO)
	_aviso_resultado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso_resultado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_armar_lista_mochila()
	_armar_estadisticas()
	_accion = _boton(_tarjeta_resultado, Rect2(143, 85, 260, 47), true)
	_accion.pressed.connect(func() -> void: accion_pulsada.emit())
	_menu = _boton(_tarjeta_resultado, Rect2(282, 85, 236, 47))
	_menu.text = "Volver al menú"
	_menu.add_theme_font_size_override("font_size", 21)
	_menu.add_theme_stylebox_override("normal", _caja(Color("#392b46"), BORDE, 10))
	_menu.add_theme_stylebox_override("hover", _caja(Color("#45334f"), AMBAR, 10))
	_menu.add_theme_stylebox_override("pressed", _caja(Color("#302235"), AMBAR, 10))
	_menu.pressed.connect(func() -> void: menu_solicitado.emit())
	_menu.hide()


func _armar_lista_mochila() -> void:
	_lista_mochila = VBoxContainer.new()
	_lista_mochila.add_theme_constant_override("separation", 0)
	_ubicar(_tarjeta_resultado, _lista_mochila, Rect2(28, 79, 490, 0))
	for indice in Inventario.PROVISIONES.size():
		var fila := Panel.new()
		fila.custom_minimum_size.y = ALTO_FILA
		fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fila.add_theme_stylebox_override("panel", _caja(Color("#352942"), PANEL))
		_lista_mochila.add_child(fila)
		_filas_provisiones.append(fila)
		var textura := ArteInterfaz.crear_icono(ArteInterfaz.PROVISIONES[indice])
		_icono(fila, Rect2(12, 8, 24, 24), textura)
		_etiqueta(fila, Rect2(49, 0, 368, ALTO_FILA), Inventario.PROVISIONES[indice].nombre, 22, TEXTO)
		var cantidad := _etiqueta(fila, Rect2(419, 0, 55, ALTO_FILA), "", 20, SECUNDARIO)
		cantidad.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_cantidades.append(cantidad)


func _armar_estadisticas() -> void:
	_estadisticas = Control.new()
	_ubicar(_tarjeta_resultado, _estadisticas, Rect2(28, 0, 490, 99))
	_etiqueta(_estadisticas, Rect2(0, 0, 490, 29), "Estadísticas de la partida", 23, AMBAR)
	_puntos_resultado = _columna_estadistica(0, "Puntos")
	_vidas_resultado = _columna_estadistica(165, "Vidas")
	_tiempo_resultado = _columna_estadistica(330, "Tiempo")


func _columna_estadistica(x: float, nombre: String) -> Label:
	var columna := _panel(_estadisticas, Rect2(x, 39, 160, 60), Color("#352942"))
	_etiqueta(columna, Rect2(12, 7, 136, 18), nombre, 16, SECUNDARIO)
	return _etiqueta(columna, Rect2(12, 27, 136, 27), "", 24, TEXTO)


func _armar_entrada() -> void:
	# La cámara queda en el borde izquierdo durante la llegada a la Base A.
	_entrada = _boton(self, Rect2(112, 285, 170, 48), true)
	_entrada.text = "Entrar (E)"
	_entrada.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_entrada.pressed.connect(func() -> void: entrada_pulsada.emit())
	var textura := ArteInterfaz.crear_icono(ArteInterfaz.FLECHA)
	_flecha = _icono(self, Rect2(177, 242, 40, 36), textura)

	var centro := _mapa.get_center()
	_cuenta = _etiqueta(self, Rect2(centro - Vector2(236, 76), Vector2(472, 152)), "", 112, AMBAR)
	_cuenta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cuenta.add_theme_color_override("font_outline_color", Color("#2a2037"))
	_cuenta.add_theme_constant_override("outline_size", 12)
