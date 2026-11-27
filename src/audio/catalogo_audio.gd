extends RefCounted
## Catálogo de audio con espacios para reemplazo.
##
## Cada clave tiene un archivo de respaldo que ya viene con el juego. Si el equipo de audio
## coloca un archivo con el mismo nombre en `assets/audio/personalizados/` (WAV, OGG o MP3),
## el juego lo usa en su lugar sin tocar código. Ejemplo: `personalizados/paso.wav` sustituye
## los pasos interiores y `personalizados/cine_auto_motor.ogg` sustituye el motor de la intro.
## La lista completa de espacios está en assets/audio/personalizados/LEEME.md.

const PERSONALIZADOS := "res://assets/audio/personalizados/"
const SINTETIZADOS := "res://assets/audio/sintetizados/"
const EXTENSIONES := ["wav", "ogg", "mp3"]

## Claves nuevas (cinemáticas, voces, música). Las de juego ya existentes las carga sonidos.gd.
const RESPALDOS := {
	"cine_auto_motor": SINTETIZADOS + "cine_auto_motor.wav",
	"cine_auto_frenado": SINTETIZADOS + "cine_auto_frenado.wav",
	"cine_puerta_auto": SINTETIZADOS + "cine_puerta_auto.wav",
	"cine_pluma": SINTETIZADOS + "cine_pluma.wav",
	"cine_reloj_tic": SINTETIZADOS + "cine_reloj_tic.wav",
	"cine_campanada": SINTETIZADOS + "cine_campanada.wav",
	"cine_apagon": SINTETIZADOS + "cine_apagon.wav",
	"cine_zumbido_lampara": SINTETIZADOS + "cine_zumbido_lampara.wav",
	"cine_estruendo": SINTETIZADOS + "cine_estruendo.wav",
	"ui_titulo": SINTETIZADOS + "ui_titulo.wav",
	"ui_tecla": SINTETIZADOS + "ui_tecla.wav",
	"final_ecos_coro": SINTETIZADOS + "final_ecos_coro.wav",
	"final_amanecer": SINTETIZADOS + "final_amanecer.wav",
	"musica_intro": SINTETIZADOS + "musica_intro.wav",
	"musica_final": SINTETIZADOS + "musica_final.wav",
	"musica_creditos": "res://assets/cinematicas/musica_menu.wav",
}
## Personajes con voz de murmullo: voz_<personaje>_<vocal>.
const VOCES := ["lalo", "chuy", "prefecta", "talleres", "computo", "archivero"]
const VOCALES := ["a", "e", "i", "o", "u"]


## Ruta del archivo personalizado si existe; si no, cadena vacía.
static func personalizado(clave: String) -> String:
	for extension in EXTENSIONES:
		var ruta: String = PERSONALIZADOS + clave + "." + extension
		if ResourceLoader.exists(ruta):
			return ruta
	return ""


## Ruta efectiva de una clave: primero el reemplazo del equipo, después el respaldo.
static func ruta(clave: String) -> String:
	var propia := personalizado(clave)
	if propia != "":
		return propia
	if RESPALDOS.has(clave):
		return RESPALDOS[clave]
	if clave.begins_with("voz_"):
		return SINTETIZADOS + clave + ".wav"
	return ""


static func cargar(clave: String) -> AudioStream:
	var archivo := ruta(clave)
	if archivo == "" or not ResourceLoader.exists(archivo):
		return null
	return load(archivo) as AudioStream


## Todas las claves nuevas, incluidas las voces, para precargarlas en sonidos.gd.
static func claves() -> Array[String]:
	var lista: Array[String] = []
	for clave in RESPALDOS:
		lista.append(clave)
	for voz in VOCES:
		for vocal in VOCALES:
			lista.append("voz_%s_%s" % [voz, vocal])
	return lista
