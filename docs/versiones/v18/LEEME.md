# v18 · Versión Master: cinemáticas, finales y liberación

- **Versión semántica:** 1.0.0
- **Fecha:** 27/11/2026
- **Responsables:** Todo el equipo
- **Prueba automatizada:** `tests/probar_v18_cinematicas.gd`

## Cambios
- Cinemática inicial: Lalo llega en su carro a entregar la hoja de no adeudo; Don Chuy en la pluma; sala de espera; reloj 00:00; apagón en ola y primera aparición del Archivero.
- Cinemática por nivel (N1 primer encuentro, N2 patio, N3 servicios, N4 estacionamiento) con barras de cine, rótulos y subtítulos.
- Pantalla de Decisión Final con requisitos de cada final; finales A y B con amanecer, acta de egreso y créditos.
- Puntaje, calificación del turno e intentos; mejor puntaje persistente.
- Sacudida de cámara por trauma, iluminación dinámica y parpadeos; tipografías Special Elite y VT323.
- Espacios de audio personalizables (assets/audio/personalizados) con respaldo sintetizado.
- Monitoreo: métricas FPS/RAM/VRAM, registro JSON Lines y trazas de errores (F3).
- Exportación Windows/Linux/Web y pipeline CI/CD con GitHub Actions.

## Fallas detectadas
| # | Falla | Severidad | Estado |
|---|---|---|---|
| v18-F1 | El amanecer de los finales no se veía: el parámetro del shader no existía al animarlo. | Alta | Corregida |
| v18-F2 | Las opciones se guardaban en res:// y fallaban en el ejecutable. | Media | Corregida |
| v18-F3 | Velocidades del Archivero repartidas entre configuración y campaña (pendiente alto del GDD). | Media | Corregida |
| v18-F4 | La etiqueta de interacción se encimaba con Lalo; glifo sin soporte en el minimapa. | Media | Corregida |
| v18-F5 | Objetos de misión reutilizaban íconos de otros objetos. | Media | Corregida |

## Correcciones aplicadas
- Valor inicial del parámetro «progreso» antes del tween.
- Opciones en user:// en el ejecutable.
- Tabla única VELOCIDADES por nivel en archivero.gd.
- Etiqueta sobre el rombo con fondo propio; texto sin glifos especiales.
- Seis íconos nuevos en assets/sprites/objetos/.

## Ajustes de revisión (01/12/2026)

- Pantalla limpia: barras de estado ocultas (H / cruceta arriba o botón ESTADO); aparecen solas unos segundos tras un susto, una moneda o una reserva baja. Objetivo y mensajes se desvanecen a los pocos segundos.
- Mochila rediseñada: abre en la pestaña **Misiones** con tarjetas por nivel, barras de progreso animadas, tarea siguiente resaltada y requisitos del Final B; pestañas Objetos y Testimonios.
- Controles táctiles para móviles (VirtualJoystick de Godot 4.7 y TouchScreenButton).
- Tienda: se abre solo con el botón de interactuar en el mostrador; productos genéricos sin marcas.
- Monedas con arte nuevo, a escala de Lalo; ninguna en el estacionamiento ni junto a la caseta.
- Cordura en 0 ya no es derrota (GDD 5.3); solo el Archivero archiva a Lalo.
- Se retiraron las voces de los personajes; los diálogos quedan como texto.

| # | Falla detectada en revisión | Corrección |
|---|---|---|
| v18-F6 | La tienda se abría al pasar junto al estante y estorbaba al caminar | Apertura solo con interactuar; colisiones del mobiliario más pequeñas |
| v18-F7 | El consejo del tutorial se encimaba con los diálogos | Consejos movidos a la parte inferior |
| v18-F8 | El HUD se asomaba detrás de la mochila y el plano | Se oculta mientras hay un menú abierto |
