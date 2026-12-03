extends Node
## Iluminación dinámica: las lámparas encendidas cercanas parpadean de vez en cuando,
## con más frecuencia si el Archivero está cerca, y mueren por instantes a su paso.
## Solo cambia la energía y siempre la devuelve a `energia_base`; la alimentación de
## zonas (tablero eléctrico) sigue siendo la única que enciende o apaga circuitos.

var escuela: Node2D
var espera := 3.0
## Luces parpadeando ahora: {luz: segundos restantes}.
var parpadeando: Dictionary = {}
var reloj := 0.0
## Luces atenuadas por la cercanía del Archivero en el cuadro anterior.
var atenuadas: Dictionary = {}


func _ready() -> void:
	escuela = get_parent()


func _process(delta: float) -> void:
	if escuela == null or not escuela.jugando:
		return
	reloj += delta
	var peligro: float = escuela.peligro
	espera -= delta * (1.0 + peligro * 5.0)
	if espera <= 0.0:
		espera = randf_range(2.2, 6.5)
		var luz := _luz_cercana(760.0)
		if luz != null and not parpadeando.has(luz):
			parpadeando[luz] = randf_range(0.35, 1.1) + peligro
			if randf() < 0.5:
				escuela.sonidos.efecto("interruptor", luz.global_position, -24)
	for luz in parpadeando.keys():
		if not is_instance_valid(luz):
			parpadeando.erase(luz)
			continue
		parpadeando[luz] -= delta
		var base: float = float(luz.get_meta("energia_base", 0.6))
		if parpadeando[luz] <= 0.0:
			luz.energy = base
			parpadeando.erase(luz)
		else:
			# Patrón de tubo fluorescente: caídas bruscas y recuperación irregular.
			luz.energy = base * (0.08 if sin(reloj * 53.0) * sin(reloj * 11.0) > 0.25 else randf_range(0.6, 1.0))
	# A su paso, las lámparas cercanas al Archivero pierden fuerza.
	var archivero: Node2D = escuela.archivero
	var cerca: Dictionary = {}
	if is_instance_valid(archivero) and archivero.activo and archivero.visible:
		for luz in get_tree().get_nodes_in_group("luces_zona"):
			if luz.enabled and not parpadeando.has(luz) and not luz.is_in_group("parpadeo"):
				var d: float = luz.global_position.distance_to(archivero.global_position)
				if d < 260.0:
					cerca[luz] = true
					luz.energy = float(luz.get_meta("energia_base", 0.6)) * lerpf(0.25, 1.0, d / 260.0) * (0.7 if sin(reloj * 31.0) > 0.6 else 1.0)
	for luz in atenuadas.keys():
		if not cerca.has(luz) and is_instance_valid(luz) and not parpadeando.has(luz):
			luz.energy = float(luz.get_meta("energia_base", 0.6))
	atenuadas = cerca


func _luz_cercana(radio: float) -> Light2D:
	var candidatas: Array = []
	var centro: Vector2 = escuela.jugador.global_position
	for luz in get_tree().get_nodes_in_group("luces_zona"):
		if luz.enabled and luz.is_visible_in_tree() and not luz.is_in_group("parpadeo") and luz.global_position.distance_to(centro) < radio:
			candidatas.append(luz)
	return null if candidatas.is_empty() else candidatas.pick_random()
