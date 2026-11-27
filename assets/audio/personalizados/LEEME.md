# Espacios para audio propio (Turno Nocturno)

Coloca aquí un archivo **.wav, .ogg o .mp3** con el nombre exacto de la clave y el juego lo usará en lugar del sonido que trae por defecto. No hace falta tocar código.

1. Copia el archivo a esta carpeta, por ejemplo `paso.wav`.
2. Abre el proyecto en Godot una vez para que lo importe (se crea `paso.wav.import`).
3. Ejecuta con F5. Si el archivo no existe, el juego usa el respaldo y nunca se queda en silencio.

Para la música en bucle (`musica_*`, `ambiente`, `tension`, `ambiente_*`) se recomienda **.ogg**. Para efectos cortos, **.wav** (44.1 kHz, mono o estéreo, 16 bits).

> Regla de roles: estos archivos los sube **Audio (Alejandro)** en la rama `audio/...`. No cambies código para agregarlos.

## Cinemáticas (prioridad alta)

| Archivo a colocar | Dónde suena | Duración sugerida | Respaldo actual |
|---|---|---|---|
| `cine_auto_motor.wav` | Intro: el carro de Lalo baja por la avenida | 8 s | síntesis |
| `cine_auto_frenado.wav` | Intro: el carro se detiene junto a la pluma | 1–2 s | síntesis |
| `cine_puerta_auto.wav` | Intro: Lalo cierra la puerta del carro | 0.5 s | síntesis |
| `cine_pluma.wav` | Intro: la pluma de la caseta se levanta | 2 s | síntesis |
| `cine_reloj_tic.wav` | Inserto del reloj (23:59:53 → 00:00) | 0.1 s | síntesis |
| `cine_campanada.wav` | Medianoche: el reloj llega a las 00:00 | 4–5 s | síntesis |
| `cine_apagon.wav` | Apagón en ola por la Dirección | 2–3 s | síntesis |
| `cine_zumbido_lampara.wav` | Lámparas encendidas en la sala de espera | 4 s (bucle) | síntesis |
| `cine_estruendo.wav` | Golpe de aparición del Archivero | 3 s | síntesis |
| `ui_titulo.wav` | Cada rótulo de lugar/hora («01:13 · EL PATIO») | 3 s | síntesis |
| `final_ecos_coro.wav` | Final B: los Ecos aparecen y salen con Lalo | 8–10 s | síntesis |
| `final_amanecer.wav` | Ambos finales: amanece (pájaros, viento) | 8 s | síntesis |

## Música

| Archivo a colocar | Dónde suena | Respaldo actual |
|---|---|---|
| `musica_intro.ogg` | Cinemática inicial (llegada en carro y sala de espera) | síntesis original |
| `musica_final.ogg` | Cinemática de ambos finales | síntesis original |
| `musica_creditos.ogg` | Créditos finales y desde el menú | `assets/cinematicas/musica_menu.wav` |
| `ambiente.ogg` | Música ambiental de juego | `cc0/lost.ogg` |
| `tension.ogg` | Capa que sube cuando el Archivero se acerca | `cc0/ambient_horror.ogg` |
| `ambiente_pasillo.ogg`, `ambiente_cafeteria.ogg`, `ambiente_banos.ogg`, `ambiente_exterior.ogg` | Ambiente por zona | `v11/*.wav` |

## Voces de los diálogos (murmullo por vocal)

Cada personaje usa 5 sílabas cortas (0.08–0.15 s): `voz_<personaje>_<vocal>.wav` con vocal `a`, `e`, `i`, `o`, `u`.
Personajes: `lalo`, `chuy`, `prefecta`, `talleres`, `computo`, `archivero`.
Ejemplo: `voz_chuy_a.wav`, `voz_chuy_e.wav`, … Graben una «a», «e», «i», «o», «u» breve de cada voz; el juego las reproduce mientras se escribe el texto.

## Efectos de juego que ya existen y se pueden reemplazar

| Archivo a colocar | Uso | Respaldo actual |
|---|---|---|
| `paso.wav` | Pasos de Lalo en interiores (reemplaza las 4 variantes) | Kenney / IgnasD (CC0) |
| `paso_exterior.wav` | Pasos en pasto y tierra del campus | Kenney (CC0) |
| `paso_baldosa.wav` | Pasos en baños | `v11/paso_baldosa.wav` |
| `paso_archivero.wav` | Pasos pesados del Archivero | síntesis |
| `puerta.wav` | Puertas | Iron Door (CC0) |
| `linterna.wav` | Encender / apagar linterna | original |
| `recoger.wav` | Recoger objetos | original |
| `latido.wav` | Latido cuando el Archivero está cerca | original |
| `grito.wav` | Susto / alerta | síntesis |
| `alarma.wav` | Alarma de autos en el estacionamiento | síntesis |
| `jadeo.wav` | Lalo sin aliento | original |
| `susurro.wav` | Voz del Archivero | original |
| `murmullo.wav` | Presencia continua del Archivero | síntesis |
| `radio_estatica.wav` | Radio de Don Chuy | síntesis |
| `interruptor.wav`, `rele.wav`, `chispa.wav`, `metal.wav`, `sello.wav`, `papel.wav`, `papeles.wav`, `aviso.wav`, `goteo.wav` | Tablero, menús, documentos, avisos y baños | originales |
| `eco_1.mp3` … `eco_5.mp3` | Voces de los Ecos | qubodup (CC0) |

Si usan audio de terceros, registren autor, enlace y licencia en `assets/audio/CREDITOS.md` (lo revisa la rúbrica de Propiedad Intelectual).
