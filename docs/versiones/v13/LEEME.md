# v13 · Campaña de cuatro etapas (referencia del GDD)

- **Versión semántica:** 0.13.0
- **Fecha:** 19/10/2026
- **Responsables:** Alan, Juan Pablo
- **Prueba automatizada:** `tests/probar_mejoras_v13.gd`

## Cambios
- Campaña revisada: expediente, Cómputo, patio, Prefecta, Talleres, reporte y caseta.
- USB visible al excavar y recogida separada.
- 21 comprobaciones de campaña sin fallos.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v13-F1 | Paredes del edificio oculto bloqueaban el patio. | Alta | Corregida |
| v13-F2 | La USB podía duplicarse al cancelar la excavación. | Media | Corregida |

## Correcciones aplicadas
- Colisiones desactivadas en el lugar inactivo.
- La USB solo se entrega con una interacción después de excavar.
