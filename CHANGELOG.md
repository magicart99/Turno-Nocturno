# Changelog

Formato basado en *Keep a Changelog*; versiones con SemVer. La etiqueta de Git correspondiente es `v<versión>`.

## [1.0.1] · 01/12/2026 · Ajustes de revisión

### Agregado / cambiado
- Controles táctiles para móviles; mochila con Misiones como vista principal; barras de estado bajo demanda (H / cruceta arriba).
- Tienda con botón de interactuar y productos genéricos; monedas con arte nuevo y reubicadas.
- Cordura en 0 sin derrota (GDD 5.3); diálogos sin voces.

### Corregido
- Tienda que se abría por contacto; consejos encimados con diálogos; HUD visible detrás de los menús.

## [1.0.0] · 27/11/2026 · Versión Master: cinemáticas, finales y liberación

### Agregado / cambiado
- Cinemática inicial: Lalo llega en su carro a entregar la hoja de no adeudo; Don Chuy en la pluma; sala de espera; reloj 00:00; apagón en ola y primera aparición del Archivero.
- Cinemática por nivel (N1 primer encuentro, N2 patio, N3 servicios, N4 estacionamiento) con barras de cine, rótulos y subtítulos.
- Pantalla de Decisión Final con requisitos de cada final; finales A y B con amanecer, acta de egreso y créditos.
- Puntaje, calificación del turno e intentos; mejor puntaje persistente.
- Sacudida de cámara por trauma, iluminación dinámica y parpadeos; tipografías Special Elite y VT323.
- Espacios de audio personalizables (assets/audio/personalizados) con respaldo sintetizado.
- Monitoreo: métricas FPS/RAM/VRAM, registro JSON Lines y trazas de errores (F3).
- Exportación Windows/Linux/Web y pipeline CI/CD con GitHub Actions.

### Corregido
- Valor inicial del parámetro «progreso» antes del tween.
- Opciones en user:// en el ejecutable.
- Tabla única VELOCIDADES por nivel en archivero.gd.
- Etiqueta sobre el rombo con fondo propio; texto sin glifos especiales.
- Seis íconos nuevos en assets/sprites/objetos/.

## [0.17.0] · 16/11/2026 · Salones, HUD y funciones del plan de trabajo

### Agregado / cambiado
- Salones con pupitres, minisplit y puertas de vidrio.
- HUD con estela de daño; puntos seguros, tutorial, gafete, pasillo en bucle, flashback, atuendos.
- Música por nivel y «Volver al último punto seguro».

### Corregido
- Conversión a flotante y tipado explícito.
- Haz recortado antes de triangular.

## [0.16.0] · 09/11/2026 · Dirección artística, terror y comportamiento del Archivero

### Agregado / cambiado
- Muros con cara visible, suelos con humedad, haz volumétrico.
- Director de tensión: apagones, pasos que imitan, llamada por altavoz.
- Diez documentos y ayuda de controles temporal.

### Corregido
- Recorte del haz por raycast.
- Mipmaps en personajes.

## [0.15.0] · 02/11/2026 · Interfaz, misiones y lugares

### Agregado / cambiado
- Menú con título de neón, «● REC» y opciones escalonadas.
- Aviso «OBJETIVO ACTUALIZADO»; página de Misiones en la mochila.
- Minimapa con barrido de radar; pizarrones y relojes detenidos.

### Corregido
- Foco diferido al primer botón habilitado.
- El aviso compara con el último objetivo mostrado.

## [0.14.0] · 26/10/2026 · Atmósfera, historia y tablero

### Agregado / cambiado
- Introducción y finales narrados.
- Cordura a cero convierte a Lalo en Eco (expediente cerrado).
- Archivero por nivel, radio de Don Chuy, Archivo 001.
- Tablero rediseñado con chispas y medidor de aguja.

### Corregido
- Prueba documentada como dependiente de autoload.
- Circuito reparado se conmuta sin repetir.

## [0.13.0] · 19/10/2026 · Campaña de cuatro etapas (referencia del GDD)

### Agregado / cambiado
- Campaña revisada: expediente, Cómputo, patio, Prefecta, Talleres, reporte y caseta.
- USB visible al excavar y recogida separada.
- 21 comprobaciones de campaña sin fallos.

### Corregido
- Colisiones desactivadas en el lugar inactivo.
- La USB solo se entrega con una interacción después de excavar.

## [0.12.0] · 17/10/2026 · Paredes, reservas y exploración

### Agregado / cambiado
- Paredes con base y coronación alineadas.
- Cordura: 1 punto cada 10 s; mochila de seis espacios.
- Memoria de ruido del Archivero de 10 s.

