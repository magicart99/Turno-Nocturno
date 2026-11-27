# Plan de subida por rol al repositorio nuevo

Objetivo: que **GitHub Insights → Contributors** y el historial por archivo muestren que **cada integrante subió solo lo de su rol** desde su propia cuenta (regla estricta de la rúbrica de Gestión), con ramas, Pull Requests revisados y etiquetas de versión.

**De dónde salen los archivos:** rama `feature/turno` de `magicart99/Turno-Nocturno` (versión 1.0.0 terminada). Cada quien descarga el ZIP de esa rama y copia **solo sus carpetas** al repositorio nuevo.

## 0. Reglas para todos

- Nadie sube directo a `main`. Todo entra por Pull Request a `develop`; al final, `develop` → `main`.
- Mensajes con prefijo: `feat:` (función nueva), `fix:` (corrección), `asset:` (arte o audio), `docs:` (documentación), `ci:` (pipeline), `test:` (pruebas), `chore:` (configuración).
- Cada archivo `.import` va con su recurso (lo sube el dueño del recurso). Cada `.uid` va con su script (lo sube programación).
- Antes del primer commit, cada quien configura su identidad **con su propia cuenta**:

```bash
git config user.name "Nombre Apellido"
```

```bash
git config user.email "correo-de-su-cuenta-de-github@ejemplo.com"
```

## 1. Juan Pablo · Líder / Documentación (crea el repositorio)

1. Crea el repositorio `Turno-Nocturno` (público o agrega al docente como colaborador) y agrega a Alan, Gerardo y Alejandro como colaboradores.
2. Primer commit en `main` solo con `README.md`, luego crea `develop`:

```bash
git clone https://github.com/<usuario_juanpablo>/Turno-Nocturno.git
```

```bash
cd Turno-Nocturno
```

```bash
git add README.md && git commit -m "docs: portada del proyecto con sinopsis, controles y equipo" && git push origin main
```

```bash
git checkout -b develop && git push -u origin develop
```

3. En GitHub: *Settings → Branches → Add rule* para `main` y `develop`: exigir Pull Request con 1 aprobación. Crea un *Project* (tablero) con las tareas por rol y algunos *Issues* (por ejemplo: «Cinemática del nivel 2», «Exportar versión Master»).
4. Más tarde (paso 6) sube su rama de documentación.

## 2. Gerardo · Arte 2D (rama `art/sprites-y-escenarios`)

Carpetas: `assets/sprites/`, `assets/tilesets/`, `assets/fuentes/`, `assets/source_art/` (con sus `.import`).

```bash
git checkout develop && git pull && git checkout -b art/sprites-y-escenarios
```

```bash
git add assets/sprites/lalo assets/sprites/archivero assets/sprites/guardia assets/sprites/eco_*.png* && git commit -m "asset: personajes Lalo, Archivero, Don Chuy y Ecos"
```

```bash
git add assets/sprites/aula assets/sprites/cafeteria assets/sprites/campus assets/tilesets && git commit -m "asset: mobiliario de aulas, cafetería, campus y pisos"
```

```bash
git add assets/sprites/objetos && git commit -m "asset: íconos propios de grabación, llave de servicio, reporte, Archivo 001, acta y nota"
```

```bash
git add assets/sprites/ui && git commit -m "asset: ícono del juego y elementos de interfaz"
```

```bash
git add assets/fuentes && git commit -m "asset: tipografías Special Elite y VT323 con su licencia"
```

```bash
git add assets/sprites assets/source_art && git commit -m "asset: resto de objetos y láminas fuente"
```

```bash
git push -u origin art/sprites-y-escenarios
```

PR a `develop` titulado «Arte 2D: personajes, escenarios e íconos». Revisa y aprueba: Juan Pablo.

## 3. Alejandro · Audio (rama `audio/efectos-musica-voces`)

Carpetas: `assets/audio/` y `assets/cinematicas/` (con sus `.import`).

```bash
git checkout develop && git pull && git checkout -b audio/efectos-musica-voces
```

```bash
git add assets/audio/cc0 assets/audio/v7 assets/audio/v8 && git commit -m "asset: efectos CC0 con sus créditos"
```

```bash
git add assets/audio/*.wav* assets/audio/v11 && git commit -m "asset: efectos y ambientes por zona"
```

```bash
git add assets/audio/sintetizados && git commit -m "asset: sonidos de cinemáticas, voces de murmullo y música de intro y final"
```

```bash
git add assets/audio/personalizados assets/audio/CREDITOS.md && git commit -m "asset: espacios para audio propio y créditos de audio"
```

```bash
git add assets/cinematicas && git commit -m "asset: videos y música del menú"
```

