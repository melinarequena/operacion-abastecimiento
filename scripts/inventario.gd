extends RefCounted

const CAPACIDAD_KG := 10
const EXISTENCIAS_POR_PROVISION := 2
const PROVISIONES := [
	{"nombre": "Botiquín", "peso": 4, "obligatoria": true, "puntos": 40},
	{"nombre": "Batería de radio", "peso": 3, "obligatoria": true, "puntos": 30},
	{"nombre": "Raciones", "peso": 2, "obligatoria": false, "puntos": 20},
	{"nombre": "Agua", "peso": 3, "obligatoria": false, "puntos": 30},
]

enum EstadoUnidad { ESTANTE, MOCHILA, ENTREGADA }

var _unidades: Array[Array] = []


func _init() -> void:
	for provision in PROVISIONES:
		var unidades: Array[int] = []
		unidades.resize(EXISTENCIAS_POR_PROVISION)
		unidades.fill(EstadoUnidad.ESTANTE)
		_unidades.append(unidades)


func cambiar_unidad(indice: int, unidad: int, guardar: bool) -> bool:
	if indice < 0 or indice >= PROVISIONES.size() or unidad < 0 or unidad >= EXISTENCIAS_POR_PROVISION:
		return false
	if _unidades[indice][unidad] == EstadoUnidad.ENTREGADA:
		return false
	if guardada(indice, unidad) == guardar:
		return true
	if guardar and peso_total() + PROVISIONES[indice].peso > CAPACIDAD_KG:
		return false
	_unidades[indice][unidad] = EstadoUnidad.MOCHILA if guardar else EstadoUnidad.ESTANTE
	return true


func guardada(indice: int, unidad: int) -> bool:
	return _unidades[indice][unidad] == EstadoUnidad.MOCHILA


func en_estante(indice: int, unidad: int) -> bool:
	return _unidades[indice][unidad] == EstadoUnidad.ESTANTE


func cantidad(indice: int) -> int:
	return _unidades[indice].count(EstadoUnidad.MOCHILA)


func cantidad_entregada(indice: int) -> int:
	return _unidades[indice].count(EstadoUnidad.ENTREGADA)


func peso_total() -> int:
	var peso := 0
	for indice in PROVISIONES.size():
		peso += cantidad(indice) * PROVISIONES[indice].peso
	return peso


func requerida(indice: int, pedido_final: bool) -> bool:
	if pedido_final:
		return cantidad_entregada(indice) == 0
	return PROVISIONES[indice].obligatoria


func cumple_pedido(pedido_final: bool = false) -> bool:
	for indice in PROVISIONES.size():
		if requerida(indice, pedido_final) and cantidad(indice) == 0:
			return false
	return true


func velocidad() -> float:
	# Con la carga mínima de 7 kg corre a 210 px/s. Cada kg extra resta 15 px/s.
	return 315.0 - 15.0 * peso_total()


func entregar_mochila() -> void:
	for indice in PROVISIONES.size():
		for unidad in EXISTENCIAS_POR_PROVISION:
			if guardada(indice, unidad):
				_unidades[indice][unidad] = EstadoUnidad.ENTREGADA


func puntaje_entregado() -> int:
	var puntos := 0
	for indice in PROVISIONES.size():
		puntos += cantidad_entregada(indice) * PROVISIONES[indice].puntos
	return puntos
