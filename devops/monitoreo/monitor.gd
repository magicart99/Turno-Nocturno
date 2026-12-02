extends Node
## Monitoreo del videojuego (Autoload «Monitor»).
##
## - Métricas cada segundo: FPS, tiempo de cuadro, RAM, VRAM, llamadas de dibujo y objetos.
## - Registro estructurado JSON Lines en user://logs/turno_AAAA-MM-DD.jsonl (un evento por línea).
## - Trazas: cada error o advertencia del motor/GDScript se guarda con archivo, línea, función,
##   escena, nivel y la pila de llamadas de GDScript (Logger de Godot 4.5+).
## - Sesiones libres de cierre inesperado: una bandera marca la sesión abierta; si al iniciar
##   sigue ahí, la sesión anterior se cerró de forma inesperada (crash).
## - F3 muestra u oculta el panel de rendimiento en pantalla.
##
## Indicadores (SLI) que alimenta: % de tiempo a 60 FPS o más, FPS promedio y mínimo,
## memoria pico, tiempo de carga de escena y % de sesiones sin cierre inesperado.

const CARPETA := "user://logs/"
const BANDERA := "user://logs/sesion_abierta.flag"
const ESTADISTICAS := "user://logs/estadisticas.cfg"
const OBJETIVO_FPS := 60.0

var archivo_log := ""
var sesion := ""
var inicio_ms := 0
var _mutex := Mutex.new()
var _registrador: RefCounted

# Acumuladores de rendimiento de la sesión.
var muestras := 0
var muestras_objetivo := 0
var suma_fps := 0.0
var fps_min := INF
var memoria_pico := 0.0
var _reloj := 0.0
var _reloj_resumen := 0.0
var _fps_ventana: Array[float] = []

var panel: CanvasLayer
var etiqueta: Label


class Registrador extends Logger:
	## Recibe errores y advertencias del motor en cualquier hilo y los manda al monitor.
	var monitor: Node

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		var pila: Array[String] = []
		for bt in script_backtraces:
			if bt != null:
				pila.append(bt.format())
		var tipos := ["ERROR", "ADVERTENCIA", "ERROR_SCRIPT", "ERROR_SHADER"]
		monitor.call_deferred("registrar", "traza", {
			"tipo": tipos[clampi(error_type, 0, 3)],
			"mensaje": rationale if rationale != "" else code,
			"codigo": code, "archivo": file, "linea": line, "funcion": function,
			"pila_gdscript": "\n".join(pila),
		})

	func _log_message(message: String, error: bool) -> void:
		if error:
			monitor.call_deferred("registrar", "mensaje_error", {"mensaje": message.strip_edges()})


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	inicio_ms = Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CARPETA))
	var fecha := Time.get_datetime_string_from_system(false, true).replace(":", "-")
	sesion = "%s_%04d" % [fecha.replace(" ", "_"), randi() % 10000]
	archivo_log = CARPETA + "turno_%s.jsonl" % fecha.substr(0, 10)
	var previa_abierta := FileAccess.file_exists(BANDERA)
	var stats := ConfigFile.new()
	stats.load(ESTADISTICAS)
	var sesiones := int(stats.get_value("sesiones", "total", 0))
	var caidas := int(stats.get_value("sesiones", "cierres_inesperados", 0))
	if previa_abierta:
		caidas += 1
	sesiones += 1
	stats.set_value("sesiones", "total", sesiones)
	stats.set_value("sesiones", "cierres_inesperados", caidas)
	stats.save(ESTADISTICAS)
	var bandera := FileAccess.open(BANDERA, FileAccess.WRITE)
	if bandera: bandera.store_string(sesion)
	registrar("sesion_inicio", {
		"version": str(ProjectSettings.get_setting("application/config/version", "dev")),
		"godot": Engine.get_version_info().string,
		"so": OS.get_name() + " " + OS.get_version(),
		"cpu": OS.get_processor_name(), "nucleos": OS.get_processor_count(),
		"gpu": RenderingServer.get_video_adapter_name(),
		"renderizador": str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")),
		"resolucion": str(DisplayServer.screen_get_size()) if DisplayServer.get_name() != "headless" else "headless",
		"sesion_anterior_inesperada": previa_abierta,
		"sesiones_totales": sesiones,
		"porcentaje_sin_crash": libres_de_crash(sesiones, caidas),
	})
	_registrador = Registrador.new()
	_registrador.monitor = self
	OS.add_logger(_registrador)
	_crear_panel()


func libres_de_crash(sesiones: int, caidas: int) -> float:
	return 100.0 if sesiones <= 0 else snappedf(100.0 * (sesiones - caidas) / sesiones, 0.01)


