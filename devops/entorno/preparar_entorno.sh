#!/usr/bin/env bash
# Script 2/4 · Generación del entorno de liberación.
# Descarga Godot 4.7.2 (versión fijada) y sus plantillas de exportación en una carpeta local,
# para que cualquier máquina o runner de GitHub Actions compile exactamente igual.
# Uso: bash devops/entorno/preparar_entorno.sh   (deja el ejecutable en $GODOT_DIR/godot)
set -euo pipefail

GODOT_VERSION="${GODOT_VERSION:-4.7.2}"
GODOT_DIR="${GODOT_DIR:-$HOME/.godot-ci}"
BASE="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable"
PLANTILLAS="$HOME/.local/share/godot/export_templates/${GODOT_VERSION}.stable"

mkdir -p "$GODOT_DIR" "$PLANTILLAS"
if [ ! -x "$GODOT_DIR/godot" ]; then
  echo "» Descargando Godot ${GODOT_VERSION}…"
  curl -sSfL -o "$GODOT_DIR/godot.zip" "$BASE/Godot_v${GODOT_VERSION}-stable_linux.x86_64.zip"
  unzip -q -o "$GODOT_DIR/godot.zip" -d "$GODOT_DIR"
  mv "$GODOT_DIR/Godot_v${GODOT_VERSION}-stable_linux.x86_64" "$GODOT_DIR/godot"
  chmod +x "$GODOT_DIR/godot"
  rm -f "$GODOT_DIR/godot.zip"
fi
if [ ! -f "$PLANTILLAS/windows_release_x86_64.exe" ]; then
  echo "» Descargando plantillas de exportación…"
  curl -sSfL -o "$GODOT_DIR/plantillas.tpz" "$BASE/Godot_v${GODOT_VERSION}-stable_export_templates.tpz"
  unzip -q -o "$GODOT_DIR/plantillas.tpz" -d "$GODOT_DIR"
  for f in linux_release.x86_64 linux_debug.x86_64 windows_release_x86_64.exe windows_debug_x86_64.exe web_nothreads_release.zip web_nothreads_debug.zip version.txt; do
    cp "$GODOT_DIR/templates/$f" "$PLANTILLAS/"
  done
  rm -rf "$GODOT_DIR/templates" "$GODOT_DIR/plantillas.tpz"
fi
"$GODOT_DIR/godot" --version
echo "» Importando recursos del proyecto (genera .godot/)…"
"$GODOT_DIR/godot" --headless --path . --import >/dev/null 2>&1 || true
echo "GODOT=$GODOT_DIR/godot"
