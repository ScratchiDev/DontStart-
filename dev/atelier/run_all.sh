#!/usr/bin/env bash
# Suite de tests de « Don't Play » (atelier reconstruit ; remplace run_all_032.sh / run_all_033.sh).
#
#   OUT=<dossier> bash run_all.sh [variante|groupe …]     sans argument : toute la suite (groupe « tout »)
#   bash run_all.sh --liste                                variantes, groupes, délais
#   OUT=<dossier> bash run_all.sh --resume                 résumé de toutes les variantes déjà passées dans OUT
#
# Chaque variante : dossier OUT/<variante>/ (journal.log, shots/, xdg/ = user:// neuf), délai (timeout),
# verrou partagé pour tout lancement avec rendu (un seul Godot rendu à la fois sur la machine), Xvfb et
# --resolution de même taille. Échec si : code de sortie ≠ 0, délai dépassé, ligne attendue absente, ou une
# ligne « ÉCHEC », « SCRIPT ERROR », « Parse Error », « SHADER ERROR » ; ou si B16 ≥ 3375 ms, GI ≥ 1425 ms,
# C8 ≥ 900 s (hors profil complet sur rendu logiciel, où le jeu ne les applique pas non plus).
# Dernière ligne : « TOUT OK » ou « ÉCHECS : <liste> ».
#
# (tests/corrections032_parse n'est plus lancé : analyse_tout.gd couvre tests/, et ce banc fige Godot à la
#  sortie — la tâche de fond de sdb.gd, voir tests/parse_check.gd.)
# Variables : W (dossier de travail), GODOT, P (projet Godot), OUT, LOCK, RES (960x540), ATELIER_GARDER=1
# (garde les caches de shaders de user://).
set -u
export LC_ALL=C.UTF-8
W="${W:-/tmp/claude-0/s/268006778698/scratchpad}"
ATELIER="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
GODOT="${GODOT:-$W/godot/Godot_v4.7.2-stable_linux.x86_64}"
P="${P:-$(cd "$ATELIER/../../godot" && pwd)}"
OUT="${OUT:-$W/run_all_out}"
LOCK="${LOCK:-$W/godot_render.lock}"
RES="${RES:-960x540}"
APP="Don't Play"
LIM_B16=3375
LIM_GI=1425
LIM_C8=900
MAUVAIS='ÉCHEC|SCRIPT ERROR|Parse Error|SHADER ERROR'
PIECES="mere,gp,amis,couloir,sdb,bureau"

