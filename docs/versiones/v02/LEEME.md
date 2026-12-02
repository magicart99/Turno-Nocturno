# v02 · Prototipo de Lalo

- **Versión semántica:** 0.2.0
- **Fecha:** 29/09/2026
- **Responsables:** Alan (programación), Gerardo (arte)
- **Prueba automatizada:** `tests/verificar.gd`

## Cambios
- Movimiento en cuatro direcciones, caminar 112 px/s y correr 205 px/s.
- Colisiones con paredes y mobiliario.
- Cámara con seguimiento y límites; animaciones de reposo y caminata.
- Primera exportación de prueba.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v02-F1 | Lalo marchaba en el lugar al chocar contra una pared. | Alta | Corregida |
| v02-F2 | La cámara mostraba el vacío fuera del mapa. | Media | Corregida |

## Correcciones aplicadas
- La animación responde al desplazamiento real (get_real_velocity).
- Límites de cámara por zona.
