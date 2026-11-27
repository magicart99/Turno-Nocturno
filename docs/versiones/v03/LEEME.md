# v03 · Interacción, diálogos y sigilo base

- **Versión semántica:** 0.3.0
- **Fecha:** 05/10/2026
- **Responsables:** Alan, Juan Pablo
- **Prueba automatizada:** `tests/probar_sigilo.gd`

## Cambios
- Interacción por cercanía con indicador.
- Puertas, cajones y objetos recogibles; cuadros de diálogo que detienen el control.
- Primer sigilo: agacharse y escondites (MEJORAS_SIGILO_V3).
- Prompts de sprites v3 para Lalo y mobiliario.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v03-F1 | Se podía interactuar con objetos detrás de una pared. | Alta | Corregida |
| v03-F2 | Esconderse cuando el Archivero ya estaba encima daba inmunidad. | Media | Corregida |

## Correcciones aplicadas
- Rayo de visibilidad antes de permitir la interacción.
- La protección depende de iniciar la entrada antes de la captura.