## Escribe un evento en el registro JSON Lines. Seguro para llamarse desde cualquier sistema.
func registrar(tipo: String, datos: Dictionary = {}) -> void:
	var evento := {"t": Time.get_datetime_string_from_system(false, true), "ms": Time.get_ticks_msec() - inicio_ms, "sesion": sesion, "evento": tipo}
	evento.merge(_contexto(), false)
	evento.merge(datos, true)
	_mutex.lock()
	var f := FileAccess.open(archivo_log, FileAccess.READ_WRITE if FileAccess.file_exists(archivo_log) else FileAccess.WRITE)
	if f:
		f.seek_end()
		f.store_line(JSON.stringify(evento))
	_mutex.unlock()


## Contexto de juego para ubicar cada evento: escena, lugar, nivel y estado.
func _contexto() -> Dictionary:
	var arbol := get_tree()
	if arbol == null or arbol.current_scene == null:
		return {}
	var escena := arbol.current_scene
	var c: Dictionary = {"escena": escena.scene_file_path}
	var campana: Variant = escena.get("campana")
	if campana != null:
		c["lugar"] = campana.lugar
		c["nivel"] = campana.etapa
	return c


func _process(delta: float) -> void:
	var fps := Engine.get_frames_per_second()
	_reloj += delta
	_reloj_resumen += delta
	if _reloj >= 1.0:
		_reloj = 0.0
		muestras += 1
		suma_fps += fps
		if fps >= OBJETIVO_FPS - 1.0: muestras_objetivo += 1
		if muestras > 3: fps_min = minf(fps_min, fps)   # se ignoran los primeros segundos de carga
		var memoria := Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
		memoria_pico = maxf(memoria_pico, memoria)
		_fps_ventana.append(fps)
		if is_instance_valid(etiqueta) and panel.visible:
			etiqueta.text = texto_panel(fps, memoria)
	if _reloj_resumen >= 30.0:
		_reloj_resumen = 0.0
		registrar("metricas", metricas())
		_fps_ventana.clear()


func metricas() -> Dictionary:
	var promedio := suma_fps / maxf(1.0, muestras)
	return {
		"fps_actual": Engine.get_frames_per_second(),
		"fps_promedio_sesion": snappedf(promedio, 0.1),
		"fps_minimo_sesion": 0.0 if fps_min == INF else fps_min,
		"porcentaje_60fps": snappedf(100.0 * muestras_objetivo / maxf(1.0, muestras), 0.1),
		"cuadro_ms": snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.01),
		"fisica_ms": snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.01),
		"ram_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1),
		"ram_pico_mb": snappedf(memoria_pico, 0.1),
		"vram_mb": snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1),
		"llamadas_dibujo": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"objetos": Performance.get_monitor(Performance.OBJECT_COUNT),
		"nodos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
	}


func texto_panel(fps: float, memoria: float) -> String:
	var m := metricas()
	return "MONITOR · F3\nFPS %d  (prom %.0f · mín %.0f)\n≥60 FPS: %.1f %% del tiempo\nCuadro %.2f ms · Física %.2f ms\nRAM %.1f MB (pico %.1f) · VRAM %.1f MB\nDibujo %d llamadas · %d nodos\nRegistro: %s" % [
		fps, m.fps_promedio_sesion, m.fps_minimo_sesion, m.porcentaje_60fps, m.cuadro_ms, m.fisica_ms,
		memoria, m.ram_pico_mb, m.vram_mb, m.llamadas_dibujo, m.nodos, ProjectSettings.globalize_path(archivo_log)]


func _crear_panel() -> void:
	panel = CanvasLayer.new()
	panel.layer = 100
	panel.visible = false
	add_child(panel)
	var fondo := PanelContainer.new()
	fondo.position = Vector2(14, 470)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0, 0, 0, 0.72)
	estilo.set_content_margin_all(10)
	estilo.border_color = Color("3fd08a")
	estilo.border_width_left = 3
	fondo.add_theme_stylebox_override("panel", estilo)
	panel.add_child(fondo)
	etiqueta = Label.new()
	etiqueta.add_theme_font_override("font", preload("res://assets/fuentes/VT323-Regular.ttf"))
	etiqueta.add_theme_font_size_override("font_size", 19)
	etiqueta.add_theme_color_override("font_color", Color("b6f5cf"))
	fondo.add_child(etiqueta)


func _input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_F3:
		panel.visible = not panel.visible
		registrar("panel_monitor", {"visible": panel.visible})


func _exit_tree() -> void:
	var resumen := metricas()
	resumen["duracion_s"] = int((Time.get_ticks_msec() - inicio_ms) / 1000.0)
	registrar("sesion_fin", resumen)
	if _registrador != null:
		OS.remove_logger(_registrador)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(BANDERA))
