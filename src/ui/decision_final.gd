extends CanvasLayer
## Decisión final en la caseta de Don Chuy (GDD 3.5). Muestra los dos finales como tarjetas:
## A · Cierre de turno (escape) y B · Liberación de los Ecos, con la lista de requisitos.
## Si falta algún requisito de la liberación, la tarjeta aparece bloqueada y dice qué falta.
## Emite `elegido(indice)`: 0 = cierre de turno, 1 = liberación, -1 = volver.

signal elegido(indice: int)

const F_TITULO = preload("res://assets/fuentes/SpecialElite-Regular.ttf")
const F_TEXTO = preload("res://assets/fuentes/Barlow-Regular.ttf")
const F_NOMBRE = preload("res://assets/fuentes/Rajdhani-SemiBold.ttf")

var requisitos: Array = []   # [[texto, cumplido], ...] para la liberación
var liberacion_disponible := false
var seleccion := 0
var tarjetas: Array[PanelContainer] = []
var raiz: Control
var reloj := 0.0
var cerrado := false


func _ready() -> void:
	layer = 42
	process_mode = Node.PROCESS_MODE_ALWAYS
	raiz = Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(raiz)
	var fondo := ColorRect.new()
	fondo.color = Color(0.01, 0.015, 0.025, 0.88)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(fondo)
	var titulo := _label(F_TITULO, 44, Color("efe6d2"), Vector2(0, 58), 1280)
	titulo.text = "DECISIÓN FINAL"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sub := _label(F_TEXTO, 19, Color("b9c4c4"), Vector2(0, 116), 1280)
	sub.text = "Don Chuy: «Tu turno termina aquí. Lo que pase con los demás lo decides tú.»"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tarjetas.append(_tarjeta(Vector2(150, 175), "FINAL A", "CERRAR MI TURNO",
		"Entregas el reporte. Don Chuy levanta la pluma y sales solo hacia el amanecer.\nLos demás siguen dentro… hasta el próximo cuatrimestre.",
		[["Reporte de cierre entregado a Don Chuy", true]], true, Color("d6a35a")))
	tarjetas.append(_tarjeta(Vector2(670, 175), "FINAL B", "LIBERAR A LOS ECOS",
		"Usas el Sello Roto y lees en voz alta los nombres borrados.\nLos Ecos cruzan la pluma contigo. Nadie se queda en turno.",
		requisitos, liberacion_disponible, Color("6fd0b4")))
	var pie := _label(F_TEXTO, 16, Color("8fa3a8"), Vector2(0, 650), 1280)
	pie.text = "← → / stick: elegir      E / A / clic: confirmar      Esc / B: volver"
	pie.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	raiz.modulate.a = 0.0
	create_tween().tween_property(raiz, "modulate:a", 1.0, 0.5)
	_resaltar()


func _label(fuente: Font, tam: int, color: Color, pos: Vector2, ancho: float) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", fuente)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.position = pos
	l.size.x = ancho
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	raiz.add_child(l)
	return l


func _tarjeta(pos: Vector2, etiqueta: String, titulo: String, detalle: String, lista: Array, disponible: bool, acento: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = pos
	panel.custom_minimum_size = Vector2(460, 440)
	panel.size = Vector2(460, 440)
	panel.pivot_offset = Vector2(230, 220)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.04, 0.06, 0.075, 0.96)
	estilo.border_color = acento
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(6)
	estilo.set_content_margin_all(26)
	panel.add_theme_stylebox_override("panel", estilo)
	panel.set_meta("acento", acento)
	panel.set_meta("disponible", disponible)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	var a := Label.new()
	a.text = etiqueta + ("" if disponible else "  ·  BLOQUEADO")
	a.add_theme_font_override("font", F_NOMBRE)
	a.add_theme_font_size_override("font_size", 17)
	a.add_theme_color_override("font_color", acento if disponible else Color("8b6b66"))
	col.add_child(a)
	var t := Label.new()
	t.text = titulo
	t.add_theme_font_override("font", F_TITULO)
	t.add_theme_font_size_override("font_size", 32)
	t.add_theme_color_override("font_color", Color("efe6d2") if disponible else Color("7d7a73"))
	col.add_child(t)
	var dl := Label.new()
	dl.text = detalle
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.custom_minimum_size.x = 400
	dl.add_theme_font_override("font", F_TEXTO)
	dl.add_theme_font_size_override("font_size", 17)
	dl.add_theme_color_override("font_color", Color("c9d2d0"))
	col.add_child(dl)
	var sep := HSeparator.new()
	col.add_child(sep)
	var req := Label.new()
	req.text = "REQUISITOS"
	req.add_theme_font_override("font", F_NOMBRE)
	req.add_theme_font_size_override("font_size", 15)
	req.add_theme_color_override("font_color", Color("93a7ab"))
	col.add_child(req)
	for r in lista:
		var fila := Label.new()
		fila.text = ("✔  " if r[1] else "✖  ") + str(r[0])
		fila.add_theme_font_override("font", F_TEXTO)
		fila.add_theme_font_size_override("font_size", 17)
		fila.add_theme_color_override("font_color", Color("9fe0b0") if r[1] else Color("e0867a"))
		col.add_child(fila)
	panel.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			seleccion = tarjetas.find(panel)
			_confirmar()
	)
	panel.mouse_entered.connect(func():
		seleccion = tarjetas.find(panel)
		_resaltar()
	)
	raiz.add_child(panel)
	return panel


func _resaltar() -> void:
	for i in range(tarjetas.size()):
		var p := tarjetas[i]
		var activo := i == seleccion
		var t := p.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(p, "scale", Vector2.ONE * (1.04 if activo else 0.96), 0.2)
		p.modulate = Color.WHITE if activo else Color(0.72, 0.72, 0.72)


func _process(delta: float) -> void:
	reloj += delta
	if seleccion >= 0 and seleccion < tarjetas.size():
		var estilo := tarjetas[seleccion].get_theme_stylebox("panel") as StyleBoxFlat
		estilo.border_color = (tarjetas[seleccion].get_meta("acento") as Color).lightened(0.25 * (0.5 + 0.5 * sin(reloj * 5.0)))


func _input(evento: InputEvent) -> void:
	if cerrado or evento.is_echo():
		return
	if evento.is_action_pressed("izquierda") or evento.is_action_pressed("ui_left"):
		seleccion = 0
		_resaltar()
	elif evento.is_action_pressed("derecha") or evento.is_action_pressed("ui_right"):
		seleccion = 1
		_resaltar()
	elif evento.is_action_pressed("interactuar") or evento.is_action_pressed("ui_accept"):
		_confirmar()
	elif evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausa"):
		_cerrar(-1)
	else:
		return
	get_viewport().set_input_as_handled()


func _confirmar() -> void:
	if seleccion == 1 and not liberacion_disponible:
		var p := tarjetas[1]
		var t := p.create_tween()
		for i in range(3):
			t.tween_property(p, "position:x", 680.0, 0.04)
			t.tween_property(p, "position:x", 660.0, 0.04)
		t.tween_property(p, "position:x", 670.0, 0.04)
		return
	_cerrar(seleccion)


func _cerrar(indice: int) -> void:
	if cerrado:
		return
	cerrado = true
	var t := create_tween()
	t.tween_property(raiz, "modulate:a", 0.0, 0.35)
	await t.finished
	elegido.emit(indice)
	queue_free()
