# v11 · Ambientes y ocho productos

- **Versión semántica:** 0.11.0
- **Fecha:** 16/10/2026
- **Responsables:** Alejandro, Gerardo
- **Prueba automatizada:** `tests/probar_mejoras_v11.gd`

## Cambios
- Cuatro ambientes por zona en el bus Ambiente con reverberación.
- Pasos en baldosa para baños; ocho productos en la tienda (pixel art propio).

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v11-F1 | Los ambientes se cortaban al cambiar de zona. | Alta | Corregida |
| v11-F2 | El goteo sonaba fuera de los baños. | Media | Corregida |

## Correcciones aplicadas
- Fundido entre capas por zona.
- Goteo posicional solo en baños.
