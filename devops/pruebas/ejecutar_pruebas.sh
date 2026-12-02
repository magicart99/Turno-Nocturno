#!/usr/bin/env bash
# Script 3/4 · Pruebas en el entorno de liberación.
# 1) Verifica que no haya rutas de recursos rotas.  2) Compila todos los scripts GDScript.
# 3) Ejecuta la suite de regresión vigente en modo headless.  4) Escribe un reporte JUnit XML
#    (build/reportes/pruebas.xml) que GitHub Actions muestra como artefacto.
# Uso: GODOT=/ruta/godot bash devops/pruebas/ejecutar_pruebas.sh
set -uo pipefail

GODOT="${GODOT:-godot}"
mkdir -p build/reportes
REPORTE=build/reportes/pruebas.xml
SUITE=(
  tests/verificar.gd
  tests/probar_turno.gd
  tests/probar_campus.gd
  tests/probar_controles.gd
  tests/probar_sigilo.gd
  tests/probar_guia_v6.gd
  tests/probar_mejoras_v12.gd
  tests/probar_mejoras_v13.gd
  tests/probar_mejoras_v16.gd
  tests/probar_mejoras_v17.gd
  tests/probar_tension_v5.gd
  tests/probar_menu_video.gd
  tests/probar_v18_cinematicas.gd
)
# Pruebas históricas (v7–v11, v14) validan reglas que versiones posteriores reemplazaron
# (cordura, tienda, velocidades); se conservan como registro y no forman parte de la regresión.
fallos_totales=0
casos=""

echo "» 1/3 Rutas de recursos"
if python3 tools/verificar_rutas.py | tee build/reportes/rutas.txt | grep -q "inexistentes: 0"; then
  casos+="<testcase classname=\"rutas\" name=\"referencias_estaticas\"/>"
else
  fallos_totales=$((fallos_totales+1))
  casos+="<testcase classname=\"rutas\" name=\"referencias_estaticas\"><failure>Rutas rotas</failure></testcase>"
fi

echo "» 2/3 Compilación de scripts"
errores_script=$("$GODOT" --headless --path . --quit 2>&1 | grep -c "SCRIPT ERROR" || true)
if [ "$errores_script" = "0" ]; then
  casos+="<testcase classname=\"compilacion\" name=\"gdscript\"/>"
else
  fallos_totales=$((fallos_totales+1))
  casos+="<testcase classname=\"compilacion\" name=\"gdscript\"><failure>$errores_script errores de script</failure></testcase>"
fi

echo "» 3/3 Suite de regresión"
for prueba in "${SUITE[@]}"; do
  nombre=$(basename "$prueba" .gd)
  salida=$(timeout 300 "$GODOT" --headless --path . -s "$prueba" 2>&1)
  echo "$salida" > "build/reportes/$nombre.log"
  ok=$(echo "$salida" | grep -c "^OK" || true)
  fallo=$(echo "$salida" | grep -E "^FALLO|^FAIL|SCRIPT ERROR|RESULTADO: [1-9]" | head -5)
  if [ -z "$fallo" ]; then
    echo "  ✔ $nombre ($ok comprobaciones)"
    casos+="<testcase classname=\"regresion\" name=\"$nombre\"><system-out>$ok comprobaciones</system-out></testcase>"
  else
    echo "  ✖ $nombre"; echo "$fallo" | sed 's/^/      /'
    fallos_totales=$((fallos_totales+1))
    casos+="<testcase classname=\"regresion\" name=\"$nombre\"><failure><![CDATA[$fallo]]></failure></testcase>"
  fi
done

total=$(( ${#SUITE[@]} + 2 ))
echo "<?xml version=\"1.0\" encoding=\"UTF-8\"?><testsuite name=\"TurnoNocturno\" tests=\"$total\" failures=\"$fallos_totales\">$casos</testsuite>" > "$REPORTE"
echo "Resultado: $fallos_totales fallos de $total grupos · reporte en $REPORTE"
exit $(( fallos_totales > 0 ? 1 : 0 ))
