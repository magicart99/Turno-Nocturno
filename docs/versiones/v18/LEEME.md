# v18 · Versión Master: cinemáticas, finales y liberación

- **Versión semántica:** 1.0.0
- **Fecha:** 27/11/2026
- **Responsables:** Todo el equipo
- **Prueba automatizada:** `tests/probar_v18_cinematicas.gd`

## Cambios
- Cinemática inicial: Lalo llega en su carro a entregar la hoja de no adeudo; Don Chuy en la pluma; sala de espera; reloj 00:00; apagón en ola y primera aparición del Archivero.
- Cinemática por nivel (N1 primer encuentro, N2 patio, N3 servicios, N4 estacionamiento) con barras de cine, rótulos y subtítulos con voz.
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
