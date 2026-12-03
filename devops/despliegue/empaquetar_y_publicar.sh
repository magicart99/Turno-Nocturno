#!/usr/bin/env bash
# Script 4/4 · Generación del despliegue.
# Exporta el Archivo Master (Windows), Linux y Web, los empaqueta en ZIP con instrucciones y
# créditos, y calcula sumas SHA-256. GitHub Actions sube estos ZIP a GitHub Releases y publica
# la versión Web en GitHub Pages.
# Uso: GODOT=/ruta/godot VERSION=v1.0.0 bash devops/despliegue/empaquetar_y_publicar.sh
set -euo pipefail

GODOT="${GODOT:-godot}"
VERSION="${VERSION:-$(git describe --tags --always 2>/dev/null || echo dev)}"
SALIDA=build/publicar
rm -rf build/windows build/linux build/web "$SALIDA"
mkdir -p build/windows build/linux build/web "$SALIDA"

# La versión del binario sale de la etiqueta (v1.2.3 → 1.2.3).
NUMERO="${VERSION#v}"
sed -i "s/^config\/version=.*/config\/version=\"${NUMERO}\"/" project.godot

echo "» Exportando Windows (Archivo Master)…"
"$GODOT" --headless --path . --export-release "Windows Desktop" build/windows/TurnoNocturno.exe
echo "» Exportando Linux…"
"$GODOT" --headless --path . --export-release "Linux" build/linux/TurnoNocturno.x86_64
chmod +x build/linux/TurnoNocturno.x86_64
echo "» Exportando Web…"
"$GODOT" --headless --path . --export-release "Web" build/web/index.html

for plataforma in windows linux; do
  cp devops/despliegue/LEEME_JUGADOR.txt "build/$plataforma/LEEME.txt"
  (cd build && zip -qr "../$SALIDA/TurnoNocturno_${VERSION}_${plataforma}.zip" "$plataforma")
done
(cd build && zip -qr "../$SALIDA/TurnoNocturno_${VERSION}_web.zip" web)
(cd "$SALIDA" && sha256sum ./*.zip > SHA256SUMS.txt)
ls -la "$SALIDA"
