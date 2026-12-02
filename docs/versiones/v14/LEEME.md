# v14 · Atmósfera, historia y tablero

- **Versión semántica:** 0.14.0
- **Fecha:** 26/10/2026
- **Responsables:** Juan Pablo, Alan, Alejandro
- **Prueba automatizada:** `tests/probar_mejoras_v14.gd`

## Cambios
- Introducción y finales narrados.
- Cordura a cero convierte a Lalo en Eco (expediente cerrado).
- Archivero por nivel, radio de Don Chuy, Archivo 001.
- Tablero rediseñado con chispas y medidor de aguja.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v14-F1 | Una prueba no compilaba en modo script por el autoload Controles. | Alta | Corregida |
| v14-F2 | Los circuitos reparados pedían repetir los cables. | Media | Corregida |

## Correcciones aplicadas
- Prueba documentada como dependiente de autoload.
- Circuito reparado se conmuta sin repetir.
