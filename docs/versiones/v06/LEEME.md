# v06 · Mapa y guía de objetivos

- **Versión semántica:** 0.6.0
- **Fecha:** 12/10/2026
- **Responsables:** Alan, Juan Pablo
- **Prueba automatizada:** `tests/probar_guia_v6.gd`

## Cambios
- Plano completo y guía con ruta dorada al siguiente objetivo (MAPA_Y_GUIA_V6).
- Rutas de misión por nivel.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v06-F1 | La flecha final no cruzaba la pluma hasta el área de victoria. | Alta | Corregida |
| v06-F2 | Cargar una partida v4 dejaba al jugador junto al enemigo. | Media | Corregida |

## Correcciones aplicadas
- Ruta extendida hasta la salida.
- Al cargar, jugador y enemigo se recolocan en puntos seguros.
