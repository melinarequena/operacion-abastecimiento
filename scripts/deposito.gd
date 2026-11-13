extends "res://scripts/estilo_interfaz.gd"

signal unidad_cambiada(indice: int, unidad: int, guardar: bool)
signal mision_solicitada

const Inventario = preload("res://scripts/inventario.gd")
const ArteInterfaz = preload("res://scripts/arte_interfaz.gd")
const MADERA := Color("#543747")
const REPISA := Color("#b77a60")
const HUECO := Color("#35263a")

var _estante: Array[Panel] = []
var _mochila: Array[Panel] = []
var _requisitos: Array[Label] = []
var _instruccion: Label
var _peso: Label
var _barra: ProgressBar
var _mensaje: Label
var _comenzar: Button
var _pedido_final := false


func _ready() -> void:
	_armar_estantes()
	_armar_mochila()
	hide()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 800), Color("#271c30"))
	draw_rect(Rect2(0, 134, 1280, 510), Color("#3c283b"))
	for y in range(134, 644, 32):
		draw_rect(Rect2(0, y, 1280, 3), MADERA)
		draw_rect(Rect2(20 + y % 70, y + 10, 120, 3), Color("#482f41"))
	draw_rect(Rect2(0, 644, 1280, 156), Color("#4d3141"))
	for y in [657, 680, 710, 747, 792]:
		draw_rect(Rect2(0, y, 1280, 4), Color("#5f3b47"))


func abrir(inventario: Inventario, pedido_final: bool) -> void:
	_pedido_final = pedido_final
	_instruccion.text = (
		"Guardá lo que falta para la Base B." if pedido_final
		else "Hacé clic en una provisión para guardarla."
	)
	_comenzar.text = "Salir hacia Base B" if pedido_final else "Comenzar misión"
	actualizar(inventario)
	show()


func actualizar(inventario: Inventario) -> void:
	for indice in Inventario.PROVISIONES.size():
		var provision: Dictionary = Inventario.PROVISIONES[indice]
		var requisito := "REQUERIDO" if inventario.requerida(indice, _pedido_final) else "EXTRA"
		_requisitos[indice].text = "%d kg c/u  ·  %s" % [provision.peso, requisito]
		for unidad in Inventario.EXISTENCIAS_POR_PROVISION:
			var ranura := indice * Inventario.EXISTENCIAS_POR_PROVISION + unidad
			var guardada := inventario.guardada(indice, unidad)
			_mostrar_unidad(_estante[ranura], inventario.en_estante(indice, unidad))
			_mostrar_unidad(_mochila[ranura], guardada)

	var kilos := inventario.peso_total()
	_peso.text = "%d / %d kg" % [kilos, Inventario.CAPACIDAD_KG]
	_barra.value = kilos
	var pedido_listo := inventario.cumple_pedido(_pedido_final)
	_comenzar.disabled = not pedido_listo
	_mensaje.add_theme_color_override("font_color", SECUNDARIO)
	if pedido_listo:
		_mensaje.text = "Pedido listo."
	elif _pedido_final:
		_mensaje.text = "Guardá los ítems marcados como requeridos."
	else:
		_mensaje.text = "Guardá un botiquín y una batería."


func mostrar_limite() -> void:
	_mensaje.text = "Supera el límite de %d kg." % Inventario.CAPACIDAD_KG
	_mensaje.add_theme_color_override("font_color", ROJO)


func _armar_estantes() -> void:
	_etiqueta(self, Rect2(52, 27, 770, 65), "DEPÓSITO DE LA BASE A", 56, AMBAR)
	_instruccion = _etiqueta(self, Rect2(55, 95, 750, 32), "", 24, TEXTO)

	for indice in Inventario.PROVISIONES.size():
		var provision: Dictionary = Inventario.PROVISIONES[indice]
		var posicion := Vector2(52 + (indice % 2) * 376, 158 + floori(indice / 2.0) * 258)
		var estante := _panel(self, Rect2(posicion, Vector2(356, 236)), MADERA)
		var interior := _panel(estante, Rect2(12, 12, 332, 205), HUECO)
		_etiqueta(interior, Rect2(14, 10, 307, 28), provision.nombre, 27, TEXTO)
		_requisitos.append(_etiqueta(interior, Rect2(14, 45, 307, 22), "", 18, SECUNDARIO))
		var icono := ArteInterfaz.crear_icono(ArteInterfaz.PROVISIONES[indice])
		for unidad in Inventario.EXISTENCIAS_POR_PROVISION:
			var area := Rect2(29 + unidad * 148, 80, 126, 105)
			_estante.append(_ranura(interior, area, icono, indice, unidad, true))
		_frente_de_repisa(estante)


