# v17 · Salones, HUD y funciones del plan de trabajo

- **Versión semántica:** 0.17.0
- **Fecha:** 16/11/2026
- **Responsables:** Alan, Gerardo, Alejandro
- **Prueba automatizada:** `tests/probar_mejoras_v17.gd`

## Cambios
- Salones con pupitres, minisplit y puertas de vidrio.
- HUD con estela de daño; puntos seguros, tutorial, gafete, pasillo en bucle, flashback, atuendos.
- Música por nivel y «Volver al último punto seguro».

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v17-F1 | División entera en sonidos.gd y conversión con pérdida en archivero.gd. | Alta | Corregida |
| v17-F2 | Errores de triangulación del haz de la linterna. | Media | Corregida |

## Correcciones aplicadas
- Conversión a flotante y tipado explícito.
- Haz recortado antes de triangular.
