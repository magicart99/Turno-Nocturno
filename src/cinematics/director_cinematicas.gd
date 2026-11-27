extends CanvasLayer
## Director de cinemáticas: barras de cine, cámara propia, rótulos, subtítulos con voz,
## párpados, destellos e insertos. Todas las cinemáticas son de presentación: la lógica
## de campaña sigue en campana.gd, así que omitir nunca deja el juego en un estado distinto.
##
## Uso desde un guion:
##   await director.empezar(Vector2(100, 200), 0.8)
##   await director.decir("DON CHUY", "Ya van a cerrar.", "chuy")
##   await director.terminar()
## Mantener Esc / B / Start omite la escena; E / A / clic adelanta los diálogos.

signal termino

const F_TITULO = preload("res://assets/fuentes/SpecialElite-Regular.ttf")
const F_TEXTO = preload("res://assets/fuentes/Barlow-Regular.ttf")
const F_NOMBRE = preload("res://assets/fuentes/Rajdhani-SemiBold.ttf")
const ALTO_BARRA := 92.0
const TIEMPO_OMITIR := 0.9
const COLOR_NOMBRE := {
	"LALO": Color("8fc3ff"), "DON CHUY": Color("f2c374"), "LA PREFECTA": Color("c8a4ff"),
	"EL DE TALLERES": Color("9fe0b0"), "LA DE CÓMPUTO": Color("8ff0f0"), "EL ARCHIVERO": Color("ff6a5a"),
}

var escuela: Node2D
var camara: Camera2D
var activa := false
var omitir := false
var _mantener := 0.0
var _avanzar := false
var _limpiezas: Array[Callable] = []
var _camara_previa: Camera2D
var _trauma := 0.0
var _ruido := FastNoiseLite.new()
var _reloj := 0.0

var raiz: Control
var barra_sup: ColorRect
var barra_inf: ColorRect
var negro: ColorRect
var destello_rect: ColorRect
var parpado_sup: ColorRect
var parpado_inf: ColorRect
var caja: Control
var nombre: Label
var texto: Label
var flecha: Label
var rotulo_sup: Label
var rotulo_inf: Label
var linea_rotulo: ColorRect
var franja: TextureRect
var pista: Label
var anillo: ProgressBar
var inserto: Control


func _ready() -> void:
	layer = 45
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ruido.seed = 31
	_ruido.frequency = 0.9
	raiz = Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	destello_rect = _rect(Color(1, 1, 1, 0))
	destello_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parpado_sup = _rect(Color.BLACK)
	parpado_inf = _rect(Color.BLACK)
	for p in [parpado_sup, parpado_inf]:
		p.size = Vector2(1280, 362)
	parpado_sup.position = Vector2(0, -362)
	parpado_inf.position = Vector2(0, 720)
	barra_sup = _rect(Color.BLACK)
	barra_inf = _rect(Color.BLACK)
	barra_sup.size = Vector2(1280, ALTO_BARRA)
	barra_inf.size = Vector2(1280, ALTO_BARRA)
	barra_sup.position.y = -ALTO_BARRA
	barra_inf.position.y = 720
	negro = _rect(Color(0, 0, 0, 0))
	negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Subtítulos dentro de la barra inferior: nombre en color, texto con máquina de escribir.
	caja = Control.new()
	caja.position = Vector2(160, 720 - ALTO_BARRA + 8)
	caja.size = Vector2(960, ALTO_BARRA - 12)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.modulate.a = 0.0
	raiz.add_child(caja)
	nombre = _label(caja, F_NOMBRE, 18, Color.WHITE)
	nombre.position = Vector2(0, 0)
	texto = _label(caja, F_TEXTO, 21, Color("ece8dd"))
	texto.position = Vector2(0, 24)
	texto.size = Vector2(930, 56)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	flecha = _label(caja, F_NOMBRE, 16, Color("f4cb72"))
	flecha.text = "E ▸"
	flecha.position = Vector2(935, 52)
	# Rótulo de lugar y hora, como en las películas, sobre una franja oscura difuminada.
	franja = TextureRect.new()
	var degradado := Gradient.new()
	degradado.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.78), Color(0, 0, 0, 0.78), Color(0, 0, 0, 0)])
	degradado.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	var textura_franja := GradientTexture2D.new()
	textura_franja.gradient = degradado
	textura_franja.fill_from = Vector2(0, 0)
	textura_franja.fill_to = Vector2(0, 1)
	franja.texture = textura_franja
	franja.position = Vector2(0, 262)
	franja.size = Vector2(1280, 170)
	franja.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	franja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(franja)
	rotulo_sup = _label(raiz, F_TITULO, 46, Color("efe6d2"))
	rotulo_sup.size = Vector2(1280, 60)
	rotulo_sup.position = Vector2(0, 300)
	rotulo_sup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo_inf = _label(raiz, F_TITULO, 19, Color("b9b1a0"))
	rotulo_inf.size = Vector2(1280, 30)
	rotulo_inf.position = Vector2(0, 378)
	rotulo_inf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	linea_rotulo = _rect(Color("b8453a"))
	linea_rotulo.size = Vector2(0, 2)
	linea_rotulo.position = Vector2(640, 368)
	for c in [rotulo_sup, rotulo_inf, linea_rotulo, franja]:
		c.modulate.a = 0.0
	pista = _label(raiz, F_TEXTO, 13, Color(0.75, 0.75, 0.72, 0.6))
	pista.text = "Mantén Esc / B para omitir"
	pista.position = Vector2(1080, 22)
	anillo = ProgressBar.new()
	anillo.show_percentage = false
	anillo.position = Vector2(1080, 44)
	anillo.size = Vector2(160, 4)
	anillo.max_value = 1.0
	anillo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo_anillo := StyleBoxFlat.new()
	fondo_anillo.bg_color = Color(1, 1, 1, 0.08)
	var lleno := StyleBoxFlat.new()
	lleno.bg_color = Color("d65a4a")
	anillo.add_theme_stylebox_override("background", fondo_anillo)
	anillo.add_theme_stylebox_override("fill", lleno)
	raiz.add_child(anillo)
	pista.visible = false
	anillo.visible = false
	visible = false


