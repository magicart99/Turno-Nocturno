extends Node
## Guion de las cinemáticas de Turno Nocturno (una por nivel, más intro, encuentro y finales).
## Solo presentación: cámara, actores temporales, luces, diálogos y rótulos. Las reglas de
## campaña (etapas, objetos, accesos) siguen en campana.gd; por eso omitir es seguro.

const Geo = preload("res://src/world/geometria_campus.gd")
const Insertos = preload("res://src/cinematics/insertos.gd")
const DirectorCine = preload("res://src/cinematics/director_cinematicas.gd")

var escuela: Node2D
var d: DirectorCine
var reproduciendo := false


func _ready() -> void:
	escuela = get_parent()
	d = DirectorCine.new()
	d.escuela = escuela
	add_child(d)


func _en_curso() -> bool:
	return reproduciendo or d.activa


# =====================================================================================
# INTRO · Lalo llega en su carro a entregar la hoja que le faltaba firmar
# =====================================================================================

func intro() -> void:
	if not d.disponible():
		return
	reproduciendo = true
	var jugador: CharacterBody2D = escuela.jugador
	var inicio: Vector2 = jugador.position
	var ambiente: CanvasModulate = escuela.get_node("Ambiente")
	d.negro_inmediato()
	await d.empezar(Vector2(2830, 1500), 0.85)
	escuela.sonidos.musica("musica_intro", -13.0, 3.0)
	await d.rotulo("VIERNES · 23:41", "Universidad Tecnológica · Campus Montemorelos · última semana del cuatrimestre", 2.4)

	# --- 1. Carretera: el carro de Lalo baja por la avenida con los faros encendidos.
	await escuela.campana.cambiar_lugar("campus", Vector2(2500, 2600), false)
	jugador.visible = false
	d.al_terminar(func(): jugador.visible = true)
	var auto := Sprite2D.new()
	auto.texture = load("res://assets/sprites/campus/auto_rojo.svg")
	auto.scale = Vector2.ONE * 0.92
	auto.rotation = PI
	auto.z_index = 7
	escuela.add_child(auto)
	auto.global_position = Vector2(2830, 1180)
	d.al_terminar(auto.queue_free)
	for lado in [-22.0, 22.0]:
		var faro := d.luz(Vector2(lado, -100), Color(1.0, 0.93, 0.78), 1.3, 1.4, auto)
		faro.texture = load("res://assets/sprites/mascara_linterna.png")
		faro.rotation = -PI / 2.0
		faro.offset = Vector2(200, 0)
		faro.texture_scale = 0.9
		d.luz(Vector2(lado, 84), Color(1.0, 0.12, 0.08), 0.7, 0.12, auto)
	# Luz de relleno: el alumbrado de la avenida deja leer la carrocería.
	d.luz(Vector2.ZERO, Color(0.75, 0.8, 0.95), 0.55, 1.1, auto)
	var motor: Node = escuela.sonidos.reproducir("cine_auto_motor", -4.0, 1.0, auto)
	d.camara.global_position = auto.global_position + Vector2(0, 160)
	await d.fundido(0.0, 1.6)
	var viaje := d.tween()
	viaje.tween_property(auto, "global_position:y", 2880.0, 7.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	d.decir("LALO", "Nomás me falta una firma. Una. Y ya, libre por fin.", "lalo", true)
	await d.seguir(auto, 7.6, Vector2(0, 120))
	await d.esperar_tween(viaje)
	escuela.sonidos.reproducir("cine_auto_frenado", -8.0)
	if is_instance_valid(motor): motor.queue_free()
	await d.esperar(0.9)
	escuela.sonidos.reproducir("cine_puerta_auto", -6.0)

	# --- 2. La pluma: Don Chuy en la caseta.
	var lalo := d.actor("lalo", Vector2(2770, 2900))
	lalo.animation = "left"
	await d.camara_a(Vector2(2640, 2840), 1.25, 2.2)
	d.caminar(lalo, Vector2(2735, 2880), 70.0)
	await d.decir("DON CHUY", "¡Joven! Ya van a dar las doce. A esta hora ya no entra nadie.", "chuy")
	await d.decir("LALO", "Don Chuy, nomás me falta la firma del director en mi hoja de no adeudo. Si no la entrego hoy, me dan de baja.", "lalo")
	await d.mostrar_inserto(Insertos.Hoja.new(), 3.2)
	await d.decir("DON CHUY", "El licenciado ya se fue… Pásale a Dirección y espéralo en la sala. Pero a las doce cierro y ya no abro.", "chuy")
	await d.decir("DON CHUY", "Y otra cosa, mijo: después de las doce, aquí nadie sale sin cerrar su turno.", "chuy")
	var pluma: Node2D = escuela.campana.exterior.get_node_or_null("PlumaSalida/Visual") if is_instance_valid(escuela.campana.exterior) else null
	if pluma != null:
		escuela.sonidos.reproducir("cine_pluma", -8.0)
		var sube := d.tween()
		sube.tween_property(pluma, "scale:y", 0.08, 1.6).set_trans(Tween.TRANS_SINE)
		d.al_terminar(func(): if is_instance_valid(pluma): pluma.scale.y = 1.0)
		await d.esperar_tween(sube)
	await d.caminar(lalo, Vector2(2600, 2880), 80.0)
	await d.fundido(1.0, 1.0)

	# --- 3. Sala de espera de Dirección: luces encendidas, el reloj y el sueño.
	await escuela.campana.cambiar_lugar("principal", inicio, false)
	lalo.queue_free()
	var asiento: Vector2 = inicio + Vector2(-70, -10)
	for objeto in escuela.get_node("Objetos").get_children():
		if objeto.get("titulo") == "Sofa de espera":
			asiento = objeto.global_position + Vector2(28, 6)
	var sentado := d.actor("lalo", asiento)
	sentado.animation = "crouch_down"
	sentado.frame = 0
	sentado.scale = Vector2.ONE * 0.21
	sentado.offset = Vector2(0, -160)
	var zonas_previas: Dictionary = escuela.zonas.duplicate()
	for zona in escuela.zonas:
		escuela.zonas[zona] = true
	escuela.actualizar_luces()
	ambiente.color = Color(0.36, 0.4, 0.48)
	var zumbido: Node = escuela.sonidos.reproducir("cine_zumbido_lampara", -20.0)
	d.al_terminar(func(): if is_instance_valid(zumbido): zumbido.queue_free())
	d.camara.global_position = asiento + Vector2(30, -40)
	d.camara.zoom = Vector2.ONE * 1.25
	await d.fundido(0.0, 1.4)
	await d.rotulo("23:52", "Sala de espera · Dirección escolar", 1.6, false)
	var acercar := d.tween()
	acercar.tween_property(d.camara, "zoom", Vector2.ONE * 1.85, 9.0).set_trans(Tween.TRANS_SINE)
	await d.decir("LALO", "Tres noches sin dormir por los proyectos… Cinco minutos. Nomás cierro los ojos cinco minutos.", "lalo")
	await d.ojos(true, 2.4)
	escuela.sonidos.musica("", 0.0, 2.0)
	var reloj := Insertos.Reloj.new()
	reloj.escuela = escuela
	reloj.segundos = 86393.0
	await d.ojos(false, 0.01)
	await d.mostrar_inserto(reloj, 7.6)

	# --- 4. 00:00 · El apagón avanza hacia Lalo y algo cruza el pasillo.
	await _apagon_en_ola(inicio)
	ambiente.color = Color(0.045, 0.06, 0.09)
	if is_instance_valid(zumbido): zumbido.queue_free()
	d.temblor(0.6)
	await d.esperar(0.8)
	await d.camara_a(Vector2(2880, 690), 1.15, 2.6)
	var sombra := d.actor("archivero", Vector2(3330, 672))
	sombra.modulate = Color(0.75, 0.75, 0.85, 0.0)
	d.luz(Vector2.ZERO, Color(1.0, 0.12, 0.08), 1.8, 0.95, sombra).position = Vector2(0, -90)
	d.luz(Vector2(0, -60), Color(0.5, 0.6, 0.85), 0.7, 1.0, sombra)
	var aparece := d.tween()
	aparece.tween_property(sombra, "modulate:a", 1.0, 1.2)
	escuela.sonidos.reproducir("susurro", -8.0)
	await d.caminar(sombra, Vector2(3040, 672), 55.0)
	sombra.animation = "down"
	await d.decir("EL ARCHIVERO", "…lista de asistencia… falta uno. Siempre falta uno.", "archivero")
	d.destello(Color(0.8, 0.05, 0.05), 0.6, 0.55)
	escuela.sonidos.reproducir("cine_estruendo", -6.0)
	d.temblor(0.8)
	await d.ojos(true, 0.25)
	sombra.visible = false
	d.camara.global_position = asiento + Vector2(30, -40)
	d.camara.zoom = Vector2.ONE * 1.5
	await d.ojos(false, 1.6)
	sentado.animation = "down"
	sentado.scale = Vector2.ONE * 0.26
	sentado.offset = Vector2(0, -135)
	var levantarse := d.tween()
	levantarse.tween_property(sentado, "global_position", inicio, 0.9).set_trans(Tween.TRANS_SINE)
	escuela.sonidos.efecto("linterna")
	d.luz(Vector2(0, -30), Color(0.8, 0.88, 1.0), 0.8, 0.8, sentado)
	await d.decir("LALO", "¿Qué hora es…? ¿Por qué está todo apagado? ¿Don Chuy?", "lalo")
	for zona in zonas_previas:
		escuela.zonas[zona] = zonas_previas[zona]
	escuela.modo_luz(2)
	await d.rotulo("00:00 · TURNO NOCTURNO", "Nivel 1 · Edificio principal — busca la llave maestra en Dirección", 2.6)
	jugador.position = inicio
	await d.terminar()
	reproduciendo = false


## Las lámparas se apagan de la más lejana a la más cercana, con parpadeos y chasquidos.
func _apagon_en_ola(centro: Vector2) -> void:
	var luces: Array = get_tree().get_nodes_in_group("luces_zona").filter(func(l): return l.is_visible_in_tree() and l.enabled)
	luces.sort_custom(func(a, b): return a.global_position.distance_to(centro) > b.global_position.distance_to(centro))
	escuela.sonidos.reproducir("cine_apagon", -4.0)
	var lote := maxi(1, luces.size() / 14)
	for i in range(luces.size()):
		var l: Light2D = luces[i]
		if not d.omitir and i % lote == 0:
			for parpadeo in range(2):
				l.enabled = false
				await d.esperar(0.04)
				l.enabled = true
				await d.esperar(0.05)
			escuela.sonidos.efecto("interruptor", l.global_position, -14)
		l.enabled = false
		if i % lote == 0:
			await d.esperar(0.12)
	for lampara in get_tree().get_nodes_in_group("lamparas"):
		lampara.texture = load("res://assets/sprites/lampara_apagada.png")


## Luz de luna para las tomas generales del campus: deja leer el escenario y se retira al final.
func _luz_de_luna(intensidad: float = 1.0) -> void:
	var ambiente: CanvasModulate = escuela.get_node("Ambiente")
	var previo: Color = ambiente.color
	var t := d.tween()
	t.tween_property(ambiente, "color", previo.lerp(Color(0.25, 0.29, 0.4), intensidad), 1.2)
	d.al_terminar(func(): ambiente.color = previo)


# =====================================================================================
# NIVEL 1 · Primer encuentro con el Archivero
# =====================================================================================

func primer_encuentro() -> void:
	var c: Node = escuela.campana
	if not d.disponible() or _en_curso() or c.hechos.get("cine_primer_encuentro", false):
		return
	c.hechos["cine_primer_encuentro"] = true
	reproduciendo = true
	var archivero: CharacterBody2D = escuela.archivero
	var jugador: CharacterBody2D = escuela.jugador
	await d.empezar(jugador.global_position + Vector2(0, -30), 1.3)
	escuela.sonidos.reproducir("cine_estruendo", -10.0)
	d.temblor(0.45)
	await d.camara_a(archivero.global_position + Vector2(0, -60), 1.1, 2.2)
	var brillo := d.luz(archivero.global_position + Vector2(0, -90), Color(1, 0.1, 0.06), 0.0, 0.7)
	var t := d.tween()
	t.tween_property(brillo, "energy", 1.3, 1.0)
	await d.decir("EL ARCHIVERO", "Matrícula sin firma… baja por abandono…", "archivero")
	await d.rotulo("EL ARCHIVERO", "No te ve. Te escucha. Camina, apaga la linterna y escóndete.", 1.8)
	await d.camara_a(jugador.global_position + Vector2(0, -30), 1.3, 1.2)
	await d.terminar()
	reproduciendo = false
	escuela.continuar()


# =====================================================================================
# NIVEL 2 · El patio
# =====================================================================================

func nivel_2() -> void:
	var c: Node = escuela.campana
	c.hechos["relato_etapa_2"] = true
	if not d.disponible():
		return
	reproduciendo = true
	var jugador: CharacterBody2D = escuela.jugador
	await d.empezar(jugador.global_position + Vector2(0, -30), 1.35)
	_luz_de_luna()
	escuela.sonidos.efecto("radio_estatica", Vector2.INF, -14)
	var alejar := d.tween()
	alejar.tween_property(d.camara, "zoom", Vector2.ONE * 0.62, 4.0).set_trans(Tween.TRANS_SINE)
	alejar.parallel().tween_property(d.camara, "global_position", Vector2(1250, 1950), 4.0).set_trans(Tween.TRANS_SINE)
	await d.rotulo("01:13 · EL PATIO", "Nivel 2 · Reúne las pruebas antes de que vuelva a escuchar", 2.0)
	await d.esperar_tween(alejar)
	await d.decir("DON CHUY", "Ya estás afuera. Mira el cielo: rojo, como si no quisiera amanecer. Aquí el ruido viaja lejos.", "chuy", true)
	await d.camara_a(Vector2(1380, 1990), 1.0, 1.8)
	await d.decir("DON CHUY", "Revisa la luz del andador y la toma de agua. En la banca alguien dejó una nota.", "chuy", true)
	await d.camara_a(Vector2(880, 1712), 1.05, 2.2)
	var marca := d.luz(Vector2(880, 1712), Color(0.95, 0.55, 0.25), 0.0, 0.6)
	var pulso := d.tween().set_loops(3)
	pulso.tween_property(marca, "energy", 1.1, 0.5)
	pulso.tween_property(marca, "energy", 0.2, 0.5)
	await d.decir("LA DE CÓMPUTO", "Ahí… bajo la tierra removida. Lo enterramos para que alguien lo encontrara.", "computo", true)
	await d.camara_a(Vector2(1555, 1340), 1.05, 2.2)
	await d.decir("LA PREFECTA", "Tráeme la nota y lo que enterraron. Entonces te abriré el segundo edificio.", "prefecta", true)
	var sombra := d.actor("archivero", Geo.ARCHIVERO + Vector2(-260, -40))
	sombra.modulate.a = 0.0
	d.luz(Vector2(0, -90), Color(1, 0.12, 0.08), 1.6, 0.8, sombra)
	await d.camara_a(Geo.ARCHIVERO + Vector2(-120, -60), 0.95, 1.8)
	var aparece := d.tween()
	aparece.tween_property(sombra, "modulate:a", 0.85, 0.8)
	escuela.sonidos.reproducir("susurro", -12.0)
	await d.caminar(sombra, Geo.ARCHIVERO + Vector2(40, -40), 70.0)
	var desaparece := d.tween()
	desaparece.tween_property(sombra, "modulate:a", 0.0, 0.8)
	await d.decir("DON CHUY", "Tienes unos segundos antes de que vuelva. Agáchate y no corras.", "chuy", true)
	await d.camara_a(jugador.global_position + Vector2(0, -30), 1.3, 1.6)
	await d.terminar()
	reproduciendo = false
	escuela.continuar()


# =====================================================================================
# NIVEL 3 · Cafetería y servicios
# =====================================================================================

func nivel_3() -> void:
	var c: Node = escuela.campana
	c.hechos["relato_etapa_3"] = true
	if not d.disponible():
		return
	reproduciendo = true
	var jugador: CharacterBody2D = escuela.jugador
	await d.empezar(jugador.global_position + Vector2(0, -30), 1.3)
	_luz_de_luna()
	await d.decir("LA PREFECTA", "Yo firmé que todos habían salido. Mentí. Ve: el de Talleres sabrá leer esa memoria.", "prefecta")
	var puerta: Node2D = c.exterior.get_node_or_null("PuertaSegundo") if is_instance_valid(c.exterior) else null
	await d.camara_a(Vector2(1500, 1180), 1.15, 1.8)
	if puerta != null:
		puerta.visible = true
		puerta.modulate.a = 1.0
		escuela.sonidos.efecto("puerta", puerta.global_position, -4)
		d.temblor(0.25)
		var abre := d.tween()
		abre.tween_property(puerta, "modulate:a", 0.0, 1.2)
		d.al_terminar(func(): if is_instance_valid(puerta): puerta.visible = c.etapa < 3; puerta.modulate.a = 1.0)
		await d.esperar_tween(abre)
	await d.rotulo("02:40 · CAFETERÍA Y SERVICIOS", "Nivel 3 · Recupera la grabación y arma el reporte de cierre", 2.0)
	await d.camara_a(Vector2(2100, 800), 0.9, 2.6)
	await d.decir("EL DE TALLERES", "¿Traes la USB? Yo la escondí antes de que cerraran las puertas. Tráemela a oficinas.", "talleres", true)
	await d.camara_a(Vector2(1000, 540), 0.95, 2.4)
	var hornilla := d.luz(Vector2(1060, 430), Color(1.0, 0.45, 0.15), 0.2, 0.55)
	var flama := d.tween().set_loops(4)
	flama.tween_property(hornilla, "energy", 1.0, 0.25)
	flama.tween_property(hornilla, "energy", 0.4, 0.3)
	await d.decir("LALO", "La cafetería sigue con una hornilla encendida… después de tantos años.", "lalo", true)
	await d.camara_a(Vector2(1080, 905), 1.05, 1.8)
	for golpe in range(3):
		escuela.sonidos.efecto("puerta", Vector2(1080, 905), -10)
		d.temblor(0.12)
		await d.esperar(0.55)
	await d.decir("LALO", "Tres golpes en los baños. Alguien sigue ahí dentro.", "lalo", true)
	await d.camara_a(jugador.global_position + Vector2(0, -30), 1.3, 1.8)
	await d.terminar()
	reproduciendo = false
	escuela.continuar()
	escuela.anunciar("NIVEL 3 · CAFETERÍA Y SERVICIOS", "Lleva la memoria USB al de Talleres, en oficinas.")


# =====================================================================================
# NIVEL 4 · Estacionamiento
# =====================================================================================

func nivel_4() -> void:
	var c: Node = escuela.campana
	c.hechos["relato_etapa_4"] = true
	if not d.disponible():
		return
	reproduciendo = true
	var jugador: CharacterBody2D = escuela.jugador
	await d.empezar(jugador.global_position + Vector2(0, -30), 1.3)
	await d.decir("LALO", "El reporte de cierre. Con esto Don Chuy puede abrir la pluma.", "lalo")
	await d.fundido(1.0, 0.6)
	_luz_de_luna(0.8)
	d.camara.global_position = Vector2(1900, 2440)
	d.camara.zoom = Vector2.ONE * 1.0
	var reja: Node2D = c.exterior.get_node_or_null("RejaParking") if is_instance_valid(c.exterior) else null
	if reja != null:
		reja.visible = true
		reja.modulate.a = 1.0
		d.al_terminar(func(): if is_instance_valid(reja): reja.visible = c.etapa < 4; reja.modulate.a = 1.0)
	await d.fundido(0.0, 0.8)
	await d.rotulo("04:55 · ESTACIONAMIENTO", "Nivel 4 · Lleva el reporte a Don Chuy y cruza la salida", 1.6)
	if reja != null:
		escuela.sonidos.efecto("metal", reja.global_position, -4)
		var abre := d.tween()
		abre.tween_property(reja, "modulate:a", 0.0, 1.0)
		await d.esperar_tween(abre)
	await d.camara_a(Vector2(1640, 2700), 0.7, 2.2)
	# Las alarmas de los autos se encienden en ola: así sonarán si los rozas.
	var autos: Array = []
	for nodo in c.exterior.get_children():
		if nodo.get_script() == preload("res://src/world/alarma_auto.gd"):
			autos.append(nodo)
	autos.sort_custom(func(a, b): return a.global_position.x < b.global_position.x)
	for auto in autos:
		var destello := d.luz(auto.global_position, Color(1.0, 0.55, 0.15), 0.0, 0.5)
		var t := d.tween().set_loops(3)
		t.tween_property(destello, "energy", 1.4, 0.15)
		t.tween_property(destello, "energy", 0.0, 0.2)
		await d.esperar(0.12)
	escuela.sonidos.efecto("alarma", Vector2.INF, -18)
	var sombra := d.actor("archivero", Vector2(1450, 2760))
	sombra.modulate.a = 0.0
	d.luz(Vector2(0, -90), Color(1, 0.08, 0.05), 1.4, 0.6, sombra)
	var aparece := d.tween()
	aparece.tween_property(sombra, "modulate:a", 1.0, 0.5)
	escuela.sonidos.reproducir("cine_estruendo", -10.0)
	d.temblor(0.4)
	await d.caminar(sombra, Vector2(1820, 2760), 160.0)
	await d.decir("EL ARCHIVERO", "Nadie sale con pendientes.", "archivero")
	var desaparece := d.tween()
	desaparece.tween_property(sombra, "modulate:a", 0.0, 0.5)
	await d.camara_a(Vector2(2470, 2760), 1.1, 2.0)
	await d.decir("DON CHUY", "Ya tienes el reporte. Él también lo sabe: ahora viene más rápido. No roces los autos.", "chuy", true)
	await d.decir("DON CHUY", "Si traes el Sello Roto y no has perdido la cabeza, podemos sacar a los demás también. Tú decides.", "chuy", true)
	await d.rotulo("DOS FINALES", "Cierre de turno: entrega el reporte · Liberación: USB + Sello Roto + cordura 50 o más", 2.4)
	await d.fundido(1.0, 0.5)
	d.camara.global_position = jugador.global_position + Vector2(0, -30)
	d.camara.zoom = Vector2.ONE * 1.3
	await d.fundido(0.0, 0.6)
	await d.terminar()
	reproduciendo = false
	escuela.continuar()
	escuela.anunciar("NIVEL 4 · ESTACIONAMIENTO", "Lleva el reporte a Don Chuy en la caseta. Evita rozar los autos.")


# =====================================================================================
# DECISIÓN FINAL en la caseta (la elección se muestra con decision_final.gd)
# =====================================================================================

func previa_decision() -> void:
	if not d.disponible():
		return
	reproduciendo = true
	var jugador: CharacterBody2D = escuela.jugador
	await d.empezar(jugador.global_position + Vector2(0, -30), 1.3)
	await d.camara_a(Vector2(2470, 2760), 1.6, 1.6)
	await d.decir("DON CHUY", "Seis años, mijo. Seis años escribiendo «sin novedades» en esta bitácora.", "chuy")
	await d.decir("DON CHUY", "Tu turno termina aquí. Lo que pase con los demás… eso lo decides tú.", "chuy")
	await d.terminar(false)
	reproduciendo = false


# =====================================================================================
# FINALES · A: cierre de turno (escape) · B: liberación de los Ecos
# =====================================================================================

func final(liberado: bool) -> void:
	if not d.disponible():
		return
	reproduciendo = true
	var jugador: CharacterBody2D = escuela.jugador
	var ambiente: CanvasModulate = escuela.get_node("Ambiente")
	await d.empezar(jugador.global_position + Vector2(0, -30), 1.2)
	escuela.sonidos.musica("musica_final", -12.0, 4.0)
	jugador.visible = false
	d.al_terminar(func(): jugador.visible = true)
	var lalo := d.actor("lalo", jugador.global_position)
	var acompanantes: Array[Sprite2D] = []
	if liberado:
		escuela.sonidos.reproducir("final_ecos_coro", -10.0)
		var retratos := ["eco_computo.png", "eco_prefecta.png", "eco_taller.png"]
		for i in range(retratos.size()):
			var eco := Sprite2D.new()
			eco.texture = load("res://assets/sprites/" + retratos[i])
			eco.scale = Vector2.ONE * (70.0 / eco.texture.get_height())
			eco.offset = Vector2(0, -eco.texture.get_height() * 0.5)
			eco.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			var unshaded := CanvasItemMaterial.new()
			unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			eco.material = unshaded
			eco.modulate = Color(0.75, 1.0, 0.92, 0.0)
			eco.z_index = 6
			escuela.add_child(eco)
			eco.global_position = jugador.global_position + Vector2(-70 - i * 46, -24 + (i % 2) * 40)
			d.al_terminar(eco.queue_free)
			acompanantes.append(eco)
			var aparece := d.tween()
			aparece.tween_property(eco, "modulate:a", 0.85, 1.4)
			d.luz(Vector2(0, -35), Color(0.6, 1.0, 0.9), 0.6, 0.35, eco)
		await d.decir("LALO", "Voy a decir sus nombres en voz alta, los que el Archivero borró. Ya nadie se queda en turno.", "lalo")
	else:
		await d.decir("LALO", "Turno cerrado. No miro atrás.", "lalo")
	# Lalo (y los Ecos) cruzan hacia la avenida mientras amanece.
	var destino := jugador.global_position + Vector2(420, 0)
	var cielo := d.tween().set_parallel(true)
	cielo.tween_property(ambiente, "color", Color(1.0, 0.8, 0.66), 5.5).set_trans(Tween.TRANS_SINE)
	cielo.tween_property(escuela.oscuridad, "modulate:a", 0.15, 5.5)
	d.al_terminar(func(): escuela.oscuridad.modulate.a = 1.0)
	escuela.sonidos.reproducir("final_amanecer", -10.0)
	d.luz(destino + Vector2(300, -200), Color(1.0, 0.75, 0.45), 0.0, 4.0)
	for eco in acompanantes:
		var avanza := d.tween()
		avanza.tween_property(eco, "global_position", destino + Vector2(randf_range(-40, 40), randf_range(-50, 50)), 6.5)
		avanza.parallel().tween_property(eco, "modulate:a", 0.0, 7.0).set_delay(2.5)
	var cam := d.tween()
	cam.tween_property(d.camara, "zoom", Vector2.ONE * 0.8, 8.0).set_trans(Tween.TRANS_SINE)
	await d.caminar(lalo, destino, 62.0)
	if liberado:
		var acta := Insertos.Acta.new()
		acta.escuela = escuela
		await d.mostrar_inserto(acta, 6.0)
	await d.rotulo("AMANECER · 06:12", "FINAL B · LIBERACIÓN" if liberado else "FINAL A · CIERRE DE TURNO", 2.6)
	await d.fundido(1.0, 1.6)
	ambiente.color = Color(0.045, 0.06, 0.09)
	await d.terminar(true)
	reproduciendo = false
