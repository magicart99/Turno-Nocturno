# v15 · Interfaz, misiones y lugares

- **Versión semántica:** 0.15.0
- **Fecha:** 02/11/2026
- **Responsables:** Gerardo, Alan
- **Prueba automatizada:** `tests/probar_menu_video.gd`

## Cambios
- Menú con título de neón, «● REC» y opciones escalonadas.
- Aviso «OBJETIVO ACTUALIZADO»; página de Misiones en la mochila.
- Minimapa con barrido de radar; pizarrones y relojes detenidos.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v15-F1 | El foco del menú se perdía al abrirlo con mando. | Alta | Corregida |
| v15-F2 | El aviso de objetivo se repetía al cargar. | Media | Corregida |

## Correcciones aplicadas
- Foco diferido al primer botón habilitado.
- El aviso compara con el último objetivo mostrado.
