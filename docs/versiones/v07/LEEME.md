# v07 · Radar, plano y reserva de sigilo

- **Versión semántica:** 0.7.0
- **Fecha:** 14/10/2026
- **Responsables:** Alan, Alejandro
- **Prueba automatizada:** `tests/probar_mejoras_v7.gd`

## Cambios
- Radar siempre visible y plano con gatillos del mando.
- Reserva de sigilo de 20 s.
- Pasos Kenney y puerta Iron Door (CC0).

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v07-F1 | La misma tecla abría y no cerraba el plano. | Alta | Corregida |
| v07-F2 | El sigilo se agotaba antes de tiempo por redondeo. | Media | Corregida |

## Correcciones aplicadas
- La misma acción cierra el plano y continúa.
- Consumo exacto de 5 puntos/s.