# ------------------------------------------------------------------ les variantes
# def <nom> <groupe> <genre> <délai s> <scène|-> <réglages|-> <ligne attendue (regex)> [arguments du jeu…]
#   genre : auto (autotest avec rendu), scene_r (scène de tests/ avec rendu), scene_h (sans rendu),
#           analyse, textes. Plusieurs lancements successifs (même user://) : arguments séparés par « ;; ».
#   réglages : retro (settings.cfg style rétro), m033 (settings.cfg de la 0.3.3), s031 (sauvegarde 0.3.1).
declare -A G K T S C WANT A
ORDER=()
def() {
	local n=$1
	ORDER+=("$n"); G[$n]=$2; K[$n]=$3; T[$n]=$4; S[$n]=$5; C[$n]=$6; WANT[$n]=$7
	shift 7
	A[$n]="$*"
}
AT='^AUTOTEST OK'
def analyse      rapide   analyse 600  -  -  'ANALYSE TOUT OK'
def textes       rapide   textes  120  -  -  '^textes OK'
def principal    rapide   auto    1800 -  -  "$AT"
def aurelia      parcours auto    1800 -  -  "$AT" --hero=aurelia --sous-titres
def ultra_logiciel qualite auto   1800 -  -  "$AT" --qualite=ultra
def presence     parcours auto    1800 -  -  "$AT" --presence
def complet      parcours auto    3000 -  -  "$AT" --rendu-complet --aa-elevee=smaa
def fin_suite    fins     auto    900  -  -  "$AT" --seance=2,1,0,1,0,1 --attendu=suite
def fin_aube     fins     auto    900  -  -  "$AT" --seance=2,1,0,1,0,2/aube --attendu=suite:35
def fin_transmission fins auto    900  -  -  "$AT" --seance=2,1,0,1,0,0/Lucas --attendu=transmission
# (jauge : 4 + 3 + 18 + 20 + 28 + 24 = 97 après les cinq choix les plus durs ; un mot faux, +12 : ABSORBÉ)
def fin_absorbe  fins     auto    900  -  -  "$AT" --seance=0,1,0,1,0,2/non --attendu=absorbe
def charger_C1   charger  auto    1500 -  -  "$AT" --charger=C1
def charger_C2   charger  auto    1500 -  -  "$AT" --charger=C2
def charger_C3   charger  auto    1500 -  -  "$AT" --charger=C3
def charger_031  charger  auto    1500 -  -  "$AT" --charger=031
def ecrans       qualite  auto    1200 -  -  "$AT" --ecrans
def migration_033 qualite auto    1200 -  m033 "$AT" --ecrans --attendu-qualite=basse
def miroir_fixe  miroir   auto    1500 -  -  "$AT" --miroir=fixe
def miroir_retourne miroir auto   1500 -  -  "$AT" --miroir=retourne
def miroir_fui   miroir   auto    1500 -  -  "$AT" --miroir=fui
def miroir_retourne_aurelia miroir auto 1500 - - "$AT" --miroir=retourne --hero=aurelia
def absorbe      parcours auto    1200 -  -  "$AT" --absorbe
def indices      parcours auto    1500 -  -  "$AT" --indices
def seance2_changer   seance2 auto 1500 - -  "$AT" --seance2=changer
def seance2_delai     seance2 auto 1500 - -  "$AT" --seance2=delai
def seance2_confirmer seance2 auto 1500 - -  "$AT" --seance2=confirmer
def seance2_absorbe   seance2 auto 1500 - -  "$AT" --seance2=absorbe
def apercus      apercus  auto    1800 -  -  "$AT" --preview=$PIECES
def apercus_basse apercus auto    1800 -  -  "$AT" --preview=$PIECES --qualite=basse
def retro_apercus apercus auto    1800 -  retro "$AT" --preview=$PIECES
# la sortie du jeu par le vrai chemin (sans --autotest), sauvegarde 0.3.1 au départ : Godot doit quitter
SV='SAUVE FINI [0-9]+ vérifications, 0 échec'
def sortie_reelle       sortie scene_r 1800 relecteur032_sauve_banc s031 "$SV"
def sortie_vite_B       sortie scene_r 1500 relecteur032_sauve_banc s031 "$SV" --quitter=B
def sortie_vite_C       sortie scene_r 1500 relecteur032_sauve_banc s031 "$SV" --quitter=C
def sortie_vite_s2abs   sortie scene_r 1500 relecteur032_sauve_banc s031 "$SV" --cas=s2abs
def sortie_vite_conv    sortie scene_r 1500 relecteur032_sauve_banc s031 "$SV" --cas=convabs --quitter=C
def sortie_vite_conv_bis sortie scene_r 1500 relecteur032_sauve_banc s031 "$SV" --cas=convabs --quitter=C --pas=8
# C2 écrit après C3 ? (P4 réel, vrai chemin, sans rendu)
def c2c3_fixe    c2c3     scene_h 900  verif032_c2c3 - 'VERDICT : CORRECT' --cas=fixe
def c2c3_fui     c2c3     scene_h 900  verif032_c2c3 - 'VERDICT : CORRECT' --cas=fui
def c2c3_temoin  c2c3     scene_h 900  verif032_c2c3 - 'VERDICT : CORRECT' --cas=fixe_hors
# bancs de tests/ (rapides)
def banc_creature   bancs scene_h 600 creature_banc   - '^BANC CRÉATURE OK'
def banc_acoustique bancs scene_h 900 acoustique_banc - '^BANC ACOUSTIQUE OK'
def banc_geometrie  bancs scene_h 600 geometrie_banc  - '^GEOMETRIE OK'
def banc_usure      bancs scene_h 600 wear_banc       - '^USURE OK'
def banc_seance2    bancs scene_h 300 seance2_banc    - '^BANC OK'
def banc_finitions  bancs scene_h 600 finitions_banc  - '^FINITIONS OK' ";;" --partie=2
def banc_stress     bancs scene_h 600 finitions_stress - '^STRESS OK'
def banc_textes032  bancs scene_h 600 relecteur032_textes_banc - '^R032 '
def banc_textes032_jeu bancs scene_h 900 relecteur032_textes_jeu - '^R032J BANC OK'
def banc_sauve_absorbe bancs scene_h 900 sauve_banc - '^SAUVE FINI' --cas=absorbe
def banc_sauve_nouvelle bancs scene_h 900 sauve_banc - '^SAUVE FINI' --cas=nouvelle
def banc_sauve_fin_continuer bancs scene_h 900 sauve_banc - '^SAUVE FINI' --cas=fin_continuer
def banc_sauve_p4_100 bancs scene_h 900 sauve_banc - '^SAUVE FINI' --cas=p4_100
def banc_sortie032  bancs scene_h 600 autotest032_sortie - '^SORTIE conv : quit\(\) demandé' --cas=conv
def banc_clovis     bancs scene_h 600 corrections032_clovis - '^CLOVIS FINI'
def banc_devices    bancs scene_r 900 devices_test - '^VÉRIF .* OK'
def banc_corr032_ecran bancs scene_r 900 corrections032_ecran - '^CORR032 FINI [0-9]+ vérifications, 0 échec'
# bancs longs (pas dans « tout ») : la relecture « joueur » et les mains
def banc_joueur     bancs_longs scene_r 2400 joueur_parcours - '^JOUEUR OK' --voie=principal
def banc_joueur_fin bancs_longs scene_r 2400 relecteur032_joueur_fin - 'JOUEUR032 FIN · [0-9]+ vérifications, 0 échec' --voie=presse
def banc_mains      bancs_longs scene_r 2400 mains_banc - '.'

