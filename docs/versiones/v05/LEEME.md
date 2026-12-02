# v05 · Tensión y tablero eléctrico

- **Versión semántica:** 0.5.0
- **Fecha:** 10/10/2026
- **Responsables:** Alan, Alejandro (audio)
- **Prueba automatizada:** `tests/probar_tension_v5.gd`

## Cambios
- Puzle del tablero: cuatro cables por color y número, medidor 40–60 %.
- Archivero con patrulla e investigación por ruido.
- Primeros efectos sintetizados (relé, chispa, interruptor).

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v05-F1 | La pausa no detenía el reloj del puzle. | Alta | Corregida |
| v05-F2 | Con mando no se podía elegir terminal desde el foco de la interfaz. | Media | Corregida |

## Correcciones aplicadas
- Pausa congela el reloj de reparación.
- A / Cruz y Enter conectan el cable desde el foco GUI.
