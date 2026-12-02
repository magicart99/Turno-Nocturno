# v04 · Campus compacto e inventario

- **Versión semántica:** 0.4.0
- **Fecha:** 08/10/2026
- **Responsables:** Alan, Gerardo
- **Prueba automatizada:** `tests/probar_distribucion_v4.gd`

## Cambios
- Campus exterior compactado de 7200 a 4200 px de alto (CAMPUS_COMPACTO_V4).
- Inventario, llaves, linterna y batería en la interfaz.
- Migración de partidas antiguas a la nueva distribución.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v04-F1 | El recorrido del nivel 2 obligaba a rodeos largos. | Alta | Corregida |
| v04-F2 | Partidas guardadas en el comedor reaparecían dentro de muebles. | Media | Corregida |

## Correcciones aplicadas
- Distribución nueva con ruta directa.
- Migración de posiciones a pasillos libres.