declare -A GROUPES
GROUPES[tout]=""
for n in "${ORDER[@]}"; do
	GROUPES[${G[$n]}]+="$n "
	[ "${G[$n]}" != bancs_longs ] && GROUPES[tout]+="$n "
done
GROUPES[qualite]+="apercus_basse retro_apercus "
GROUPES[autotest]=""
for n in "${ORDER[@]}"; do [ "${K[$n]}" = auto ] && GROUPES[autotest]+="$n "; done

liste() {
	printf '%-26s %-12s %-8s %6s  %s\n' VARIANTE GROUPE GENRE DÉLAI ARGUMENTS
	for n in "${ORDER[@]}"; do
		printf '%-26s %-12s %-8s %5ss  %s %s\n' "$n" "${G[$n]}" "${K[$n]}" "${T[$n]}" "$([ "${S[$n]}" != - ] && echo "tests/${S[$n]}.tscn")" "${A[$n]}"
	done
	echo
	for g in $(printf '%s\n' "${!GROUPES[@]}" | sort); do echo "groupe $g : ${GROUPES[$g]}"; done
}

# ------------------------------------------------------------------ préparation de user://
prep_cfg() {   # $1 = réglages, $2 = dossier user://
	case "$1" in
		retro)
			printf '[video]\n\nstyle_retro=true\n\n[accessibilite]\n\navertissement_vu=true\n' > "$2/settings.cfg" ;;
		m033)   # settings.cfg écrit par la 0.3.3 : la case « Qualité élevée » seule, décochée
			printf '[controls]\n\nmouse_sensitivity=0.0025\n\n[audio]\n\nmaster_volume=1.0\nchuchotements=true\n\n[video]\n\nfullscreen=false\nhigh_quality=false\n\n[accessibilite]\n\nsursauts_reduits=false\neclairs_adoucis=false\nsous_titres_sons=false\navertissement_vu=true\n' > "$2/settings.cfg" ;;
		s031)
			cp "$P/tests/corrections032_sauvegarde_031.json" "$2/sauvegarde.json" ;;
	esac
}

