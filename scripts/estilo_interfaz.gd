extends Control

const FUENTE = preload("res://assets/PixelifySans.ttf")

const TEXTO := Color("#fff0d6")
const SECUNDARIO := Color("#c5acb8")
const LIMA := Color("#bce0b6")
const AMBAR := Color("#ffd78c")
const ROJO := Color("#ff8c80")
const BORDE := Color("#6e516a")
const PANEL := Color("#2a2037")


func _etiqueta(padre: Control, area: Rect2, texto: String, puntos: int, color: Color) -> Label:
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_override("font", FUENTE)
	etiqueta.add_theme_font_size_override("font_size", puntos)
	etiqueta.add_theme_color_override("font_color", color)
	_ubicar(padre, etiqueta, area)
	return etiqueta


func _boton(padre: Control, area: Rect2, destacado: bool = false) -> Button:
	var boton := Button.new()
	var fondo := AMBAR if destacado else Color("#392b46")
	var tinta := Color("#302235") if destacado else TEXTO
	var margen := 10.0 if destacado else 56.0
	boton.add_theme_font_override("font", FUENTE)
	boton.add_theme_font_size_override("font_size", 23 if destacado else 18)
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		boton.add_theme_color_override(estado, tinta)
	boton.add_theme_color_override("font_disabled_color", SECUNDARIO)
	boton.add_theme_stylebox_override("normal", _caja(fondo, BORDE, margen))
	boton.add_theme_stylebox_override("hover", _caja(fondo.lightened(0.10), AMBAR, margen))
	boton.add_theme_stylebox_override("pressed", _caja(fondo.lightened(0.07), AMBAR, margen))
	boton.add_theme_stylebox_override("disabled", _caja(Color("#30263e"), BORDE, margen))
	var foco := _caja(Color.TRANSPARENT, AMBAR)
	foco.set_border_width_all(2)
	boton.add_theme_stylebox_override("focus", foco)
	_ubicar(padre, boton, area)
	boton.mouse_filter = Control.MOUSE_FILTER_STOP
	boton.pressed.connect(get_node("/root/Sonido").clic)
	return boton


func _icono(padre: Control, area: Rect2, textura: Texture2D) -> TextureRect:
	var icono := TextureRect.new()
	icono.texture = textura
	icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_ubicar(padre, icono, area)
	return icono


func _panel(padre: Control, area: Rect2, fondo: Color) -> Panel:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", _caja(fondo, BORDE))
	_ubicar(padre, panel, area)
	return panel


func _caja(fondo: Color, borde: Color, margen: float = 0) -> StyleBoxFlat:
	var caja := StyleBoxFlat.new()
	caja.bg_color = fondo
	caja.border_color = borde
	caja.set_border_width_all(2)
	caja.content_margin_left = margen
	caja.content_margin_right = 10 if margen > 0 else 0
	return caja


func _ubicar(padre: Control, control: Control, area: Rect2) -> void:
	control.position = area.position
	control.size = area.size
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(control)