func _armar_mochila() -> void:
	var mochila := _panel(self, Rect2(832, 35, 400, 713), PANEL)
	_etiqueta(mochila, Rect2(24, 20, 350, 42), "MOCHILA ABIERTA", 36, AMBAR)
	_peso = _etiqueta(mochila, Rect2(24, 76, 350, 35), "", 31, TEXTO)
	_barra = ProgressBar.new()
	_barra.max_value = Inventario.CAPACIDAD_KG
	_barra.show_percentage = false
	_barra.add_theme_stylebox_override("background", _caja(HUECO, BORDE))
	_barra.add_theme_stylebox_override("fill", _caja(AMBAR, AMBAR))
	_ubicar(mochila, _barra, Rect2(24, 123, 352, 13))

	var interior := _panel(mochila, Rect2(24, 154, 352, 337), PANEL)
	interior.draw.connect(_dibujar_forro.bind(interior))
	for indice in Inventario.PROVISIONES.size():
		var provision: Dictionary = Inventario.PROVISIONES[indice]
		var y := 17 + indice * 77
		_etiqueta(interior, Rect2(18, y, 179, 58), provision.nombre, 21, TEXTO)
		var icono := ArteInterfaz.crear_icono(ArteInterfaz.PROVISIONES[indice])
		for unidad in Inventario.EXISTENCIAS_POR_PROVISION:
			var area := Rect2(192 + unidad * 74, y, 60, 58)
			_mochila.append(_ranura(interior, area, icono, indice, unidad, false))

	_etiqueta(mochila, Rect2(24, 500, 352, 30), "Doble clic para devolver.", 18, SECUNDARIO)
	_mensaje = _etiqueta(mochila, Rect2(24, 551, 352, 43), "", 20, SECUNDARIO)
	_mensaje.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_comenzar = _boton(mochila, Rect2(24, 622, 352, 62), true)
	_comenzar.text = "Comenzar misión"
	_comenzar.pressed.connect(func() -> void: mision_solicitada.emit())


func _dibujar_forro(mochila: Panel) -> void:
	mochila.draw_rect(Rect2(4, 6, 344, 325), Color("#20192a"))
	mochila.draw_rect(Rect2(10, 6, 332, 317), Color("#795762"))
	mochila.draw_rect(Rect2(16, 15, 320, 295), Color("#50394d"))
	mochila.draw_rect(Rect2(22, 310, 308, 9), Color("#af786d"))
	for x in range(24, 328, 12):
		mochila.draw_rect(Rect2(x, 10, 5, 3), Color("#cb937b"))
	for y in [82, 159, 236]:
		for x in range(23, 329, 11):
			mochila.draw_rect(Rect2(x, y, 5, 2), Color("#91656b"))


func _ranura(
	padre: Control, area: Rect2, icono: Texture2D, indice: int, unidad: int, guardar: bool
) -> Panel:
	var ranura := _panel(padre, area, HUECO)
	var lado := 64.0 if guardar else 32.0
	var posicion := (area.size - Vector2(lado, lado)) / 2.0
	_icono(ranura, Rect2(posicion, Vector2(lado, lado)), icono)
	ranura.mouse_entered.connect(func() -> void:
		ranura.add_theme_stylebox_override("panel", _caja(Color("#624257"), AMBAR))
	)
	ranura.mouse_exited.connect(func() -> void:
		ranura.add_theme_stylebox_override("panel", _caja(Color("#4a3548"), BORDE))
	)
	ranura.gui_input.connect(func(evento: InputEvent) -> void:
		if ranura.mouse_filter == Control.MOUSE_FILTER_IGNORE or not evento is InputEventMouseButton:
			return
		if evento.button_index != MOUSE_BUTTON_LEFT or not evento.pressed:
			return
		if not guardar and not evento.double_click:
			return
		ranura.accept_event()
		unidad_cambiada.emit(indice, unidad, guardar)
	)
	return ranura


func _mostrar_unidad(ranura: Panel, presente: bool) -> void:
	ranura.get_child(0).visible = presente
	ranura.mouse_filter = Control.MOUSE_FILTER_STOP if presente else Control.MOUSE_FILTER_IGNORE
	var fondo := Color("#4a3548") if presente else HUECO
	ranura.add_theme_stylebox_override("panel", _caja(fondo, BORDE))
	ranura.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if presente else Control.CURSOR_ARROW


func _frente_de_repisa(estante: Panel) -> void:
	for area: Rect2 in [Rect2(7, 199, 342, 6), Rect2(7, 216, 342, 5)]:
		var tabla := ColorRect.new()
		tabla.color = REPISA
		_ubicar(estante, tabla, area)
