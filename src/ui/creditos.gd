extends CanvasLayer
## Créditos finales: equipo con su rol y recursos de terceros con su licencia.
## Se muestran al terminar cualquiera de los dos finales y desde el menú principal.
## E / A / clic acelera; Esc / B los cierra. Emite `terminado`.

signal terminado

const F_TITULO = preload("res://assets/fuentes/SpecialElite-Regular.ttf")
const F_TEXTO = preload("res://assets/fuentes/Barlow-Regular.ttf")
const F_NOMBRE = preload("res://assets/fuentes/Rajdhani-SemiBold.ttf")

## [rol, nombre] del equipo (GDD, portada y plan de trabajo 4.2).
const EQUIPO := [
	["Dirección, diseño narrativo y documentación", "Juan Pablo Cavazos Silva"],
	["Programación y QA", "Alan Ernesto Zamora Hernández"],
	["Arte 2D y diseño visual", "Gerardo Jesús Berlanga Espinosa"],
	["Audio, DevOps y programación de apoyo", "Alejandro de Ochoa Moreno"],
]
const TERCEROS := [
	["Pasos y golpes (Impact Sounds)", "Kenney · CC0"],
	["Step sound (walking)", "IgnasD · OpenGameArt · CC0"],
	["Door Open SFX", "Oiboo · OpenGameArt · CC0"],
	["Iron Door", "themightyglider / forseti1121 · CC0"],
	["Lost in a bad place (ambiente)", "congusbongus · OpenGameArt · CC0"],
	["Ambient horror (tensión)", "techiew · OpenGameArt · CC0"],
	["Ghost Monster Voice (Ecos)", "qubodup · OpenGameArt · CC0"],
	["Tipografías Barlow, Rajdhani, VT323 y Cinzel", "SIL Open Font License 1.1"],
	["Tipografía Special Elite", "Astigmatic · Apache License 2.0"],
	["Motor Godot Engine 4.7", "Juan Linietsky, Ariel Manzur y colaboradores · MIT"],
]

var raiz: Control
var lista: VBoxContainer
var velocidad := 46.0
var cerrado := false
var desde_menu := false


func _ready() -> void:
	layer = 43
	process_mode = Node.PROCESS_MODE_ALWAYS
	raiz = Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(raiz)
	var fondo := ColorRect.new()
	fondo.color = Color(0.008, 0.01, 0.016, 1.0)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(fondo)
	lista = VBoxContainer.new()
	lista.position = Vector2(240, 720)
	lista.size.x = 800
	lista.add_theme_constant_override("separation", 8)
	raiz.add_child(lista)
	_linea("TURNO NOCTURNO", F_TITULO, 58, Color("efe6d2"))
	_linea("El último cuatrimestre", F_TITULO, 22, Color("b8453a"))
	_espacio(60)
	_linea("UN JUEGO DEL EQUIPO DE SOFTWARE 10", F_NOMBRE, 18, Color("8fa3a8"))
	_linea("Optativa: Creación de Videojuegos · Universidad Tecnológica de Santa Catarina, campus Montemorelos", F_TEXTO, 16, Color("8fa3a8"))
	_espacio(40)
	for persona in EQUIPO:
		_linea(persona[0].to_upper(), F_NOMBRE, 16, Color("d6a35a"))
		_linea(persona[1], F_TITULO, 28, Color("e7e1d3"))
		_espacio(18)
	_espacio(30)
	_linea("PERSONAJES", F_NOMBRE, 18, Color("d6a35a"))
	for p in ["Lalo", "El Archivero", "Don Chuy", "La de Cómputo", "La Prefecta", "El de Talleres"]:
		_linea(p, F_TEXTO, 20, Color("c9d2d0"))
	_espacio(40)
	_linea("RECURSOS DE TERCEROS", F_NOMBRE, 18, Color("d6a35a"))
	for r in TERCEROS:
		_linea(r[0] + "  —  " + r[1], F_TEXTO, 17, Color("aeb9bb"))
	_espacio(20)
	_linea("Sprites, escenarios, cinemáticas en motor, síntesis de audio y código: equipo Turno Nocturno.", F_TEXTO, 16, Color("8fa3a8"))
	_linea("Las marcas de productos de la cafetería pertenecen a sus titulares; se usan como referencia cultural.", F_TEXTO, 15, Color("6f8085"))
	_espacio(80)
	_linea("Gracias por cerrar tu turno.", F_TITULO, 30, Color("efe6d2"))
	_linea("Nadie se queda atrás.", F_TITULO, 20, Color("6fd0b4"))
	var pista := Label.new()
	pista.text = "E / A: acelerar     Esc / B: cerrar"
	pista.add_theme_font_override("font", F_TEXTO)
	pista.add_theme_font_size_override("font_size", 13)
	pista.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 0.55))
	pista.position = Vector2(1060, 690)
	raiz.add_child(pista)
	raiz.modulate.a = 0.0
	create_tween().tween_property(raiz, "modulate:a", 1.0, 0.8)
	var escuela := get_tree().get_first_node_in_group("control")
	if escuela != null and escuela.get("sonidos") != null:
		escuela.sonidos.musica("musica_creditos", -12.0, 2.0)


func _linea(texto: String, fuente: Font, tam: int, color: Color) -> void:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 800
	l.add_theme_font_override("font", fuente)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	lista.add_child(l)


func _espacio(alto: float) -> void:
	var c := Control.new()
	c.custom_minimum_size.y = alto
	lista.add_child(c)


func _process(delta: float) -> void:
	if cerrado:
		return
	var rapido: bool = Input.is_action_pressed("interactuar") or Input.is_action_pressed("ui_accept")
	lista.position.y -= delta * velocidad * (5.0 if rapido else 1.0)
	if lista.position.y + lista.size.y < 260.0:
		cerrar()


func _input(evento: InputEvent) -> void:
	if not cerrado and (evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausa")):
		get_viewport().set_input_as_handled()
		cerrar()


func cerrar() -> void:
	if cerrado:
		return
	cerrado = true
	var escuela := get_tree().get_first_node_in_group("control")
	if escuela != null and escuela.get("sonidos") != null:
		escuela.sonidos.musica("", 0.0, 1.5)
	var t := create_tween()
	t.tween_property(raiz, "modulate:a", 0.0, 0.8)
	await t.finished
	terminado.emit()
	queue_free()
