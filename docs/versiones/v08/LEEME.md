# v08 · Marcha, refugios y Ecos

- **Versión semántica:** 0.8.0
- **Fecha:** 15/10/2026
- **Responsables:** Gerardo, Alan
- **Prueba automatizada:** `tests/probar_mejoras_v8.gd`

## Cambios
- Marcha completa de Lalo sincronizada con el movimiento.
- La de Cómputo flota sin mover su punto de interacción.
- Altavoz escolar y voces de los Ecos (qubodup, CC0).

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v08-F1 | El sprite quedaba semitransparente al pasar a reposo. | Alta | Corregida |
| v08-F2 | Error de estabilización borraba los cables conectados. | Media | Corregida |

## Correcciones aplicadas
- El reposo restaura el sprite original.
- El error conserva cables y circuito.
