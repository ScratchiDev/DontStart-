# Atelier de test de « Don't Play »

Outils de test et d'image du projet, rangés hors du projet Godot (`godot/`) : ils ne sont donc jamais
exportés dans le jeu. Ils remplacent les scripts du dossier de travail perdus avec l'ancien conteneur
(`run_all_032.sh`, `run_all_033.sh`, `preview.sh`, `stats.py`, `pck_list.py`, planches avant/après).

Dossier de travail : la variable `W`. Par défaut, c'est `/tmp/claude-0/s/268006778698/scratchpad`.
Godot y est installé (`$W/godot/Godot_v4.7.2-stable_linux.x86_64`), le verrou partagé est
`$W/godot_render.lock`, et `$W/run_all_033.sh` est un lien vers `run_all.sh`.

## Fichiers

| Fichier | Rôle |
|---|---|
| `installer.sh` | Recrée tout dans un conteneur neuf. Il est idempotent : relancé, il ne refait que ce qui manque. |
| `run_all.sh` | La suite de tests (environ 60 variantes) avec un résumé par variante. |
| `preview.sh` | Les aperçus de pièces : 6 vues par pièce, en option le style rétro ou d'autres arguments du jeu. |
| `stats.py` | La luminance d'images ou d'un dossier : médiane, % de pixels sous 4/255, 99e centile, % de pixels écrêtés. |
| `pck_list.py` | Le contenu d'un `.pck` Godot 4 : total par dossier, plus gros fichiers, alerte si `tests/` ou `tools/` y sont. |
| `planche.py` | La planche avant/après pour l'auteur, en JPEG. |
| `analyse_tout.gd` | Compile tous les scripts `.gd` du projet (y compris `scripts/ui/` et `tests/`). La variante `analyse` le lance. |

## Installer (conteneur neuf)

```bash
bash dev/atelier/installer.sh --import      # paquets, Godot 4.7.2, modèles d'export, liens, import du projet
```

Le script fait six choses :

- Il installe les paquets : `mesa-vulkan-drivers` (Vulkan logiciel « lavapipe »), `libvulkan1`, `vulkan-tools`, `xvfb`, `xauth`, des polices DejaVu, Pillow, NumPy, etc.
- Il installe Godot 4.7.2 stable pour Linux dans `$W/godot/`.
- Il installe les modèles d'export dans `~/.local/share/godot/export_templates/4.7.2.stable/` : `windows_release_x86_64.exe`, `windows_debug_x86_64.exe`, `linux_release.x86_64`, `linux_debug.x86_64` et `version.txt`.
- Il crée les liens `$W/run_all_033.sh`, `$W/preview.sh`, `$W/stats.py`, `$W/pck_list.py` et `$W/planche.py`.
- Il vérifie la version de Godot et que Vulkan voit bien le périphérique `llvmpipe`.
- Avec `--import`, il importe le projet sans rendu.

Un lancement avec rendu doit afficher dans son journal :
`Vulkan 1.4.318 - Forward+ - Using Device #0: Unknown - llvmpipe (LLVM 20.1.2, 256 bits)`.

## Règles des lancements avec rendu (appliquées par `run_all.sh` et `preview.sh`)

- **Un seul Godot rendu à la fois** sur la machine : `flock $W/godot_render.lock …`. Attendre le verrou est normal.
  Le délai (`timeout`) et la durée affichée comptent à partir du moment où le verrou est obtenu.
- **Xvfb et `--resolution` ont la même taille** : `xvfb-run -a -s "-screen 0 960x540x24" … --resolution 960x540`.
- **`XDG_DATA_HOME` est neuf** pour chaque variante, ce qui donne un `user://` isolé, dans `OUT/<variante>/xdg`.
  Les caches de shaders de ce `user://` sont effacés à la fin. Pour les garder : `ATELIER_GARDER=1`.
- Chaque lancement a un `timeout`. Les processus restants de la variante sont tués à la fin : chaque lancement porte
  `--atelier=<dossier>` après `--`, ce qui permet de les retrouver.
