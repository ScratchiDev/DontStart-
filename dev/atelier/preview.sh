#!/usr/bin/env bash
# Aperçus de pièces (6 vues par pièce : 4 coins éclairés par une lampe de service, 2 vues de nuit à la lampe).
#
#   preview.sh <dossier> <pièces> [WxH] [retro] [-- arguments du jeu en plus]
#   ex. : preview.sh /tmp/…/prev_couloir couloir,sdb
#         preview.sh /tmp/…/prev_ultra mere,gp 1280x720 -- --rendu-complet --aa-elevee=smaa
#         preview.sh /tmp/…/prev_retro couloir 960x540 retro
#         preview.sh /tmp/…/etal couloir -- --etalonnage=1.2,1.35:6:1.35
#
# Pièces : mere, gp, amis, couloir, sdb, bureau (séparées par des virgules ; « toutes » = les six).
# Captures PNG dans <dossier>/ ; journal <dossier>/preview.log ; user:// neuf dans <dossier>/xdg (caches de
# shaders effacés à la fin). Verrou partagé (un seul Godot rendu à la fois), Xvfb et --resolution de même
# taille. Variables : W, GODOT, P, LOCK, DELAI (s, défaut 1800).
set -u
W="${W:-/tmp/claude-0/s/268006778698/scratchpad}"
ATELIER="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
GODOT="${GODOT:-$W/godot/Godot_v4.7.2-stable_linux.x86_64}"
P="${P:-$(cd "$ATELIER/../../godot" && pwd)}"
LOCK="${LOCK:-$W/godot_render.lock}"
DELAI="${DELAI:-1800}"
APP="Don't Play"

if [ $# -lt 2 ]; then sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 2; fi
D=$1; PIECES=$2; shift 2
[ "$PIECES" = toutes ] && PIECES="mere,gp,amis,couloir,sdb,bureau"
RES=960x540; RETRO=0
while [ $# -gt 0 ]; do
	case "$1" in
		--) shift; break ;;
		retro) RETRO=1; shift ;;
		[0-9]*x[0-9]*) RES=$1; shift ;;
		*) echo "argument inconnu : $1 (attendu : WxH, retro ou -- …)"; exit 2 ;;
	esac
done
mkdir -p "$D"
D=$(cd "$D" && pwd)
rm -rf "$D/xdg"
UD="$D/xdg/godot/app_userdata/$APP"
mkdir -p "$UD"
[ $RETRO = 1 ] && printf '[video]\n\nstyle_retro=true\n\n[accessibilite]\n\navertissement_vu=true\n' > "$UD/settings.cfg"
LOG="$D/preview.log"
echo "aperçus $PIECES · $RES$([ $RETRO = 1 ] && echo ' · rétro') · $* → $D"
t_dem=$(date +%s)
XDG_DATA_HOME="$D/xdg" flock "$LOCK" bash -c 'date +%s > "$1"; shift; exec "$@"' _ "$D/.debut" \
	timeout -k 30 "$DELAI" xvfb-run -a -s "-screen 0 ${RES}x24" \
	"$GODOT" --path "$P" --rendering-driver vulkan --resolution "$RES" \
	-- --autotest --preview="$PIECES" --shots="$D" "$@" --atelier="$D" > "$LOG" 2>&1
code=$?
t1=$(date +%s); t0=$(cat "$D/.debut" 2>/dev/null || echo "$t_dem"); rm -f "$D/.debut"
pkill -9 -f -- "--atelier=$D( |$)" 2>/dev/null
find "$D/xdg" -maxdepth 4 -type d \( -name shader_cache -o -name vulkan \) -prune -exec rm -rf {} + 2>/dev/null
n=$(grep -ac '^capture ' "$LOG")
grep -aE 'Using Device|QUALITÉ effective' "$LOG" | head -2
grep -anE 'ÉCHEC|SCRIPT ERROR|Parse Error|SHADER ERROR' "$LOG" | head -10
verdict=$(grep -aE '^AUTOTEST (OK|ÉCHEC)' "$LOG" | tail -1)
echo "${verdict:-AUTOTEST sans verdict} · code $code · $n captures · $((t1 - t0)) s (+$((t0 - t_dem)) s d'attente du verrou) · journal $LOG"
[ "$code" = 0 ] && [[ "$verdict" == "AUTOTEST OK" ]]
