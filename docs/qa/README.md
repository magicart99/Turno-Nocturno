# QA · evidencia de pruebas

- `v18/resumen_suite.txt` y `v18/pruebas.xml`: ejecución real de `devops/pruebas/ejecutar_pruebas.sh` el 27/11/2026 con Godot 4.7.2 headless. Resultado: **0 fallos en 15 grupos**. Última ejecución: 01/12/2026, versión 1.0.1 (609 comprobaciones de regresión).
- `pruebas_v18_cinematicas.txt`: detalle de la prueba nueva de la v18.
- Exportación verificada: Windows `.exe`, Linux y Web se generan con `export_presets.cfg`; el ejecutable de Linux arrancó fuera del editor y el monitoreo registró `sesion_inicio` y `escena_cargada` (199 ms).
- Pruebas históricas fuera de la regresión: `probar_mejoras_v7` a `v11` y `v14` validan reglas que versiones posteriores reemplazaron (cordura de la v9, tienda de 4 productos de la v10, velocidades anteriores). Ya fallaban igual en la v17 y se conservan como registro.
- Ajustes v18 a pruebas antiguas: `probar_campus` y `probar_guia_v6` incluyen el paso del de Talleres y la recogida separada de la USB (reglas desde la v13); `probar_turno`, `probar_controles` y `probar_sigilo` esperan la aceleración y velocidades vigentes; `probar_menu_video` cuenta la opción «Créditos».