# Lance Godot. $1 = dossier de la variante, $2 = délai, $3 = rendu (1/0), $4 = scène (ou -), reste = args du jeu.
# Le délai et la durée comptent à partir de l'obtention du verrou (premier lancement de la variante).
lance() {
	local d=$1 tmo=$2 rendu=$3 scene=$4
	shift 4
	local sc=()
	[ "$scene" != - ] && sc=("res://tests/$scene.tscn")
	if [ "$rendu" = 1 ]; then
		XDG_DATA_HOME="$d/xdg" flock "$LOCK" bash -c '[ -f "$1" ] || date +%s > "$1"; shift; exec "$@"' _ "$d/debut" \
			timeout -k 30 "$tmo" xvfb-run -a -s "-screen 0 ${RES}x24" \
			"$GODOT" --path "$P" --rendering-driver vulkan --resolution "$RES" "${sc[@]}" -- "$@" --atelier="$d"
	else
		[ -f "$d/debut" ] || date +%s > "$d/debut"
		XDG_DATA_HOME="$d/xdg" timeout -k 30 "$tmo" "$GODOT" --headless --path "$P" "${sc[@]}" -- "$@" --atelier="$d"
	fi
}

nettoie() {   # processus restants de la variante, caches de shaders de son user://
	pkill -9 -f -- "--atelier=$1( |$)" 2>/dev/null
	if [ "${ATELIER_GARDER:-0}" != 1 ]; then
		find "$1/xdg" -maxdepth 4 -type d \( -name shader_cache -o -name vulkan \) -prune -exec rm -rf {} + 2>/dev/null
	fi
}

# ------------------------------------------------------------------ une variante
run_one() {
	local n=$1 d="$OUT/$1"
	rm -rf "$d"
	mkdir -p "$d/shots" "$d/xdg/godot/app_userdata/$APP"
	local ud="$d/xdg/godot/app_userdata/$APP" log="$d/journal.log" code=0 attente=0 t0 t1
	prep_cfg "${C[$n]}" "$ud"
	: > "$log"
	local demande; demande=$(date +%s)
	echo "[$(date +%H:%M:%S)] $n …"
	case "${K[$n]}" in
		analyse)
			date +%s > "$d/debut"
			{ echo "== import"; timeout -k 30 900 env XDG_DATA_HOME="$d/xdg" "$GODOT" --headless --path "$P" --import; echo "== code $?"
			  echo "== tests/parse_check"; lance "$d" 300 0 parse_check; echo "== code $?"
			  echo "== dev/atelier/analyse_tout.gd"
			  XDG_DATA_HOME="$d/xdg" timeout -k 30 300 "$GODOT" --headless --path "$P" -s "$ATELIER/analyse_tout.gd" -- --atelier="$d"; echo "== code $?"
			} >> "$log" 2>&1
			grep -aq '^ANALYSE OK' "$log" || echo "ÉCHEC : tests/parse_check sans « ANALYSE OK »" >> "$log"
			grep -a '^== code [1-9]' "$log" > /dev/null && { echo "ÉCHEC : un lancement de l'analyse a un code non nul" >> "$log"; code=1; }
			;;
		textes)
			date +%s > "$d/debut"
			python3 "$P/tools/check_texts.py" >> "$log" 2>&1; code=$?
			;;
		auto)
			# shellcheck disable=SC2086
			lance "$d" "${T[$n]}" 1 - --autotest --shots="$d/shots" ${A[$n]} >> "$log" 2>&1; code=$?
			;;
		scene_r|scene_h)
			local r=0; [ "${K[$n]}" = scene_r ] && r=1
			local IFS_OLD=$IFS part i=0
			IFS=$'\x1f'
			local parts; parts=$(echo "${A[$n]}" | sed 's/ *;; */\x1f/g')
			for part in $parts; do
				IFS=$IFS_OLD
				i=$((i + 1))
				echo "== lancement $i : ${S[$n]} $part" >> "$log"
				# shellcheck disable=SC2086
				lance "$d" "${T[$n]}" "$r" "${S[$n]}" --shots="$d/shots" $part >> "$log" 2>&1; code=$?
				echo "== code $code" >> "$log"
				[ $code -ne 0 ] && break
				IFS=$'\x1f'
			done
			IFS=$IFS_OLD
			[ "${A[$n]}" = "" ] && [ $i -eq 0 ] && {
				lance "$d" "${T[$n]}" "$r" "${S[$n]}" --shots="$d/shots" >> "$log" 2>&1; code=$?; }
			;;
	esac
	t1=$(date +%s)
	t0=$(cat "$d/debut" 2>/dev/null || echo "$demande")
	attente=$((t0 - demande))
	nettoie "$d"
	bilan "$n" "$d" "$code" $((t1 - t0)) "$attente"
}

