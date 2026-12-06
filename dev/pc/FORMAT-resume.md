# Format de resume.txt

Le fichier `resume.txt` est un document JSON UTF-8 sans BOM, terminé par un saut de ligne LF. Les clés ci-dessous sont toujours présentes et leur ordre est indifférent pour la lecture. Les nombres utilisent le point décimal. Une valeur indisponible vaut `null`. Les tableaux restent des tableaux avec zéro ou un élément.

## Objet racine

| Clé | Type | Valeur |
| --- | --- | --- |
| `format` | chaîne | `dontplay-pc/1` |
| `id` | chaîne | Nom du dossier, au format UTC `yyyy-MM-dd_HH-mm-ss-fffZ` |
| `commit` | chaîne ou null | SHA Git du projet mesuré |
| `godot` | chaîne | `4.7.2` |
| `carte` | chaîne ou null | Première ligne d’identification de l’adaptateur relevé, sans le préfixe du moteur. Exemple `NVIDIA GeForce RTX 3070` |
| `etat` | chaîne | `ok` si aucune erreur de mesure. Sinon `echec` |
| `essais` | tableau d’objets | Un objet par résolution, dans l’ordre demandé |
| `erreurs` | tableau d’objets | Erreurs de préparation et de mesure, dans l’ordre du journal |

Chaque objet dans `essais` a les clés `resolution` (chaîne `LxH` à chiffres entiers, par exemple `2560x1440`), `banc`, `apercus` et `autotest`. Ces trois dernières contiennent chacune un objet d’étape.

Chaque objet dans `erreurs` contient `resolution` (chaîne `LxH` ou `null` durant la préparation), `etape` (`preparation`, `banc`, `apercus` ou `autotest`) et `message` (chaîne). Les journaux intégraux restent dans le dossier de l’étape, y compris lorsque seuls les 25 premiers messages d’erreur distincts sont repris dans le résumé. Le statut de l’envoi GitHub est affiché dans le terminal.

## Champs communs aux étapes

| Clé | Type | Valeur |
| --- | --- | --- |
| `etat` | chaîne | `non_lance`, `ok` ou `echec` |
| `code_sortie` | entier ou null | Code renvoyé par le processus Godot, y compris après un arrêt forcé |
| `delai_depasse` | booléen | `true` si le kit a arrêté Godot au délai maximal |
| `secondes` | nombre ou null | Durée du lancement, arrêt compris, arrondie au centième |
| `carte` | chaîne ou null | Adaptateur sélectionné par Godot pour cette étape |
| `mode` | chaîne ou null | `plein_ecran` ou `fenetre`, observé par Godot |
| `resolution_mesuree` | chaîne ou null | Taille de la fenêtre au démarrage de la scène, sous la forme `LxH` |

## Champs supplémentaires de banc

`niveaux` est un objet avec quatre clés fixes `basse`, `moyenne`, `elevee` et `ultra`. La valeur d’un niveau vaut `null` si les 12 vues à la bonne taille et à la bonne qualité effective n’ont pas été validées sur la RTX 3070 en Vulkan Forward+. Sinon, elle est un objet de cinq nombres.

| Clé | Valeur |
| --- | --- |
| `ips_moy` | Moyenne harmonique des 12 i/s moyens tels qu’arrondis dans `banc.csv`, arrondie au dixième |
| `ips_1pc_bas` | Plus petit 1 % bas des 12 vues. Pour une vue, le banc calcule l’inverse du 99e centile des durées d’image, en i/s |
| `image_max_ms` | Plus longue durée d’une image mesurée sur les 12 vues, en ms, hors chauffe et arrondie au millième dans le CSV |
| `vram_godot_max_mio` | Maximum vidéo remonté par Godot, en Mio |
| `ram_godot_max_mio` | Maximum de `Performance.MEMORY_STATIC` remonté par Godot, en Mio |

Le CSV Godot utilise le séparateur `;` et garde ses colonnes d’origine, suivies de `ms_max` en dernière colonne.

## Champs supplémentaires d’apercus et autotest

Les deux objets contiennent `jpeg` (entier, nombre de captures JPEG produites, 0 par défaut). `autotest` contient aussi les champs suivants.

| Clé | Type | Valeur |
| --- | --- | --- |
| `mem_echantillons` | entier | Nombre de relevés du processus, 0 par défaut |
| `ram_residente_max_mio` | nombre ou null | Maximum de la mémoire résidente échantillonnée (working set), en Mio |
| `ram_privee_max_mio` | nombre ou null | Maximum de la mémoire privée échantillonnée (private bytes), en Mio |
| `nvidia_smi` | chaîne | `non_lance` avant la collecte, `absent` si l’outil manque, `indisponible` si aucun relevé vidéo n’a abouti, `partiel` pour une collecte incomplète, `ok` si tous les relevés ont abouti |
| `vram_carte_max_mio` | nombre ou null | Maximum échantillonné de la mémoire vidéo utilisée sur la RTX 3070 entière, en Mio |
| `vram_carte_total_mio` | nombre ou null | Capacité remontée par `nvidia-smi` pour cette carte, en Mio |

L’en-tête exact de `autotest/memoire.csv` est le suivant.

```text
utc;elapsed_ms;pid;ram_residente_mio;ram_privee_mio;gpu_index;vram_carte_mio;vram_total_mio
```

`utc` est un horodatage ISO 8601 UTC, `elapsed_ms` le temps écoulé depuis le lancement, `pid` l’identifiant du processus Godot. Les trois colonnes GPU sont vides si `nvidia-smi` n’a pas fourni de relevé. Les maxima de cette étape proviennent des échantillons.
