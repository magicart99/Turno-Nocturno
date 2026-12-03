# v12 · Paredes, reservas y exploración

- **Versión semántica:** 0.12.0
- **Fecha:** 17/10/2026
- **Responsables:** Alan, Gerardo
- **Prueba automatizada:** `tests/probar_mejoras_v12.gd`

## Cambios
- Paredes con base y coronación alineadas.
- Cordura: 1 punto cada 10 s; mochila de seis espacios.
- Memoria de ruido del Archivero de 10 s.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v12-F1 | Compras con mochila llena cobraban la moneda. | Alta | Corregida |
| v12-F2 | La exploración del plano no se guardaba. | Media | Corregida |

## Correcciones aplicadas
- La tienda no cobra si no hay espacio.
- El plano guarda exploración y límites.
