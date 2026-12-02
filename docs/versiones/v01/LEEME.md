# v01 · Preproducción y estructura

- **Versión semántica:** 0.1.0
- **Fecha:** 22/09/2026
- **Responsables:** Todo el equipo
- **Prueba automatizada:** `tests/verificar.gd (primera versión)`

## Cambios
- Proyecto Godot 4.7 con renderizador GL Compatibility y resolución 1280×720.
- Carpetas assets/, src/, scenes/ y escena de prueba.
- Acciones de entrada: mover, correr, interactuar y linterna.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v01-F1 | Dos integrantes abrían el proyecto con versiones distintas de Godot y se regeneraban archivos .import. | Alta | Corregida |
| v01-F2 | La caché .godot/ se subía al repositorio. | Media | Corregida |

## Correcciones aplicadas
- Se acordó Godot 4.7 para todo el equipo.
- Se agregó .gitignore para .godot/, partidas y compilados.
