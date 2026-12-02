extends RefCounted
## Insertos de primer plano para las cinemáticas. Se dibujan con código y tipografía:
## no dependen de imágenes nuevas y se ven nítidos a cualquier resolución.

const F_MAQUINA = preload("res://assets/fuentes/SpecialElite-Regular.ttf")
const F_TEXTO = preload("res://assets/fuentes/Barlow-Regular.ttf")


## Reloj de pared en primer plano. Avanza de `inicio` a `fin` segundos del día.
class Reloj extends Control:
	var segundos := 86390.0
	var fin := 86400.0
	var velocidad := 1.0
	var escuela: Node
	var _ultimo := -1

	func _init() -> void:
		size = Vector2(1280, 720)

	func _process(delta: float) -> void:
		segundos = minf(fin, segundos + delta * velocidad)
		var entero := int(segundos)
		if entero != _ultimo:
			_ultimo = entero
			if is_instance_valid(escuela):
				escuela.sonidos.reproducir("cine_campanada" if entero >= 86400 else "cine_reloj_tic", -6.0 if entero >= 86400 else -10.0)
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var r := 230.0
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.025, 0.035, 0.92))
		draw_circle(c + Vector2(8, 12), r + 18, Color(0, 0, 0, 0.6))
		draw_circle(c, r + 18, Color("2b2f33"))
		draw_circle(c, r, Color("d9d3c2"))
		draw_arc(c, r - 4, 0, TAU, 96, Color("9b9483"), 3.0)
		for i in range(60):
			var a := TAU * i / 60.0
			var largo := 26.0 if i % 5 == 0 else 10.0
			var dir := Vector2(sin(a), -cos(a))
			draw_line(c + dir * (r - 14), c + dir * (r - 14 - largo), Color("26292b"), 6.0 if i % 5 == 0 else 2.0)
		for h in range(1, 13):
			var a := TAU * h / 12.0
			var p := c + Vector2(sin(a), -cos(a)) * (r - 66) - Vector2(40, -13)
			draw_string(F_MAQUINA, p, str(h), HORIZONTAL_ALIGNMENT_CENTER, 80, 34, Color("1d1f21"))
		draw_string(F_MAQUINA, c + Vector2(-90, 70), "UT · ARCHIVO", HORIZONTAL_ALIGNMENT_CENTER, 180, 16, Color("6b6555"))
		var s := fmod(segundos, 60.0)
		var m := fmod(segundos / 60.0, 60.0)
		var hrs := fmod(segundos / 3600.0, 12.0)
		_manecilla(c, TAU * hrs / 12.0, r * 0.5, 12.0, Color("161819"))
		_manecilla(c, TAU * m / 60.0, r * 0.78, 8.0, Color("161819"))
		_manecilla(c, TAU * floorf(s) / 60.0, r * 0.86, 3.0, Color("b8302a"))
		draw_circle(c, 12, Color("b8302a"))
		# Reflejo del cristal.
		draw_arc(c, r - 30, -2.4, -1.4, 32, Color(1, 1, 1, 0.12), 18.0)

	func _manecilla(c: Vector2, a: float, largo: float, ancho: float, color: Color) -> void:
		var dir := Vector2(sin(a), -cos(a))
		draw_line(c - dir * 18, c + dir * largo, color, ancho, true)