# Mesures et verdict d'une variante ; écrit OUT/<variante>/resultat.txt (1re ligne : le résumé).
bilan() {
	local n=$1 d=$2 code=$3 duree=$4 attente=$5 log="$2/journal.log"
	local motifs=() mes="" v
	local b16 gi c8 b5 verif etages q
	b16=$(grep -aoE 'B16 : maison construite en [0-9]+' "$log" | head -1 | grep -oE '[0-9]+$')
	[ -z "$b16" ] && b16=$(grep -aoE '^maison construite en [0-9]+' "$log" | head -1 | grep -oE '[0-9]+$')
	gi=$(grep -aoE 'VoxelGI cuit en [0-9]+' "$log" | head -1 | grep -oE '[0-9]+$')
	c8=$(grep -aoE 'C8 : parcours complet joué en [0-9]+' "$log" | head -1 | grep -oE '[0-9]+$')
	b5=$(grep -aoE 'B5 : S\.O\.S\. [0-9.]+' "$log" | head -1 | grep -oE '[0-9.]+$')
	verif=$(grep -aoE '[0-9]+ vérifications, [0-9]+ échec' "$log" | tail -1 | grep -oE '^[0-9]+')
	etages=$(grep -aoE 'ÉTAGE [a-z_]+ meublé en [0-9]+' "$log" | awk '!seen[$2]++ {printf "%s=%s ", $2, $5}')
	q=$(grep -aoE 'VÉRIF Q[1-5]' "$log" | sort -u | grep -oE 'Q[1-5]' | tr '\n' ' ')
	[ -n "$verif" ] && mes+="vérif $verif · "
	[ -n "$b16" ] && mes+="B16 $b16 ms · "
	[ -n "$gi" ] && mes+="GI $gi ms · "
	[ -n "$c8" ] && mes+="C8 $c8 s · "
	[ -n "$b5" ] && mes+="B5 $b5 s · "
	[ -n "$q" ] && mes+="${q% } · "
	[ -n "$etages" ] && mes+="étages ${etages% } · "
	mes=${mes% · }
	# verdict
	if [ "$code" = 124 ] || [ "$code" = 137 ]; then motifs+=("délai dépassé (${T[$n]} s, code $code)")
	elif [ "$code" != 0 ]; then motifs+=("code de sortie $code"); fi
	grep -aqE -- "${WANT[$n]}" "$log" || motifs+=("ligne attendue absente : « ${WANT[$n]} »")
	local complet_log=0
	case " ${A[$n]} " in *" --rendu-complet "*) complet_log=1 ;; esac
	if [ "${K[$n]}" = auto ] && [ $complet_log = 0 ]; then
		[ -n "$b16" ] && [ "$b16" -ge $LIM_B16 ] && motifs+=("B16 $b16 ms ≥ $LIM_B16")
		[ -n "$gi" ] && [ "$gi" -ge $LIM_GI ] && motifs+=("GI $gi ms ≥ $LIM_GI")
		[ -n "$c8" ] && [ "$c8" -ge $LIM_C8 ] && motifs+=("C8 $c8 s ≥ $LIM_C8")
	fi
	local mauvaises; mauvaises=$(grep -anE "$MAUVAIS" "$log" | head -12)
	[ -n "$mauvaises" ] && motifs+=("$(grep -acE "$MAUVAIS" "$log") ligne(s) fautive(s)")
	local verdict=OK; [ ${#motifs[@]} -gt 0 ] && verdict=ÉCHEC
	local att=""; [ "$attente" -gt 5 ] && att=" (+${attente} s d'attente du verrou)"
	{
		printf '%-26s %-5s %5s s%s · %s\n' "$n" "$verdict" "$duree" "$att" "${mes:-—}"
		for v in "${motifs[@]}"; do echo "    motif : $v"; done
		[ -n "$mauvaises" ] && echo "$mauvaises" | sed 's/^/    | /'
	} > "$d/resultat.txt"
	cat "$d/resultat.txt" | tee -a "$OUT/resume.txt"
}

resume_total() {   # toutes les variantes passées dans OUT (le dernier passage de chacune)
	local ko=() n
	{
		echo "Résumé de $OUT ($(date '+%Y-%m-%d %H:%M'))"
		for n in "${ORDER[@]}"; do
			[ -f "$OUT/$n/resultat.txt" ] || continue
			cat "$OUT/$n/resultat.txt"
			head -1 "$OUT/$n/resultat.txt" | grep -q ' ÉCHEC ' && ko+=("$n")
		done
		echo
		echo "Q1 à Q5 (lignes VÉRIF Q dans les journaux) :"
		for qq in Q1 Q2 Q3 Q4 Q5; do
			printf '  %s : %s OK, %s ÉCHEC\n' "$qq" "$(cat "$OUT"/*/journal.log 2>/dev/null | grep -a "^VÉRIF $qq" | grep -ac ' OK$')" \
				"$(cat "$OUT"/*/journal.log 2>/dev/null | grep -a "^VÉRIF $qq" | grep -ac ' ÉCHEC')"
		done
		if [ ${#ko[@]} -eq 0 ]; then echo "TOUT OK"; else echo "ÉCHECS : ${ko[*]}"; fi
	} > "$OUT/resume_total.txt"
}

# ------------------------------------------------------------------ main
if [ "${1:-}" = --liste ]; then liste; exit 0; fi
mkdir -p "$OUT"
touch "$LOCK" 2>/dev/null
if [ "${1:-}" = --resume ]; then resume_total; cat "$OUT/resume_total.txt"; exit 0; fi
[ -x "$GODOT" ] || { echo "Godot introuvable : $GODOT (lance dev/atelier/installer.sh)"; exit 2; }

VOULUES=()
[ $# -eq 0 ] && set -- tout
for x in "$@"; do
	if [ -n "${GROUPES[$x]+x}" ]; then
		for n in ${GROUPES[$x]}; do VOULUES+=("$n"); done
	elif [ -n "${K[$x]+x}" ]; then
		VOULUES+=("$x")
	else
		echo "variante ou groupe inconnu : $x (voir --liste)"; exit 2
	fi
done
# sans doublons, dans l'ordre demandé
declare -A VU
LISTE=()
for n in "${VOULUES[@]}"; do [ -z "${VU[$n]+x}" ] && { VU[$n]=1; LISTE+=("$n"); }; done

echo "== run_all : ${#LISTE[@]} variante(s) → $OUT (projet $P, $RES, $(date '+%Y-%m-%d %H:%M'))" | tee -a "$OUT/resume.txt"
debut=$(date +%s)
KO=()
for n in "${LISTE[@]}"; do
	run_one "$n"
	head -1 "$OUT/$n/resultat.txt" | grep -q ' ÉCHEC ' && KO+=("$n")
done
resume_total
echo "== durée totale : $(( ($(date +%s) - debut) / 60 )) min ; résumé de tout OUT : $OUT/resume_total.txt" | tee -a "$OUT/resume.txt"
if [ ${#KO[@]} -eq 0 ]; then echo "TOUT OK" | tee -a "$OUT/resume.txt"; exit 0
else echo "ÉCHECS : ${KO[*]}" | tee -a "$OUT/resume.txt"; exit 1; fi
