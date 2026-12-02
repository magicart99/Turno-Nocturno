# v09 · Mochila y cordura

- **Versión semántica:** 0.9.0
- **Fecha:** 15/10/2026
- **Responsables:** Alan
- **Prueba automatizada:** `tests/probar_mejoras_v9.gd`

## Cambios
- Mochila con paginación y objetos combinados.
- Cordura con pérdida por tiempo y recuperación en luz segura.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v09-F1 | La oscuridad y las visiones duplicaban la pérdida de cordura. | Alta | Corregida |
| v09-F2 | Los menús consumían cordura. | Media | Corregida |

## Correcciones aplicadas
- Una sola fuente de pérdida.
- Menús, plano y mochila pausan el desgaste.
