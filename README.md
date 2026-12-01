# Turno Nocturno: El último cuatrimestre

![Ícono](assets/sprites/ui/icono.png)

**Terror de supervivencia con sigilo, exploración y puzles · un jugador · Godot 4.7.2 (GL Compatibility) · PC Windows (también Linux y Web)**

## Sinopsis

Lalo llega en su carro a la universidad casi a medianoche: solo le falta la firma del director en su hoja de no adeudo. Don Chuy, el guardia, lo deja pasar a esperar en Dirección… y Lalo se queda dormido. A las 00:00 el campus entra en **Turno Nocturno**: las luces mueren, su expediente dice que desapareció hace seis años y **el Archivero** recorre los pasillos borrando los nombres de quienes siguen dentro. Para salir, Lalo debe recuperar su identidad, ayudar a los **Ecos** (alumnos atrapados) y entregar el reporte de cierre a Don Chuy. Al final decide: **cerrar su turno solo** o **liberar a todos**.

## Ejecutar

- **Versión Master (sin editor):** descarga el ZIP de la última versión en *Releases*, descomprime y abre `TurnoNocturno.exe`. Instrucciones para el jugador: `devops/despliegue/LEEME_JUGADOR.txt`.
- **Desde el código:** abre `project.godot` con Godot 4.7.2, espera la importación y pulsa **F5**. Elige **Iniciar juego** para ver la cinemática inicial (mantén Esc / B para omitirla).

## Controles

| Acción | Teclado y ratón | Mando |
|---|---|---|
| Caminar | WASD / flechas | Stick izquierdo |
| Correr | Shift | LB / L1 |
| Interactuar · avanzar diálogo | E | A / Cruz |
| Apuntar linterna | Ratón | Stick derecho |
| Encender / apagar linterna | F | X / Cuadrado |
| Agacharse (sigilo) | C / Ctrl | B / Círculo |
| Plano completo | V / Tab / M | LT / RT |
| Mochila (abre en Misiones) | I | Y / Triángulo |
| Mostrar barras de estado | H | Cruceta arriba |
| Distracción (grapadora) | Q | RB / R1 |
| Pausa · omitir cinemática (mantener) | Esc | Start / Options |
| Guardado manual | F5 (en lugar seguro) | Menú de pausa |
| Monitor de rendimiento | F3 | — |

**Celular, tableta o navegador móvil:** al tocar la pantalla aparecen los controles táctiles: arrastrar en la mitad izquierda para caminar, círculo derecho para apuntar la linterna y botones ACCIÓN, LUZ, CORRER, AGACHAR, LANZAR, II (pausa), PLANO, MOCHILA y ESTADO. Mantener el dedo en la pantalla omite una cinemática.

## Campaña y finales

| Nivel | Lugar | Objetivo | Cinemática |
|---|---|---|---|
| Intro | Avenida, caseta y Dirección | Llegar a entregar la hoja | Lalo llega en carro, se duerme, 00:00 |
| 1 | Edificio principal | Llave maestra, expediente, Cómputo, radio y pala | Primer encuentro con el Archivero |
| 2 | Patio | Luz, agua, nota de la banca y USB enterrada | El patio bajo el cielo rojo |
| 3 | Cafetería y servicios | Grabación con Talleres, cafetería, baños y reporte | La Prefecta abre el segundo edificio |
| 4 | Estacionamiento y caseta | Entregar el reporte y cruzar la pluma | Alarmas y Archivero acelerado |

- **Final A · Cierre de turno:** entrega el reporte y cruza la pluma.
- **Final B · Liberación:** además lleva la **memoria USB del patio**, el **Sello Roto** (Rectoría) y **50 de cordura o más**. La pantalla de *Decisión Final* muestra qué requisitos cumples.
- **Derrota:** si el Archivero te alcanza, te archiva (*expediente cerrado*). Puedes reintentar desde el guardado; cada intento fallido se cuenta. La cordura en 0 no es derrota (GDD 5.3): aumenta la distorsión y cierra el final B hasta que la recuperes.
- **Puntaje:** final elegido, rapidez, documentos y recuerdos encontrados, monedas, cordura e intentos. Se convierte en una **calificación del turno** de 5.0 a 10.0 y se guarda el mejor puntaje.

## Estructura del repositorio

```
Turno-Nocturno/
├── .github/workflows/   Pipeline CI/CD (pruebas, exportación, Releases y Pages)
├── assets/              Todo lo visual y auditivo
│   ├── audio/           Efectos, música, voces (personalizados/ = espacios para audio propio)
│   ├── sprites/         Personajes, objetos, UI e íconos
│   ├── tilesets/        Pisos y muros
│   ├── fuentes/         Tipografías con su licencia
│   └── cinematicas/     Videos del menú y de la derrota
├── devops/              Entorno, pruebas de liberación, despliegue y monitoreo
├── docs/                Historial de versiones, QA y capturas
├── scenes/              Escenas del motor (escuela, campus y secciones)
├── src/                 Código GDScript
│   ├── cinematics/      Director y guion de cinemáticas, insertos
│   ├── core/            Escuela (bucle principal), guardado, controles, puntaje
│   ├── player/  enemies/  story/  world/  ui/  audio/
├── tests/               Pruebas automatizadas por versión
├── tools/               Generadores de arte, audio y utilidades
├── CHANGELOG.md
└── project.godot
```

## Equipo

| Integrante | Rol | Responsabilidad en el repositorio |
|---|---|---|
| Juan Pablo Cavazos Silva | Dirección, diseño narrativo y documentación (líder) | `README.md`, `CHANGELOG.md`, `docs/`, revisión de Pull Requests |
| Alan Ernesto Zamora Hernández | Programación y QA | `src/`, `scenes/`, `tests/`, `project.godot` |
| Gerardo Jesús Berlanga Espinosa | Arte 2D y diseño visual | `assets/sprites/`, `assets/tilesets/`, `assets/fuentes/`, `assets/source_art/` |
| Alejandro de Ochoa Moreno | Audio, DevOps y programación de apoyo | `assets/audio/`, `assets/cinematicas/`, `devops/`, `.github/workflows/`, `export_presets.cfg` |

## Versiones y calidad

- Historial por versión con cambios, fallas y correcciones: [`docs/versiones/`](docs/versiones/README.md) · resumen en [`CHANGELOG.md`](CHANGELOG.md).
- Pruebas: `bash devops/pruebas/ejecutar_pruebas.sh` (o `godot --headless -s tests/probar_v18_cinematicas.gd`).
- Monitoreo: registros JSON Lines y trazas en `user://logs/` (F3 muestra FPS, RAM, VRAM y % del tiempo a 60 FPS).

## Créditos de terceros

Audio CC0 (Kenney, IgnasD, Oiboo, themightyglider, congusbongus, techiew, qubodup), tipografías SIL OFL 1.1 (Barlow, Rajdhani, VT323) y Apache 2.0 (Special Elite). Detalle por archivo en `assets/audio/*/CREDITOS*` y `assets/fuentes/*`. Sprites, escenarios, cinemáticas, síntesis de audio y código: creación propia del equipo.