```bash
git push -u origin audio/efectos-musica-voces
```

PR a `develop`. Revisa: Juan Pablo.

## 4. Alejandro · DevOps, parte 1 (rama `devops/monitoreo`)

```bash
git checkout develop && git pull && git checkout -b devops/monitoreo
```

```bash
git add devops/monitoreo && git commit -m "feat: monitoreo de FPS, RAM, VRAM, registros JSON y trazas de errores"
```

```bash
git add .gitignore export_presets.cfg && git commit -m "chore: gitignore de caché y compilados; preajustes de exportación Windows, Linux y Web"
```

```bash
git push -u origin devops/monitoreo
```

## 5. Alan · Programación y QA (rama `feat/juego-completo`, varios commits)

Carpetas: `src/`, `scenes/`, `tests/`, `project.godot`, `tools/capturas/`, `tools/verificar_rutas.py`, `tools/README.md` (con sus `.uid`).

```bash
git checkout develop && git pull && git checkout -b feat/juego-completo
```

```bash
git add project.godot src/core && git commit -m "feat: núcleo del juego, guardado, controles y puntaje"
```

```bash
git add src/player src/enemies && git commit -m "feat: Lalo con sigilo y cordura; IA del Archivero con velocidades por nivel"
```

```bash
git add src/story src/world && git commit -m "feat: campaña de cuatro niveles, Ecos, iluminación dinámica y ambientes"
```

```bash
git add src/ui src/audio && git commit -m "feat: HUD, menús, decisión final, créditos y catálogo de audio"
```

```bash
git add src/cinematics && git commit -m "feat: cinemáticas de intro, niveles y finales"
```

```bash
git add scenes && git commit -m "feat: escenas del edificio principal, campus y secciones"
```

```bash
git add tests tools/capturas tools/verificar_rutas.py tools/README.md && git commit -m "test: pruebas por versión y regresión v18"
```

```bash
git push -u origin feat/juego-completo
```

PR a `develop`. Revisa: Juan Pablo (y comenta Alejandro como QA de liberación).

## 6. Alejandro · DevOps, parte 2 (rama `devops/pipeline-cd`) — después de que entre el código

```bash
git checkout develop && git pull && git checkout -b devops/pipeline-cd
```

```bash
git add devops/entorno devops/pruebas && git commit -m "ci: scripts de entorno y pruebas de liberación"
```

```bash
git add devops/despliegue && git commit -m "ci: empaquetado del Archivo Master y publicación"
```

```bash
git add .github/workflows tools/generadores && git commit -m "ci: pipeline de GitHub Actions y generadores de recursos"
```

```bash
git push -u origin devops/pipeline-cd
```

En el PR la pestaña **Actions** debe quedar en verde (corre pruebas). Activa *Settings → Pages → Source: GitHub Actions*.

## 7. Juan Pablo · Documentación (rama `docs/historial-y-entrega`)

```bash
git checkout develop && git pull && git checkout -b docs/historial-y-entrega
```

```bash
git add docs/versiones CHANGELOG.md && git commit -m "docs: historial de versiones con fallas y correcciones"
```

```bash
git add docs/qa docs/capturas docs/entrega && git commit -m "docs: evidencia de QA, capturas y plan de entrega"
```

```bash
git add .github/CODEOWNERS .github/pull_request_template.md .github/ISSUE_TEMPLATE tools/documentacion && git commit -m "docs: dueños por carpeta y plantillas de PR e issues"
```

```bash
git push -u origin docs/historial-y-entrega
```

## 8. Liberación (Juan Pablo aprueba, Alejandro etiqueta)

1. PR `develop` → `main` titulado «Versión 1.0.0». Mínimo 3 PRs revisados en total (ya hay 6–7).
2. Alejandro crea las etiquetas desde `main` actualizado:

```bash
git checkout main && git pull && git tag -a v1.0.0-beta -m "Beta: campaña completa con cinemáticas" && git push origin v1.0.0-beta
```

```bash
git tag -a v1.0.0 -m "Versión Master 1.0.0" && git push origin v1.0.0
```

La etiqueta con guion publica una *pre-release* (canal Beta); `v1.0.0` publica la versión estable con los ZIP de Windows, Linux y Web en **Releases** y la versión Web en **Pages**.

## Qué no debe pasar (revisión del docente)

- Alan no sube nada de `assets/`; Gerardo no sube `src/` ni `.github/`; Alejandro no sube `src/` (salvo `devops/monitoreo`, que es monitoreo); Juan Pablo no sube código ni arte.
- Si alguien se equivoca de carpeta: `git reset HEAD <ruta>` antes de hacer commit.