func _rect(color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(r)
	return r


func _label(padre: Node, fuente: Font, tam: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", fuente)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(l)
	return l


## Sin ventana (pruebas automáticas) las cinemáticas no se reproducen.
func disponible() -> bool:
	return DisplayServer.get_name() != "headless"


# ---------------------------------------------------------------- ciclo de una escena

func empezar(posicion: Vector2, zoom: float = 1.0, con_barras: bool = true) -> void:
	activa = true
	omitir = not disponible()
	_mantener = 0.0
	_trauma = 0.0
	_limpiezas.clear()
	visible = true
	escuela.jugando = false
	escuela.transicion = true
	escuela.jugador.velocity = Vector2.ZERO
	escuela.interfaz.visible = false
	if is_instance_valid(escuela.relato): escuela.relato.fondo.hide()
	Controles.detener()
	_camara_previa = escuela.jugador.get_node("Camera2D")
	if not is_instance_valid(camara):
		camara = Camera2D.new()
		camara.name = "CamaraCine"
		camara.position_smoothing_enabled = false
		escuela.add_child(camara)
	camara.limit_left = -100000
	camara.limit_top = -100000
	camara.limit_right = 100000
	camara.limit_bottom = 100000
	camara.global_position = posicion
	camara.zoom = Vector2.ONE * zoom
	camara.offset = Vector2.ZERO
	camara.rotation = 0.0
	camara.make_current()
	pista.visible = not omitir
	anillo.visible = false
	if con_barras:
		await barras(true, 0.8)


## Cierra la escena. Con `mantener_negro` la pantalla queda en negro (para encadenar con
## textos o créditos); después se retira con quitar_negro().
func terminar(mantener_negro: bool = false) -> void:
	caja.modulate.a = 0.0
	for c in [rotulo_sup, rotulo_inf, linea_rotulo, franja]:
		c.modulate.a = 0.0
	if is_instance_valid(inserto):
		inserto.queue_free()
	for limpieza in _limpiezas:
		if limpieza.is_valid(): limpieza.call()
	_limpiezas.clear()
	parpado_sup.position.y = -362
	parpado_inf.position.y = 720
	destello_rect.color.a = 0.0
	if is_instance_valid(_camara_previa):
		_camara_previa.make_current()
		_camara_previa.reset_smoothing()
	escuela.transicion = false
	await barras(false, 0.6)
	if negro.color.a > 0.0 and not mantener_negro:
		var t := create_tween()
		t.tween_property(negro, "color:a", 0.0, 0.0 if omitir else 0.9)
		await _esperar_tween(t, false)
	pista.visible = false
	anillo.visible = false
	visible = mantener_negro
	activa = false
	omitir = false
	escuela.interfaz.visible = true
	termino.emit()


func quitar_negro(retraso: float = 0.0) -> void:
	var t := create_tween()
	t.tween_interval(retraso)
	t.tween_property(negro, "color:a", 0.0, 0.4)
	t.tween_callback(func(): visible = activa)


## Registra algo que debe deshacerse al terminar (sprites temporales, luces, posiciones).
func al_terminar(limpieza: Callable) -> void:
	_limpiezas.append(limpieza)


# ---------------------------------------------------------------- entrada y omisión

func _process(delta: float) -> void:
	_reloj += delta
	if not activa:
		return
	var mantener_omitir: bool = Input.is_action_pressed("pausa") or Input.is_action_pressed("ui_cancel")
	if mantener_omitir and not omitir:
		_mantener += delta
		anillo.visible = true
		anillo.value = _mantener / TIEMPO_OMITIR
		if _mantener >= TIEMPO_OMITIR:
			omitir = true
			anillo.visible = false
			pista.text = "Omitiendo…"
	else:
		_mantener = maxf(0.0, _mantener - delta * 2.0)
		anillo.value = _mantener / TIEMPO_OMITIR
		if _mantener <= 0.0: anillo.visible = false
	# Temblor con ruido suave (trauma al cuadrado: lo leve se siente leve).
	if is_instance_valid(camara):
		_trauma = maxf(0.0, _trauma - delta * 0.9)
		var fuerza := _trauma * _trauma
		camara.offset = Vector2(_ruido.get_noise_2d(_reloj * 40.0, 0.0), _ruido.get_noise_2d(0.0, _reloj * 40.0)) * 26.0 * fuerza
		camara.rotation = _ruido.get_noise_2d(_reloj * 30.0, _reloj * 30.0) * 0.04 * fuerza
	flecha.modulate.a = 0.5 + 0.5 * sin(_reloj * 6.0)


func _input(evento: InputEvent) -> void:
	if not activa or evento.is_echo():
		return
	if evento.is_action_pressed("interactuar") or evento.is_action_pressed("ui_accept") or (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT):
		_avanzar = true
		get_viewport().set_input_as_handled()
	elif evento.is_action_pressed("pausa") or evento.is_action_pressed("ui_cancel"):
		# La pausa no abre el menú durante una cinemática: se usa para omitir manteniendo.
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- utilidades de tiempo

func esperar(segundos: float) -> void:
	var t := 0.0
	while t < segundos and not omitir:
		await get_tree().process_frame
		t += get_process_delta_time()


func _esperar_tween(t: Tween, respetar_omitir: bool = true) -> void:
	while is_instance_valid(t) and t.is_valid() and t.is_running():
		if respetar_omitir and omitir:
			t.custom_step(9999.0)
			break
		await get_tree().process_frame


## Crea un tween ligado al director (sigue corriendo aunque el juego esté en pausa lógica).
func tween() -> Tween:
	return create_tween()


func esperar_tween(t: Tween) -> void:
	await _esperar_tween(t)


# ---------------------------------------------------------------- cámara

func camara_a(posicion: Vector2, zoom: float = -1.0, duracion: float = 2.0, transicion: Tween.TransitionType = Tween.TRANS_SINE) -> void:
	var t := create_tween().set_parallel(true).set_trans(transicion).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(camara, "global_position", posicion, duracion)
	if zoom > 0.0:
		t.tween_property(camara, "zoom", Vector2.ONE * zoom, duracion)
	await _esperar_tween(t)


## La cámara persigue un nodo (con suavizado) mientras dure `segundos`.
func seguir(nodo: Node2D, segundos: float, desfase: Vector2 = Vector2.ZERO) -> void:
	var t := 0.0
	while t < segundos and not omitir and is_instance_valid(nodo):
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		camara.global_position = camara.global_position.lerp(nodo.global_position + desfase, clampf(dt * 3.0, 0, 1))
	if is_instance_valid(nodo):
		camara.global_position = nodo.global_position + desfase


func temblor(cantidad: float) -> void:
	_trauma = minf(1.0, _trauma + cantidad)
	Controles.vibrar(cantidad * 0.6, 0.25)


# ---------------------------------------------------------------- pantalla

func barras(mostrar: bool, duracion: float = 0.7) -> void:
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(barra_sup, "position:y", 0.0 if mostrar else -ALTO_BARRA, duracion)
	t.tween_property(barra_inf, "position:y", 720.0 - ALTO_BARRA if mostrar else 720.0, duracion)
	await _esperar_tween(t)


func fundido(alfa: float, duracion: float = 1.0, color: Color = Color.BLACK) -> void:
	negro.color = Color(color.r, color.g, color.b, negro.color.a)
	var t := create_tween()
	t.tween_property(negro, "color:a", alfa, duracion)
	await _esperar_tween(t)


func negro_inmediato() -> void:
	negro.color = Color(0, 0, 0, 1)


func destello(color: Color = Color(1, 0.95, 0.9), duracion: float = 0.5, fuerza: float = 0.85) -> void:
	destello_rect.color = Color(color.r, color.g, color.b, fuerza)
	var t := create_tween()
	t.tween_property(destello_rect, "color:a", 0.0, duracion).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	await _esperar_tween(t)


## Párpados: Lalo cierra los ojos (cerrar = true) o los abre con un parpadeo pesado.
func ojos(cerrar: bool, duracion: float = 1.4) -> void:
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if cerrar:
		t.tween_property(parpado_sup, "position:y", -2.0, duracion)
		t.tween_property(parpado_inf, "position:y", 362.0, duracion)
	else:
		# Abre a medias, vuelve a cerrar y abre del todo: un despertar con sobresalto.
		var abrir := create_tween()
		abrir.tween_property(parpado_sup, "position:y", -150.0, duracion * 0.3)
		abrir.parallel().tween_property(parpado_inf, "position:y", 510.0, duracion * 0.3)
		abrir.tween_property(parpado_sup, "position:y", -40.0, duracion * 0.2)
		abrir.parallel().tween_property(parpado_inf, "position:y", 400.0, duracion * 0.2)
		abrir.tween_property(parpado_sup, "position:y", -362.0, duracion * 0.5)
		abrir.parallel().tween_property(parpado_inf, "position:y", 720.0, duracion * 0.5)
		t.kill()
		await _esperar_tween(abrir)
		return
	await _esperar_tween(t)


## Rótulo centrado (lugar, hora o capítulo) que se escribe letra por letra.
func rotulo(arriba: String, abajo: String = "", duracion: float = 3.2, sonido: bool = true) -> void:
	rotulo_sup.text = arriba
	rotulo_inf.text = abajo
	rotulo_sup.visible_ratio = 0.0
	for c in [rotulo_sup, rotulo_inf, linea_rotulo]:
		c.modulate.a = 1.0
	rotulo_inf.modulate.a = 0.0
	franja.modulate.a = 0.0
	linea_rotulo.size.x = 0.0
	linea_rotulo.position.x = 640.0
	if sonido and is_instance_valid(escuela.sonidos):
		escuela.sonidos.reproducir("ui_titulo", -12.0)
	var t := create_tween()
	t.tween_property(franja, "modulate:a", 1.0, 0.35)
	t.tween_property(rotulo_sup, "visible_ratio", 1.0, 0.045 * arriba.length()).set_trans(Tween.TRANS_LINEAR)
	t.tween_property(linea_rotulo, "size:x", 420.0, 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(linea_rotulo, "position:x", 430.0, 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.tween_property(rotulo_inf, "modulate:a", 1.0, 0.6)
	await _esperar_tween(t)
	await esperar(duracion)
	var salida := create_tween().set_parallel(true)
	for c in [rotulo_sup, rotulo_inf, linea_rotulo, franja]:
		salida.tween_property(c, "modulate:a", 0.0, 0.8)
	await _esperar_tween(salida)


## Subtítulo con máquina de escribir y voz de murmullo por vocal.
## automatico = true: avanza solo (útil mientras la cámara se mueve).
func decir(quien: String, linea: String, voz: String = "", automatico: bool = false) -> void:
	if omitir:
		return
	nombre.text = quien
	nombre.add_theme_color_override("font_color", COLOR_NOMBRE.get(quien, Color("dcdcdc")))
	texto.text = linea
	texto.visible_characters = 0
	flecha.visible = false
	var entrada := create_tween()
	entrada.tween_property(caja, "modulate:a", 1.0, 0.18)
	_avanzar = false
	var total := linea.length()
	var visibles := 0.0
	var silaba := 0.0
	var ritmo: float = 44.0 if voz != "archivero" else 26.0
	while texto.visible_characters < total and not omitir:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		if _avanzar and not automatico:
			texto.visible_characters = total
			break
		visibles += dt * ritmo
		silaba += dt
		while texto.visible_characters < mini(total, int(visibles)):
			var letra: String = linea[texto.visible_characters].to_lower()
			texto.visible_characters += 1
			var vocal := _vocal(letra)
			if vocal != "" and voz != "" and silaba >= 0.075:
				silaba = 0.0
				escuela.sonidos.reproducir("voz_%s_%s" % [voz, vocal], -13.0, randf_range(0.92, 1.08))
	_avanzar = false
	if automatico:
		await esperar(1.1 + total * 0.035)
	else:
		flecha.visible = true
		var limite := 4.5 + total * 0.045
		var t := 0.0
		while not _avanzar and not omitir and t < limite:
			await get_tree().process_frame
			t += get_process_delta_time()
		_avanzar = false
	var salida := create_tween()
	salida.tween_property(caja, "modulate:a", 0.0, 0.15)
	await _esperar_tween(salida)


func _vocal(letra: String) -> String:
	match letra:
		"a", "á": return "a"
		"e", "é": return "e"
		"i", "í": return "i"
		"o", "ó": return "o"
		"u", "ú", "ü": return "u"
	return ""


## Inserto en primer plano: un Control que se dibuja a sí mismo (reloj, hoja, sello).
func mostrar_inserto(control: Control, duracion: float = 3.0) -> void:
	if omitir:
		return
	if is_instance_valid(inserto): inserto.queue_free()
	inserto = control
	inserto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inserto.modulate.a = 0.0
	inserto.pivot_offset = inserto.size * 0.5
	inserto.scale = Vector2.ONE * 0.92
	raiz.add_child(inserto)
	raiz.move_child(inserto, raiz.get_children().find(barra_sup))
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(inserto, "modulate:a", 1.0, 0.45)
	t.tween_property(inserto, "scale", Vector2.ONE, duracion + 0.6)
	await esperar(duracion)
	var salida := create_tween()
	salida.tween_property(inserto, "modulate:a", 0.0, 0.45)
	await _esperar_tween(salida)
	if is_instance_valid(inserto): inserto.queue_free()


# ---------------------------------------------------------------- actores temporales

## Sprite animado de un personaje (lalo, guardia, archivero) solo para la escena.
func actor(personaje: String, posicion: Vector2, escala: float = -1.0) -> AnimatedSprite2D:
	var sprite: AnimatedSprite2D = preload("res://src/player/animacion_personaje.gd").crear(personaje)
	if escala > 0.0: sprite.scale = Vector2.ONE * escala
	sprite.global_position = posicion
	sprite.z_index = 6
	escuela.add_child(sprite)
	# Brillo cercano para que la silueta se lea en la oscuridad (igual que el jugador).
	if personaje != "archivero":
		luz(Vector2(0, -30), Color(0.7, 0.78, 1.0), 0.45, 0.75, sprite)
	al_terminar(sprite.queue_free)
	return sprite


## Mueve un actor caminando hasta `destino` a `velocidad` px/s, con su animación.
func caminar(actor_sprite: Node2D, destino: Vector2, velocidad: float = 90.0) -> void:
	if not is_instance_valid(actor_sprite):
		return
	var animado: AnimatedSprite2D = actor_sprite as AnimatedSprite2D
	while not omitir and is_instance_valid(actor_sprite) and actor_sprite.global_position.distance_to(destino) > 2.0:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		var paso := (destino - actor_sprite.global_position).limit_length(velocidad * dt)
		actor_sprite.global_position += paso
		if animado != null:
			preload("res://src/player/animacion_personaje.gd").mover(animado, paso / maxf(dt, 0.001))
	if is_instance_valid(actor_sprite):
		actor_sprite.global_position = destino
		if animado != null:
			animado.pause()
			animado.frame = 0


## Luz puntual temporal (faros, brillo rojo del Archivero, amanecer).
func luz(posicion: Vector2, color: Color, energia: float = 1.0, escala: float = 1.0, padre: Node = null) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = _textura_luz()
	l.color = color
	l.energy = energia
	l.texture_scale = escala
	l.shadow_enabled = false
	if padre == null:
		escuela.add_child(l)
		l.global_position = posicion
		al_terminar(l.queue_free)
	else:
		padre.add_child(l)
		l.position = posicion
	return l


static var _luz_cache: Texture2D

static func _textura_luz() -> Texture2D:
	if _luz_cache == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		var tex := GradientTexture2D.new()
		tex.gradient = g
		tex.width = 256
		tex.height = 256
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		_luz_cache = tex
	return _luz_cache