### Corregido
- La tienda no cobra si no hay espacio.
- El plano guarda exploración y límites.

## [0.11.0] · 16/10/2026 · Ambientes y ocho productos

### Agregado / cambiado
- Cuatro ambientes por zona en el bus Ambiente con reverberación.
- Pasos en baldosa para baños; ocho productos en la tienda (pixel art propio).

### Corregido
- Fundido entre capas por zona.
- Goteo posicional solo en baños.

## [0.10.0] · 15/10/2026 · Tienda de la cafetería

### Agregado / cambiado
- Tienda con cuatro productos a $1 con imagen.
- Guardado al cerrar la tienda en lugar seguro.

### Corregido
- Compra bloqueada sin saldo.
- Recuperaciones limitadas al máximo.

## [0.9.0] · 15/10/2026 · Mochila y cordura

### Agregado / cambiado
- Mochila con paginación y objetos combinados.
- Cordura con pérdida por tiempo y recuperación en luz segura.

### Corregido
- Una sola fuente de pérdida.
- Menús, plano y mochila pausan el desgaste.

## [0.8.0] · 15/10/2026 · Marcha, refugios y Ecos

### Agregado / cambiado
- Marcha completa de Lalo sincronizada con el movimiento.
- La de Cómputo flota sin mover su punto de interacción.
- Altavoz escolar y voces de los Ecos (qubodup, CC0).

### Corregido
- El reposo restaura el sprite original.
- El error conserva cables y circuito.

## [0.7.0] · 14/10/2026 · Radar, plano y reserva de sigilo

### Agregado / cambiado
- Radar siempre visible y plano con gatillos del mando.
- Reserva de sigilo de 20 s.
- Pasos Kenney y puerta Iron Door (CC0).

### Corregido
- La misma acción cierra el plano y continúa.
- Consumo exacto de 5 puntos/s.

## [0.6.0] · 12/10/2026 · Mapa y guía de objetivos

### Agregado / cambiado
- Plano completo y guía con ruta dorada al siguiente objetivo (MAPA_Y_GUIA_V6).
- Rutas de misión por nivel.

### Corregido
- Ruta extendida hasta la salida.
- Al cargar, jugador y enemigo se recolocan en puntos seguros.

## [0.5.0] · 10/10/2026 · Tensión y tablero eléctrico

### Agregado / cambiado
- Puzle del tablero: cuatro cables por color y número, medidor 40–60 %.
- Archivero con patrulla e investigación por ruido.
- Primeros efectos sintetizados (relé, chispa, interruptor).

### Corregido
- Pausa congela el reloj de reparación.
- A / Cruz y Enter conectan el cable desde el foco GUI.

## [0.4.0] · 08/10/2026 · Campus compacto e inventario

### Agregado / cambiado
- Campus exterior compactado de 7200 a 4200 px de alto (CAMPUS_COMPACTO_V4).
- Inventario, llaves, linterna y batería en la interfaz.
- Migración de partidas antiguas a la nueva distribución.

### Corregido
- Distribución nueva con ruta directa.
- Migración de posiciones a pasillos libres.

## [0.3.0] · 05/10/2026 · Interacción, diálogos y sigilo base

### Agregado / cambiado
- Interacción por cercanía con indicador.
- Puertas, cajones y objetos recogibles; cuadros de diálogo que detienen el control.
- Primer sigilo: agacharse y escondites (MEJORAS_SIGILO_V3).
- Prompts de sprites v3 para Lalo y mobiliario.

### Corregido
- Rayo de visibilidad antes de permitir la interacción.
- La protección depende de iniciar la entrada antes de la captura.

## [0.2.0] · 29/09/2026 · Prototipo de Lalo

### Agregado / cambiado
- Movimiento en cuatro direcciones, caminar 112 px/s y correr 205 px/s.
- Colisiones con paredes y mobiliario.
- Cámara con seguimiento y límites; animaciones de reposo y caminata.
- Primera exportación de prueba.

### Corregido
- La animación responde al desplazamiento real (get_real_velocity).
- Límites de cámara por zona.

## [0.1.0] · 22/09/2026 · Preproducción y estructura

### Agregado / cambiado
- Proyecto Godot 4.7 con renderizador GL Compatibility y resolución 1280×720.
- Carpetas assets/, src/, scenes/ y escena de prueba.
- Acciones de entrada: mover, correr, interactuar y linterna.

### Corregido
- Se acordó Godot 4.7 para todo el equipo.
- Se agregó .gitignore para .godot/, partidas y compilados.
