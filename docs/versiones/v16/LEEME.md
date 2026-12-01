# v16 · Dirección artística, terror y comportamiento del Archivero

- **Versión semántica:** 0.16.0
- **Fecha:** 09/11/2026
- **Responsables:** Gerardo, Alan
- **Prueba automatizada:** `tests/probar_mejoras_v16.gd`

## Cambios
- Muros con cara visible, suelos con humedad, haz volumétrico.
- Director de tensión: apagones, pasos que imitan, llamada por altavoz.
- Diez documentos y ayuda de controles temporal.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v16-F1 | Errores de triangulación del haz pegado a una pared. | Alta | Corregida |
| v16-F2 | El pixel art reducido parpadeaba al moverse. | Media | Corregida |

## Correcciones aplicadas
- Recorte del haz por raycast.
- Mipmaps en personajes.
