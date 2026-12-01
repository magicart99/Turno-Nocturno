# Ajustes que el GDD necesita para coincidir con la versión 1.0.0 (v18)

Revisión hecha sección por sección contra el código de la v18. Todo lo que no aparece aquí ya coincide (valores de movimiento, sigilo, batería, puzle eléctrico, memoria de ruido, excavación, mochila de seis, tabla de la cafetería, controles base, guardado y finales).

| Sección del GDD | Dice ahora | Debe decir (juego v18) |
|---|---|---|
| Portada / 14 | Referencia «v13 del 19 de octubre» | Versión Master 1.0.0 (v18), 27 de noviembre de 2026 |
| 1.2 Plataforma | PC con Windows | Windows (Archivo Master `.exe`); también Linux y Web exportados |
| 1.2 Estado de producción | Prototipo jugable… pendiente de ajuste final | Versión Master con campaña completa, cinemáticas y dos finales |
| 3 (nueva subsección) | — | **Cinemáticas:** intro (Lalo llega en carro con la hoja de no adeudo, Don Chuy, sala de espera, reloj 00:00, apagón, Archivero); N1 primer encuentro; N2 patio; N3 servicios; N4 estacionamiento; previa de decisión; finales A y B con créditos. Todas se omiten manteniendo Esc / B |
| 3.1 paso 5 | «Apagar el monitor y ayudarla» | Igual (el juego ya usa ese texto); asustarla con «Desconectar de golpe» la hace gritar y atrae al Archivero (plan de trabajo, semana 7) |
| 3.5 Finales | Tabla de requisitos | Agregar: la **pantalla de Decisión Final** muestra ambas opciones y marca ✔/✖ cada requisito de la liberación (USB, Sello Roto, cordura ≥ 50). Final A se titula «Cierre de turno» y Final B «Liberación» |
| 5.5 Tabla del Archivero | Patrulla 65 · investigación 142 · «pendiente de coherencia de balance» | Tabla única por nivel (px/s): N1 55/88 · N2 65/98 · N3 65/98 · N4 72/116. Lalo corre a 205: siempre puede huir si administra su resistencia. Se elimina el pendiente |
| 5.7 Inspecciones | Particularidad actual / pendiente | Las revisiones de agua, cafetería y baños se resuelven con la **decisión correcta del diálogo**; la respuesta equivocada hace ruido o no completa. Se retira la permanencia de 6 s en campaña |
| 6.3 Cafetería | El contacto con el estante, el mostrador o el refrigerador abre la tienda; productos con marca (Sabritas, Coca-Cola, Marías Gamesa) | La tienda se abre **solo con el botón de interactuar** en el mostrador. Productos genéricos con los mismos efectos: Papas de limón, Churritos, Agua mineral, Chocolate, **Papas naturales**, **Papas adobadas**, **Refresco de cola** (45 s de menor gasto al correr) y **Galletas de vainilla**. Se elimina la nota sobre nombres comerciales |
| 6.1 Economía | Monedas | Monedas pequeñas (arte nuevo) dentro del edificio principal y en el campus; ninguna en el estacionamiento ni junto a la caseta |
| 8.1 / 8.2 HUD | Interfaz comunica cordura, resistencia… | Las barras de cordura, resistencia, pila y sigilo aparecen **al pulsar H (teclado) o la cruceta arriba (mando)** o un instante cuando cambian; objetivos y mensajes se muestran unos segundos y se desvanecen. Controles táctiles en pantalla para móviles y navegador |
| 8.1 Información al jugador | Cordura, resistencia, ruido… | Agregar: subtítulos con nombre de personaje (sin voces), rótulos de lugar y hora, puntaje e intentos en pausa y victoria |
| 8.2 Controles | Tabla | Agregar: **Mantener Esc / Start = omitir cinemática** · **F3 = monitor de rendimiento** |
| 9.1 Arte | Pixel art, iluminación dinámica | Agregar: iluminación dinámica con parpadeos de lámparas y atenuación al paso del Archivero; sacudida de cámara por trauma; barras de cine; tipografías Special Elite (títulos y documentos) y VT323 (monitor) |
| 9.2 Audio | CC0 + síntesis | Agregar: sonidos de cinemáticas y música de intro/final (síntesis original). Espacios `assets/audio/personalizados/` para reemplazarlos sin código |
| 10 Derrota, victoria | Captura → derrota | Agregar: **intentos** contados; **puntaje y calificación del turno (5.0–10.0)**; mejor puntaje guardado; créditos al terminar |
| 11 Alcance técnico | — | Agregar: monitoreo (FPS, RAM, VRAM, registro JSON Lines y trazas con archivo y línea), exportación Windows/Linux/Web y pipeline CI/CD en GitHub Actions |
| 12.1 Evidencia | v13: 21 comprobaciones | v18: `tests/probar_v18_cinematicas.gd` y la suite de `devops/pruebas/ejecutar_pruebas.sh` (resultados en `docs/qa/`) |
| 13 Prioridades pendientes | Altas: velocidad, inspecciones, recorrido manual | Velocidad e inspecciones **resueltas**. Quedan: partida humana completa en el ejecutable, validar mando físico, clasificación por edad y nombres comerciales de la cafetería |
| 14 Fuentes | README, mejoras_v13… | Agregar `src/cinematics/`, `src/ui/decision_final.gd`, `src/core/puntaje.gd`, `devops/monitoreo/monitor.gd`, `docs/versiones/` |
| Equipo (portada) | Cuatro integrantes | Coincide con los créditos del juego y con el reparto de roles 4.2 |
