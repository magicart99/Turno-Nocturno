extends SceneTree
## Regresión v18: cinemáticas, decisión final, puntaje/intentos, audio personalizable,
## iluminación dinámica, velocidades del Archivero y monitoreo.
## Uso: godot --headless --path . -s tests/probar_v18_cinematicas.gd

var fallos := 0
var lineas: Array[String] = []


func check(condicion: bool, texto: String) -> void:
	var linea := ("OK: " if condicion else "FALLO: ") + texto
	print(linea)
	lineas.append(linea)
	if not condicion:
		fallos += 1


func esperar(cuadros: int = 2) -> void:
	for i in range(cuadros):
		await process_frame
		await physics_frame


func _initialize() -> void:
	call_deferred("ejecutar")


func ejecutar() -> void:
	set_meta("entrada_turno", "nuevo")
	var e: Node2D = load("res://scenes/escuela.tscn").instantiate()
	root.add_child(e)
	current_scene = e
	await esperar(6)
	await create_timer(2.6).timeout   # acercamiento de cámara del inicio (2.2 s)
	var c: Node = e.campana

	# --- Cinemáticas: existen, no bloquean sin ventana y no cambian el estado de campaña.
	check(is_instance_valid(e.cine) and e.cine.d != null, "Director de cinemáticas creado")
	check(e.partida_iniciada and e.jugando, "La intro no bloquea una partida nueva en modo headless")
	check(c.lugar == "principal" and e.jugador.position == Vector2(2112, 1120), "La intro termina en la sala de espera de Dirección")
	var etapa_antes: int = c.etapa
	await e.cine.nivel_2()
	await e.cine.nivel_3()
	await e.cine.nivel_4()
	check(c.etapa == etapa_antes, "Las cinemáticas de nivel son solo de presentación")
	check(c.hechos.get("relato_etapa_2", false) and c.hechos.get("relato_etapa_4", false), "Las cinemáticas marcan su radio para no repetirla")

	# --- Insertos y créditos se construyen sin errores.
	var Insertos = load("res://src/cinematics/insertos.gd")
	for clase in [Insertos.Reloj, Insertos.Hoja, Insertos.Acta]:
		var inserto: Control = clase.new()
		check(inserto.size == Vector2(1280, 720), "Inserto %s a pantalla completa" % inserto.get_class())
		inserto.free()
	var creditos: CanvasLayer = load("res://src/ui/creditos.gd").new()
	e.add_child(creditos)
	await esperar()
	var texto_creditos := ""
	for l in creditos.lista.get_children():
		if l is Label: texto_creditos += l.text + "\n"
	for nombre in ["Juan Pablo Cavazos Silva", "Alan Ernesto Zamora Hernández", "Gerardo Jesús Berlanga Espinosa", "Alejandro de Ochoa Moreno"]:
		check(nombre in texto_creditos, "Créditos incluyen a " + nombre)
	check("CC0" in texto_creditos and "Open Font License" in texto_creditos, "Créditos incluyen licencias de terceros")
	creditos.queue_free()

	# --- Decisión final: requisitos del GDD 3.5 y tarjeta bloqueada.
	c.hechos["archivo_enterrado"] = true
	e.jugador.cordura = 40.0
	if not e.jugador.inventario.has("Sello roto"): e.jugador.inventario.append("Sello roto")
	check(not c.requisitos_liberacion_cumplidos(), "Con cordura 40 la liberación no está disponible")
	e.jugador.cordura = 80.0
	check(c.requisitos_liberacion_cumplidos(), "USB + Sello Roto + cordura 80 habilitan la liberación")
	var pantalla: CanvasLayer = load("res://src/ui/decision_final.gd").new()
	pantalla.requisitos = c.requisitos_liberacion()
	pantalla.liberacion_disponible = false
	e.add_child(pantalla)
	await esperar()
	var elegido: Array = [-99]
	pantalla.elegido.connect(func(i: int): elegido[0] = i)
	pantalla.seleccion = 1
	pantalla._confirmar()
	await esperar(3)
	check(elegido[0] == -99 and not pantalla.cerrado, "Final B bloqueado no se puede confirmar")
	pantalla.seleccion = 0
	pantalla._confirmar()
	await create_timer(0.6).timeout
	check(elegido[0] == 0, "Final A se confirma desde la pantalla de decisión")

	# --- Cómputo: la opción del GDD apaga el monitor.
	c.hechos.erase("computo")
	c.mostrar_puzzle()
	var botones: Array[Button] = []
	for n in e.interfaz.columna.get_children():
		if n is Button: botones.append(n)
	check(botones.size() >= 1 and botones[0].text == "Apagar el monitor y ayudarla", "La de Cómputo ofrece «Apagar el monitor y ayudarla» (GDD 3.1)")
	botones[0].pressed.emit()
	await esperar()
	check(c.hechos.get("computo", false), "Apagar el monitor completa la ayuda a la de Cómputo")

	# --- Puntaje, calificación e intentos.
	var Puntaje = load("res://src/core/puntaje.gd")
	var antes: int = Puntaje.total(e)
	e.sumar_intento()
	check(e.intentos == 1 and Puntaje.total(e) <= antes, "Un intento fallido se registra y resta puntaje")
	c.final_liberado = true
	var con_final: int = Puntaje.total(e, true)
	check(con_final >= Puntaje.BASE_LIBERACION - 1000, "El final B suma su bono")
	check(Puntaje.calificacion(0) == 5.0 and Puntaje.calificacion(99999) == 10.0, "Calificación acotada entre 5.0 y 10.0")
	c.final_liberado = false

	# --- Velocidades únicas del Archivero por nivel (GDD 13, prioridad alta).
	for etapa in [1, 2, 3, 4]:
		c.etapa = etapa
		e.archivero.construir_rutas()
		var tabla: Array = e.archivero.VELOCIDADES[etapa]
		check(e.archivero.velocidad_patrulla == tabla[0] and e.archivero.velocidad_busqueda == tabla[1], "Nivel %d usa la tabla de velocidades" % etapa)
	check(e.archivero.VELOCIDADES[4][1] < 205.0, "Correr (205 px/s) siempre supera la persecución")
	c.etapa = 1

	# --- Audio: catálogo con respaldo y espacios personalizados.
	var Catalogo = load("res://src/audio/catalogo_audio.gd")
	for clave in ["cine_auto_motor", "musica_intro", "cine_campanada", "final_amanecer"]:
		check(ResourceLoader.exists(Catalogo.ruta(clave)), "Audio con respaldo: " + clave)
	check(Catalogo.personalizado("no_existe_jamas") == "", "Sin archivo propio se usa el respaldo")
	check(FileAccess.file_exists("res://assets/audio/personalizados/LEEME.md"), "Guía de espacios de audio presente")

	# --- Iluminación dinámica: el parpadeo siempre restaura la energía base.
	var luces := e.get_tree().get_nodes_in_group("luces_zona")
	var ilum: Node = null
	for hijo in e.get_children():
		if hijo.get_script() == load("res://src/world/iluminacion_dinamica.gd"): ilum = hijo
	check(ilum != null and not luces.is_empty(), "Iluminación dinámica activa")
	if ilum != null:
		var luz: Light2D = luces[0]
		ilum.parpadeando[luz] = 0.05
		e.jugando = true
		await create_timer(0.3).timeout
		check(is_equal_approx(luz.energy, float(luz.get_meta("energia_base", 0.6))) or ilum.atenuadas.has(luz), "Tras parpadear, la lámpara vuelve a su energía base")

	# --- Monitoreo: autoload, registro y métricas.
	var monitor := root.get_node_or_null("Monitor")
	check(monitor != null, "Autoload Monitor registrado")
	if monitor != null:
		monitor.registrar("prueba_v18", {"ok": true})
		check(FileAccess.file_exists(monitor.archivo_log), "Registro JSON Lines creado en user://logs")
		var m: Dictionary = monitor.metricas()
		check(m.has("fps_promedio_sesion") and m.has("ram_mb") and m.has("porcentaje_60fps"), "Métricas de FPS, RAM y % a 60 FPS disponibles")
	check(ProjectSettings.get_setting("application/config/version", "") != "", "Versión semántica declarada en project.godot")

	# --- Ronda de ajustes v18.1: HUD limpio, táctil, tienda, monedas, cordura y voces.
	e.jugando = true
	e.interfaz.estado_fijo = false
	e.interfaz.estado_temporal = 0.0
	e.interfaz.cordura_previa = e.jugador.cordura
	e.interfaz.alerta_espera = 99.0
	await create_timer(0.6).timeout
	check(e.interfaz.hud_estado.modulate.a < 0.05, "Las barras de estado no ocupan la pantalla por defecto")
	e.interfaz.alternar_estado()
	await create_timer(0.5).timeout
	check(e.interfaz.hud_estado.modulate.a > 0.9, "H / cruceta arriba muestra las barras de estado")
	e.interfaz.alternar_estado()
	check(InputMap.has_action("estado") and InputMap.has_action("apuntar_derecha"), "Acciones de estado y apuntado táctil registradas")
	var tactil: Node = null
	for hijo in e.get_children():
		if hijo.get_script() == load("res://src/ui/controles_tactiles.gd"): tactil = hijo
	check(tactil != null and tactil.botones.get_child_count() == 9, "Controles táctiles con stick y nueve botones")
	var Productos = load("res://src/world/productos_cafeteria.gd")
	var nombres: String = " ".join(PackedStringArray(Productos.PRODUCTOS.keys()))
	check(not ("Sabritas" in nombres or "Coca" in nombres or "Gamesa" in nombres), "Productos de la cafetería sin marcas comerciales")
	check(not FileAccess.file_exists("res://src/world/contacto_productos.gd"), "La tienda ya no se abre por contacto")
	check(not ResourceLoader.exists("res://assets/audio/sintetizados/voz_lalo_a.wav"), "Sin voces de personajes")
	var Geo = load("res://src/world/geometria_campus.gd")
	if not is_instance_valid(c.exterior): await c.cambiar_lugar("campus", Geo.ENTRADA, false)
	var monedas_fuera := 0
	for punto in get_nodes_in_group("puntos_campana"):
		if str(punto.get("clave")).begins_with("moneda_") and not "principal" in str(punto.get("clave")) and (Geo.ESTACIONAMIENTO.has_point(punto.global_position) or punto.global_position.x > 2300):
			monedas_fuera += 1
	check(monedas_fuera == 0, "Ninguna moneda en el estacionamiento ni junto a la caseta")
	c.interactuar("tienda")
	await esperar(3)
	check(e.interfaz.menu_actual == "tienda", "El botón de interactuar abre la tienda")
	e.continuar()
	await c.cambiar_lugar("principal", Vector2(2112, 1120), false)
	e.jugando = true
	e.jugador.cordura = 0.0
	await create_timer(0.4).timeout
	check(e.jugando and e.interfaz.menu_actual != "muerte", "Cordura en cero no es derrota (GDD 5.3)")
	e.jugador.cordura = 80.0

	lineas.append("RESULTADO: %d fallos" % fallos)
	print("RESULTADO: %d fallos" % fallos)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/qa"))
	var salida := FileAccess.open("res://docs/qa/pruebas_v18_cinematicas.txt", FileAccess.WRITE)
	if salida: salida.store_string("\n".join(lineas))
	quit(1 if fallos > 0 else 0)
