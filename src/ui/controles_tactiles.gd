extends CanvasLayer
## Controles táctiles para celulares, tabletas y navegador móvil.
##
## - Stick izquierdo (VirtualJoystick de Godot 4.7, dinámico): caminar.
## - Stick derecho: apuntar la linterna (si no se toca, apunta hacia donde camina Lalo).
## - Botones (TouchScreenButton con acción): interactuar, linterna, correr (mantener),
##   agacharse, lanzar distracción, y arriba pausa, plano, mochila y estado.
## Disparan las mismas acciones del Input Map que el teclado y el mando, así que todo el
## juego (menús incluidos) funciona igual. Aparecen solo al detectar una pantalla táctil.

var escuela: Node2D
var raiz: Control
var palanca_mover: VirtualJoystick
var palanca_apuntar: VirtualJoystick
var botones: Node2D
var activo := false

const F_BOTON = preload("res://assets/fuentes/Rajdhani-SemiBold.ttf")
## [acción, texto, centro, radio]
const BOTONES := [
	["interactuar", "ACCIÓN", Vector2(1185, 605), 54.0],
	["linterna", "LUZ", Vector2(1075, 655), 38.0],
	["correr", "CORRER", Vector2(1095, 535), 40.0],
	["agacharse", "AGACHAR", Vector2(1205, 470), 38.0],
	["distraer", "LANZAR", Vector2(985, 605), 34.0],
	["pausa", "II", Vector2(470, 34), 26.0],
	["mapa", "PLANO", Vector2(545, 34), 26.0],
	["inventario", "MOCHILA", Vector2(620, 34), 26.0],
	["estado", "ESTADO", Vector2(695, 34), 26.0],
]


func _ready() -> void:
	layer = 21
	process_mode = Node.PROCESS_MODE_ALWAYS
	raiz = Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	palanca_mover = _palanca(Rect2(0, 220, 640, 500), &"izquierda", &"derecha", &"arriba", &"abajo", VirtualJoystick.JOYSTICK_DYNAMIC)
	palanca_apuntar = _palanca(Rect2(720, 520, 200, 200), &"apuntar_izquierda", &"apuntar_derecha", &"apuntar_arriba", &"apuntar_abajo", VirtualJoystick.JOYSTICK_FIXED)
	botones = Node2D.new()
	add_child(botones)
	for dato in BOTONES:
		_boton(dato[0], dato[1], dato[2], dato[3])
	activo = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	Controles.tactil = activo
	visible = false


func _palanca(zona: Rect2, izq: StringName, der: StringName, arr: StringName, aba: StringName, modo: int) -> VirtualJoystick:
	var p := VirtualJoystick.new()
	p.position = zona.position
	p.size = zona.size
	p.joystick_mode = modo
	p.visibility_mode = VirtualJoystick.VISIBILITY_ALWAYS if modo == VirtualJoystick.JOYSTICK_FIXED else VirtualJoystick.VISIBILITY_WHEN_TOUCHED
	p.action_left = izq
	p.action_right = der
	p.action_up = arr
	p.action_down = aba
	p.modulate = Color(1, 1, 1, 0.55)
	raiz.add_child(p)
	return p


func _boton(accion: String, texto: String, centro: Vector2, radio: float) -> void:
	var b := TouchScreenButton.new()
	b.texture_normal = _circulo(int(radio), Color(0.04, 0.07, 0.09, 0.62), Color(0.84, 0.71, 0.47, 0.85))
	b.texture_pressed = _circulo(int(radio), Color(0.84, 0.71, 0.47, 0.55), Color(1, 0.9, 0.7, 1))
	var forma := CircleShape2D.new()
	forma.radius = radio
	b.shape = forma
	b.shape_centered = true
	b.action = accion
	b.position = centro - Vector2(radio, radio)
	botones.add_child(b)
	var etiqueta := Label.new()
	etiqueta.text = texto
	etiqueta.size = Vector2(radio * 2.0, radio * 2.0)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_override("font", F_BOTON)
	etiqueta.add_theme_font_size_override("font_size", 15 if radio > 30.0 else 12)
	etiqueta.add_theme_color_override("font_color", Color("f2e6c8"))
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(etiqueta)


static func _circulo(radio: int, relleno: Color, borde: Color) -> ImageTexture:
	var lado := radio * 2
	var img := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	var c := Vector2(radio, radio)
	for y in range(lado):
		for x in range(lado):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			if d <= radio:
				img.set_pixel(x, y, borde if d > radio - 3.0 else relleno)
	return ImageTexture.create_from_image(img)


func _input(evento: InputEvent) -> void:
	# Se activa al primer toque; se oculta si el jugador vuelve al teclado o al mando.
	if evento is InputEventScreenTouch and not activo:
		activo = true
		Controles.tactil = true
	elif activo and (evento is InputEventKey or evento is InputEventJoypadButton) and evento.is_pressed():
		activo = false
		Controles.tactil = false


func _process(_delta: float) -> void:
	visible = activo and escuela != null and escuela.jugando