- **Mémoire** : la machine a 15 Go sans swap. En profil complet (`--rendu-complet`) sous lavapipe, Godot monte à
  environ 13,5 Go, et à environ 17 Go avec FSR 2. La variante `complet` ajoute donc `--aa-elevee=smaa`. Un swap
  temporaire est permis, un seul à la fois sur la machine (vérifier d'abord avec `swapon --show`) :
  ```bash
  swapon --show                                     # rien : on peut en créer un
  fallocate -l 8G $W/swapfile && chmod 600 $W/swapfile && mkswap $W/swapfile && swapon $W/swapfile
  …                                                 # la suite
  swapoff $W/swapfile && rm -f $W/swapfile
  ```

## La suite : `run_all.sh`

```bash
OUT=<dossier> bash dev/atelier/run_all.sh [variante|groupe …]   # sans argument : groupe « tout »
bash dev/atelier/run_all.sh --liste                             # variantes, groupes, délais, arguments
OUT=<dossier> bash dev/atelier/run_all.sh --resume              # résumé de tout ce qui est passé dans OUT
```

Exemple, la suite rapide : `OUT=$W/essai bash dev/atelier/run_all.sh analyse textes principal`.

Ce que produit chaque variante :

- un dossier `OUT/<variante>/` qui contient `journal.log` (journal complet), `shots/` (captures), `xdg/` (son `user://`)
  et `resultat.txt` ;
- une ligne de résumé dans `OUT/resume.txt` (le fichier garde tous les passages) :
  `nom  OK|ÉCHEC  durée · vérif n · B16 … ms · GI … ms · C8 … s · B5 … s · Q… · étages gp=… amis=…`.
  En cas d'échec, la ligne est suivie des motifs et des lignes fautives (numéro de ligne dans `journal.log`).

Une variante est en **ÉCHEC** dans chacun de ces cas :

- le code de sortie n'est pas 0, ou le délai est dépassé (code 124) ;
- la ligne attendue est absente (`AUTOTEST OK`, `BANC CRÉATURE OK`, …) ;
- une ligne contient « ÉCHEC », « SCRIPT ERROR », « Parse Error » ou « SHADER ERROR » ;
- une limite est dépassée : B16 (construction de la maison) ≥ 3375 ms, GI (cuisson VoxelGI) ≥ 1425 ms ou C8 (parcours
  principal) ≥ 900 s. Ces limites ne s'appliquent pas au profil complet sur rendu logiciel, et le jeu ne les y vérifie
  pas non plus.

La **dernière ligne** de la sortie est `TOUT OK` ou `ÉCHECS : <liste>`. Le fichier `OUT/resume_total.txt`
reprend le dernier passage de chaque variante présente dans OUT, avec un tableau Q1 à Q5 et la même dernière
ligne. Relancer une variante coupée dans le même OUT met ce résumé à jour.

**Attention** : ne modifiez jamais `run_all.sh` en place pendant qu'une suite tourne, car bash relit le fichier en
cours d'exécution. Écrivez une copie, puis faites `mv`.

### Variantes

Les variantes de type autotest se lancent avec rendu, sous la forme `godot … -- --autotest --shots=… <arguments>`.

| Groupe | Variantes | Ce qu'elles vérifient |
|---|---|---|
| rapide | `analyse` | Import sans rendu, `tests/parse_check.tscn` (« ANALYSE OK ») et `analyse_tout.gd` (tous les `.gd`). |
| | `textes` | `python3 godot/tools/check_texts.py` (« textes OK »). |
| | `principal` | Le parcours principal : A1 à A8, B1 à B18, C1 à C9, B16, C8, B5. |
| parcours | `aurelia` | `--hero=aurelia --sous-titres` (au féminin, sous-titres des sons, C5). |
| | `presence` | `--presence` (P1 à P9, J1 à J3). |
| | `complet` | `--rendu-complet --aa-elevee=smaa` (profil des vraies cartes sur lavapipe ; limites non appliquées). |
| | `absorbe` | `--absorbe` (B15). |
| | `indices` | `--indices` (B13, S.O.S. par la minuterie). |
| qualite | `ultra_logiciel` | `--qualite=ultra` : le parcours principal avec Q3 (en rendu logiciel, jamais au-dessus d'Élevée). |
| | `ecrans` | `--ecrans` : menus et HUD, Q1, Q2, Q5, C5, C6, C7. Son `user://` est vide : c'est un vrai premier lancement. |
| | `migration_033` | `settings.cfg` de la 0.3.3 (`high_quality=false`), `--ecrans --attendu-qualite=basse` (Q2). |
| fins | `fin_suite`, `fin_aube`, `fin_transmission`, `fin_absorbe` | `--seance=<choix>/<saisies> --attendu=<fin>[:<jauge>]` (A5). |
| charger | `charger_C1`, `charger_C2`, `charger_C3`, `charger_031` | `--charger=…` (B17, B14, B18, C9, migration 0.3.1). |
| miroir | `miroir_fixe`, `miroir_retourne`, `miroir_fui`, `miroir_retourne_aurelia` | `--miroir=…` (P4 réel, B11, B12, M9b, C1). |
| seance2 | `seance2_changer`, `seance2_delai`, `seance2_confirmer`, `seance2_absorbe` | `--seance2=…` (C1, C2, C3). |
| apercus | `apercus` | `--preview=mere,gp,amis,couloir,sdb,bureau` (36 captures, B1). |
| | `apercus_basse` | La même chose avec `--qualite=basse` (Q3). |
| | `retro_apercus` | La même chose avec le style rétro dans `settings.cfg` (Q4). |
| sortie | `sortie_reelle` | `tests/relecteur032_sauve_banc.tscn` avec rendu. Part d'une sauvegarde 0.3.1, suit le vrai chemin (sans `--autotest`) de A à D ; Godot doit quitter. |
| | `sortie_vite_B`, `sortie_vite_C`, `sortie_vite_s2abs`, `sortie_vite_conv`, `sortie_vite_conv_bis` | Le même banc avec `--quitter=B`, `--quitter=C`, `--cas=s2abs`, `--cas=convabs --quitter=C`, puis la même chose avec `--pas=8`. |
| c2c3 | `c2c3_fixe`, `c2c3_fui`, `c2c3_temoin` | `tests/verif032_c2c3.tscn`, sans rendu (« VERDICT : CORRECT »). |
| bancs | `banc_creature`, `banc_acoustique`, `banc_geometrie`, `banc_usure`, `banc_seance2`, `banc_finitions` (deux lancements), `banc_stress`, `banc_textes032`, `banc_textes032_jeu`, `banc_sauve_*` (4 cas), `banc_sortie032`, `banc_clovis` | Les bancs de `tests/`, sans rendu. |
| | `banc_devices`, `banc_corr032_ecran` | Les bancs de `tests/` avec rendu. |
| bancs_longs (hors « tout ») | `banc_joueur`, `banc_joueur_fin`, `banc_mains` | Relectures « joueur » et mains. Ils sont longs et ne se lancent que si on les demande. |

Les groupes se combinent, par exemple : `bash run_all.sh rapide qualite fins`. Le groupe `autotest` réunit toutes
les variantes de type autotest.

### Mesures relevées

| Mesure | Ligne lue dans le journal |
|---|---|
| B16 | « B16 : maison construite en N ms » (sinon « maison construite en N ms ») |
| GI | « VoxelGI cuit en N ms » |
| C8 | « C8 : parcours complet joué en N s » |
| B5 | « B5 : S.O.S. N s après les coups » |
| Chrono par pièce | « ÉTAGE <pièce> meublé en N ms » |
| Nombre de vérifications | « N vérifications, k échec(s) » |
| Critères Q vus | lignes « VÉRIF Q1 … » à « VÉRIF Q5 … » |

### Durées mesurées (lavapipe, 4 cœurs, 960×540)

DUREES_A_REMPLIR

## Aperçus : `preview.sh`

```bash
preview.sh <dossier> <pièces> [WxH] [retro] [-- arguments du jeu en plus]
preview.sh $W/prev couloir,sdb
preview.sh $W/prev_ultra mere,gp 960x540 -- --rendu-complet --aa-elevee=smaa
preview.sh $W/prev_retro toutes 960x540 retro
preview.sh $W/etal couloir -- --etalonnage=1.2,1.35:6:1.35
```

Chaque pièce donne 6 vues : 4 coins éclairés par une lampe de service et 2 vues de nuit à la lampe de poche.
Les captures PNG vont dans `<dossier>/` et le journal dans `<dossier>/preview.log`. La dernière ligne donne
le verdict, le nombre de captures et la durée.

## Luminance : `stats.py`

```bash
python3 -I stats.py <image|dossier> […] [--zone=x,y,w,h] [--csv]
python3 -I stats.py $W/prev                                   # tout le dossier
python3 -I stats.py $W/prev/couloir_nuit_a.png --zone=0.25,0.25,0.5,0.5   # le quart central
```

Pour chaque image, le script affiche un tableau : taille, médiane, moyenne, % de pixels sous 4/255, 99e centile,
% de pixels écrêtés (≥ 250). La luminance est calculée en Rec. 709 sur les valeurs 8 bits enregistrées.
La zone se donne en pixels ou en fractions de l'image.

## Contenu d'un paquet : `pck_list.py`

```bash
godot --headless --path godot --export-release "Windows Desktop" build/DontPlay.exe   # ou "Linux"
python3 -I pck_list.py build/DontPlay.pck [--fichiers] [--profondeur=N] [--top=N]
```

Le script lit les formats de paquet 2 (Godot 4.0 à 4.3), 3 et 4 (Godot 4.4 et suivants ; Godot 4.7.2 écrit le format 4),
ainsi qu'un paquet intégré à l'exécutable. Le preset « Linux » intègre le paquet au binaire : on passe alors le
binaire lui-même au script. Vérifié sur l'export Linux du commit 2a49433 : 2033 fichiers, 339 Mo de données, sans
`tests/` ni `tools/`. Les données importées (`.godot/imported/…`) sont comptées avec leur source, retrouvée grâce aux
`.import`. Le script signale tout fichier de `tests/` ou de `tools/` (code de sortie 3 dans ce cas).

## Planche avant/après : `planche.py`

```bash
python3 -I planche.py planche.jpg --avant=<captures 0.3.3> --maintenant=<captures> [noms…] \
    --titre="Le couloir, de nuit" [--etiquettes=etiquettes.tsv] [--stats]
python3 -I planche.py planche.jpg --paire="Couloir de nuit|avant/06.png|apres/06.png" --paire=…
```

La planche fait 2400 px de large : deux images de 1170 px, en colonnes « Avant (0.3.3) » et « Maintenant »,
avec de grandes étiquettes en français. Elle coupe en `planche_2.jpg`, `planche_3.jpg`… au-delà de 6 lignes
(`--par-planche=N`). Le fichier `--etiquettes` contient une ligne `nom<TAB>Étiquette` par image et sert à donner
des étiquettes accentuées. `--stats` ajoute sous chaque image la médiane de luminance, le % de pixels très noirs
et le % de pixels écrêtés.
