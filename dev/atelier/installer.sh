#!/usr/bin/env bash
# Recrée l'atelier de test dans un conteneur neuf (idempotent : ce qui est déjà là n'est pas refait).
#
#   bash dev/atelier/installer.sh [--import]
#   W=<dossier de travail> bash dev/atelier/installer.sh        (défaut : /tmp/claude-0/s/268006778698/scratchpad)
#
# 1. paquets : Vulkan logiciel (lavapipe : mesa-vulkan-drivers), Xvfb, xauth, polices, Pillow, NumPy… ;
# 2. Godot <version> stable Linux dans $W/godot/Godot_v<version>-stable_linux.x86_64 ;
# 3. modèles d'export Windows ET Linux (release et debug) dans ~/.local/share/godot/export_templates/<version>.stable/ ;
# 4. liens $W/run_all_033.sh, $W/preview.sh, $W/stats.py, $W/pck_list.py, $W/planche.py vers dev/atelier/ ;
#    verrou partagé $W/godot_render.lock ;
# 5. vérifications : version de Godot, périphérique Vulkan (llvmpipe) ;
# 6. avec --import : import du projet sans rendu (godot --headless --path godot --import).
# Les téléchargements viennent des « Releases » de godotengine/godot (mêmes adresses que
# .github/workflows/godot-windows.yml).
set -euo pipefail
W="${W:-/tmp/claude-0/s/268006778698/scratchpad}"
V="${GODOT_VERSION:-4.7.2}"
ATELIER="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
P="$(cd "$ATELIER/../../godot" && pwd)"
GODOT="$W/godot/Godot_v${V}-stable_linux.x86_64"
T="$HOME/.local/share/godot/export_templates/${V}.stable"
BASE="https://github.com/godotengine/godot/releases/download/${V}-stable"
mkdir -p "$W"

etape() { echo; echo "== $*"; }

# ------------------------------------------------------------------ 1. paquets
etape "paquets"
PAQUETS="mesa-vulkan-drivers libvulkan1 vulkan-tools xvfb xauth fonts-dejavu-core libgl1 libglx-mesa0 libegl1
libxcursor1 libxinerama1 libxrandr2 libxi6 libxkbcommon0 libpulse0 libfontconfig1 python3 python3-pil python3-numpy
unzip zip curl ca-certificates util-linux"
if apt-cache show libasound2t64 > /dev/null 2>&1; then PAQUETS+=" libasound2t64"; else PAQUETS+=" libasound2"; fi
MANQUE=""
for p in $PAQUETS; do dpkg -s "$p" > /dev/null 2>&1 || MANQUE+=" $p"; done
if [ -n "$MANQUE" ]; then
	echo "à installer :$MANQUE"
	export DEBIAN_FRONTEND=noninteractive
	apt-get update -q
	# shellcheck disable=SC2086
	apt-get install -y -q --no-install-recommends $MANQUE
else
	echo "déjà là"
fi

# ------------------------------------------------------------------ 2. Godot
etape "Godot $V"
if [ -x "$GODOT" ]; then
	echo "déjà là : $GODOT"
else
	DL=$(mktemp -d "$W/dl_godot.XXXX")
	curl -sSfL -o "$DL/godot.zip" "$BASE/Godot_v${V}-stable_linux.x86_64.zip"
	mkdir -p "$W/godot"
	unzip -o -q "$DL/godot.zip" -d "$W/godot"
	rm -rf "$DL"
	chmod +x "$GODOT"
	echo "installé : $GODOT"
fi

# ------------------------------------------------------------------ 3. modèles d'export
etape "modèles d'export $V (Windows et Linux)"
MODELES="windows_release_x86_64.exe windows_debug_x86_64.exe linux_release.x86_64 linux_debug.x86_64 version.txt"
mkdir -p "$T"
MANQUE=""
for m in $MODELES; do [ -s "$T/$m" ] || MANQUE+=" templates/$m"; done
if [ -n "$MANQUE" ]; then
	DL=$(mktemp -d "$W/dl_modeles.XXXX")
	echo "téléchargement des modèles (environ 1 Go)…"
	curl -sSfL -o "$DL/templates.tpz" "$BASE/Godot_v${V}-stable_export_templates.tpz"
	# shellcheck disable=SC2086
	unzip -o -q -j "$DL/templates.tpz" $MANQUE -d "$T"
	rm -rf "$DL"
fi
ls -la "$T"

# ------------------------------------------------------------------ 4. liens et verrou
etape "liens dans $W"
ln -sfn "$ATELIER/run_all.sh" "$W/run_all_033.sh"
for f in preview.sh stats.py pck_list.py planche.py; do ln -sfn "$ATELIER/$f" "$W/$f"; done
touch "$W/godot_render.lock"
ls -la "$W/run_all_033.sh"

# ------------------------------------------------------------------ 5. vérifications
etape "vérifications"
"$GODOT" --version
vulkaninfo --summary 2> /dev/null | grep -E 'deviceName|driverName' || echo "ATTENTION : vulkaninfo ne voit aucun périphérique"
swapon --show || true
free -g | head -2

# ------------------------------------------------------------------ 6. import
if [ "${1:-}" = --import ]; then
	etape "import du projet sans rendu"
	timeout 3000 "$GODOT" --headless --path "$P" --import 2>&1 | grep -aE 'ERROR|Parse Error|SCRIPT ERROR' | grep -v ALSA || true
	echo "import fini"
fi
echo
echo "Atelier prêt. Suite rapide : OUT=$W/essai bash $ATELIER/run_all.sh analyse textes principal"
