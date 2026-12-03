# v10 · Tienda de la cafetería

- **Versión semántica:** 0.10.0
- **Fecha:** 15/10/2026
- **Responsables:** Alan, Gerardo
- **Prueba automatizada:** `tests/probar_mejoras_v10.gd`

## Cambios
- Tienda con cuatro productos a $1 con imagen.
- Guardado al cerrar la tienda en lugar seguro.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v10-F1 | Sin saldo se duplicaba el producto. | Alta | Corregida |
| v10-F2 | La recuperación superaba 100. | Media | Corregida |

## Correcciones aplicadas
- Compra bloqueada sin saldo.
- Recuperaciones limitadas al máximo.
