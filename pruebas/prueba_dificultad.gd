extends SceneTree

const Peligros = preload("res://scripts/peligros.gd")
const Drones = preload("res://scripts/drones.gd")
const Mapa = preload("res://scripts/mapa.gd")
const PASO := 1.0 / 60.0

var _fallos := 0


func _initialize() -> void:
	_ejecutar.call_deferred()


func _ejecutar() -> void:
	for borde: float in [41.0, Mapa.ALTO - 41.0]:
		_comprobar(_cruzar_sin_esquivar(borde) >= 3,
			"Correr derecho por el borde %.0f ya no evita los impactos" % borde)
	for sentido: float in [-1.0, 1.0]:
		for rapidez: float in [165.0, 315.0]:
			_comprobar(_superbomba(sentido, rapidez, false) == 1,
				"La superbomba anticipa el rumbo a %.0f px/s" % rapidez)
			_comprobar(_superbomba(sentido, rapidez, true) == 0,
				"Cambiar de dirección tras 0,3 s permite esquivar a %.0f px/s" % rapidez)
	_probar_bordes_vigilados()
	_probar_bases_seguras()
	_probar_frecuencia_por_tramo()
	print("Pruebas de dificultad finalizadas. Fallos: %d" % _fallos)
	quit(1 if _fallos > 0 else 0)


func _cruzar_sin_esquivar(y: float) -> int:
	var peligros := Peligros.new()
	root.add_child(peligros)
	peligros.reiniciar()
	var estado := {"posicion": Vector2(Mapa.SALIDA.x, y), "golpes": 0, "inmune": 0.0}
	peligros.impacto.connect(func(centro: Vector2, radio: float) -> void:
		if estado.inmune <= 0.0 and estado.posicion.distance_to(centro) <= radio:
			estado.golpes += 1
			estado.inmune = 0.85
	)
	var velocidad := Vector2(165, 0)
	while estado.posicion.x < Mapa.ENTREGA.x:
		estado.posicion += velocidad * PASO
		estado.inmune -= PASO
		peligros.avanzar(PASO, estado.posicion, true, velocidad)
	peligros.free()
	return estado.golpes


func _superbomba(sentido: float, rapidez: float, esquivar: bool) -> int:
	var peligros := Peligros.new()
	root.add_child(peligros)
	var estado := {"posicion": Vector2(2200, 250), "golpes": 0}
	peligros.impacto.connect(func(centro: Vector2, radio: float) -> void:
		if estado.posicion.distance_to(centro) <= radio:
			estado.golpes += 1
	)
	peligros.lanzar_superbomba(estado.posicion, Vector2(sentido * rapidez, 0))
	var marca: Vector2 = peligros._avisos[0].posicion
	for paso in 61:
		var velocidad := Vector2(sentido * rapidez, 0)
		if esquivar and paso >= 18:
			velocidad = Vector2(0, rapidez)
		estado.posicion += velocidad * PASO
		estado.posicion.y = clampf(estado.posicion.y, 41.0, Mapa.ALTO - 41.0)
		if paso == 58:
			_comprobar(peligros._avisos[0].posicion == marca, "El círculo permanece fijo al cambiar de rumbo")
			_comprobar(estado.golpes == 0, "La superbomba conserva el aviso de un segundo")
		peligros.avanzar(PASO, estado.posicion, false, velocidad)
	peligros.free()
	return estado.golpes


func _probar_bordes_vigilados() -> void:
	var drones := Drones.new()
	root.add_child(drones)
	var detectados: Array[Vector2] = []
	drones.deteccion.connect(func(posicion: Vector2) -> void: detectados.append(posicion))
	for final: bool in [false, true]:
		for indice in drones.PATRULLAS.size():
			drones.reiniciar(true, final)
			detectados.clear()
			var x: float = drones.PATRULLAS[indice].x
			for paso in 320:
				drones.avanzar(0.05, Vector2(x, 41))
				drones.avanzar(0.0, Vector2(x, Mapa.ALTO - 41))
			_comprobar(detectados.has(Vector2(x, 41).snapped(drones.PIXEL)), "El dron %d vigila el borde superior" % indice)
			_comprobar(detectados.has(Vector2(x, Mapa.ALTO - 41).snapped(drones.PIXEL)), "El dron %d vigila el borde inferior" % indice)
	drones.free()


func _probar_bases_seguras() -> void:
	var peligros := Peligros.new()
	root.add_child(peligros)
	for base: Vector2 in [Mapa.SALIDA, Mapa.ENTREGA]:
		peligros.reiniciar(3)
		peligros.avanzar(0.4, base, true, Vector2(315, 0))
		_comprobar(peligros._avisos.is_empty(), "Las bases siguen fuera del bombardeo normal")
	peligros.free()


func _probar_frecuencia_por_tramo() -> void:
	var anteriores := 0
	for tramo in range(1, 4):
		var peligros := Peligros.new()
		root.add_child(peligros)
		peligros.reiniciar(tramo)
		var golpes := [0]
		var jugador := Vector2(800, 250)
		peligros.impacto.connect(func(centro: Vector2, _radio: float) -> void:
			if centro == jugador:
				golpes[0] += 1
		)
		for paso in 1200:
			peligros.avanzar(PASO, jugador, true)
		_comprobar(golpes[0] > anteriores, "El tramo %d aumenta los ataques durante 20 segundos" % tramo)
		anteriores = golpes[0]
		peligros.free()


func _comprobar(condicion: bool, mensaje: String) -> void:
	if not condicion:
		_fallos += 1
		push_error(mensaje)