## Hoja de no adeudo con la firma pendiente del director.
class Hoja extends Control:
	var firmada := false

	func _init() -> void:
		size = Vector2(1280, 720)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.025, 0.035, 0.9))
		draw_set_transform(Vector2(640, 360), -0.035, Vector2.ONE)
		var hoja := Rect2(-250, -320, 500, 640)
		draw_rect(Rect2(hoja.position + Vector2(10, 14), hoja.size), Color(0, 0, 0, 0.55))
		draw_rect(hoja, Color("e9e2cf"))
		draw_rect(hoja.grow(-14), Color("c9bfa6"), false, 1.0)
		var tinta := Color("2a2722")
		var y := -280.0
		draw_string(F_MAQUINA, Vector2(-220, y), "UNIVERSIDAD TECNOLÓGICA", HORIZONTAL_ALIGNMENT_LEFT, 440, 20, tinta)
		draw_string(F_MAQUINA, Vector2(-220, y + 24), "Campus Montemorelos · Servicios Escolares", HORIZONTAL_ALIGNMENT_LEFT, 440, 13, Color("5a5446"))
		draw_line(Vector2(-220, y + 38), Vector2(220, y + 38), tinta, 2.0)
		draw_string(F_MAQUINA, Vector2(-220, y + 78), "HOJA DE NO ADEUDO", HORIZONTAL_ALIGNMENT_CENTER, 440, 26, tinta)
		draw_string(F_MAQUINA, Vector2(-220, y + 104), "Cierre del cuatrimestre septiembre–diciembre 2026", HORIZONTAL_ALIGNMENT_CENTER, 440, 13, Color("5a5446"))
		draw_string(F_MAQUINA, Vector2(-220, y + 150), "Alumno: LALO        Matrícula: 2026-0418", HORIZONTAL_ALIGNMENT_LEFT, 440, 15, tinta)
		var filas := [["Biblioteca", true], ["Laboratorio de cómputo", true], ["Taller", true], ["Prefectura", true], ["Caja", true], ["Firma del Director", false]]
		for i in range(filas.size()):
			var fy := y + 200 + i * 44
			draw_string(F_MAQUINA, Vector2(-220, fy), str(filas[i][0]), HORIZONTAL_ALIGNMENT_LEFT, 280, 16, tinta)
			draw_line(Vector2(70, fy + 4), Vector2(220, fy + 4), Color("8a8270"), 1.0)
			if filas[i][1]:
				draw_string(F_MAQUINA, Vector2(110, fy - 2), "✓ sello", HORIZONTAL_ALIGNMENT_LEFT, 100, 16, Color("2e4f86"))
		# Sello rojo de pendiente, inclinado.
		draw_set_transform(Vector2(640 + 95, 360 + 210), 0.22, Vector2.ONE)
		var sello := Color("b3262a") if not firmada else Color("2e6b3a")
		draw_rect(Rect2(-110, -34, 220, 68), sello, false, 5.0)
		draw_string(F_MAQUINA, Vector2(-110, 12), "PENDIENTE" if not firmada else "LIBERADO", HORIZONTAL_ALIGNMENT_CENTER, 220, 34, sello)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Acta de alumnos: los estados cambian de BAJA a EGRESADO uno por uno (final de liberación).
class Acta extends Control:
	var nombres: Array[String] = ["La de Cómputo", "El de Talleres", "La Prefecta", "Alumno sin nombre 0907", "Alumna sin nombre 1123", "Lalo"]
	var avance := 0.0
	var escuela: Node
	var _ultimo := -1

	func _init() -> void:
		size = Vector2(1280, 720)

	func _process(delta: float) -> void:
		avance += delta * 1.25
		var n := int(avance)
		if n != _ultimo and n <= nombres.size():
			_ultimo = n
			if n > 0 and is_instance_valid(escuela):
				escuela.sonidos.efecto("sello", Vector2.INF, -10)
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.025, 0.035, 0.9))
		var hoja := Rect2(290, 70, 700, 580)
		draw_rect(Rect2(hoja.position + Vector2(10, 14), hoja.size), Color(0, 0, 0, 0.5))
		draw_rect(hoja, Color("e6dfcb"))
		var tinta := Color("2a2722")
		draw_string(F_MAQUINA, Vector2(330, 130), "ARCHIVO GENERAL · LISTA DE ASISTENCIA", HORIZONTAL_ALIGNMENT_LEFT, 620, 22, tinta)
		draw_line(Vector2(330, 146), Vector2(950, 146), tinta, 2.0)
		for i in range(nombres.size()):
			var y := 200.0 + i * 70.0
			draw_string(F_MAQUINA, Vector2(330, y), nombres[i], HORIZONTAL_ALIGNMENT_LEFT, 380, 20, tinta)
			var cambiado := avance >= i + 1
			var estado := "EGRESADO" if cambiado else "BAJA POR ABANDONO"
			var color := Color("2e6b3a") if cambiado else Color("b3262a")
			draw_string(F_MAQUINA, Vector2(700, y), estado, HORIZONTAL_ALIGNMENT_LEFT, 260, 18, color)
