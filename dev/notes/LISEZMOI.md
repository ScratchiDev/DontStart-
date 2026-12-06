# Notes de travail de la passe « triple A » (`dev/notes/`)

L'ancien conteneur a été remplacé. Avec lui ont disparu `plan.json`, `aaa_etude/`, les rapports des lots, les
captures et les scripts du dossier de travail. Ces notes remettent dans le dépôt ce qu'on en a retrouvé, pour
ne plus le perdre si la machine change encore.

Les notes ont été écrites le 06/12/2026, à partir de deux sources :

- le code au commit 2a49433 de la branche `aaa`, lu sans lancement ;
- l'historique de la conversation et des workflows.

Le dossier `dev/` est hors du projet Godot : il n'est jamais exporté dans le jeu. À 2a49433, il n'est pas
encore commité.

## Index

| Fichier | Contenu | État |
|---|---|---|
| `etat_aaa.md` | L'état et l'API de la passe à 2a49433, vérifiés dans le code (fichier:fonction ou fichier:ligne) : couches de rendu (11 à 18) et de collision, Qualite, Main (les 27 clés de `Main.tune`, courbe, LUT, exposition automatique), Builder, Wear, Surfaces, présence et champ de vision, mains, son (Sfx, CreatureSfx, Acoustique), banc d'essai, interface, modes et options de l'autotest, limites des tests. Il remplace `integ4/api_for_next.txt`, perdu. | Complet |
| `defauts.json` | Tous les défauts connus, sans doublons : 55 entrées, dont 36 ouverts et 19 déjà corrigés (avec la preuve). Champs : `id`, `titre`, `gravité`, `pièce`, `preuve`, `fichier`, `correction proposée`, `lot visé` (ETAL-FIN, INTERF-FIN, REPRISES-VISUEL, REPRISES-SON, PERF), `statut`, et `source` (la revue ou le rapport d'origine). | Complet pour ce qu'on a retrouvé (voir « Ce qui est perdu ») |
| `interface_controle.md` | Pour chaque élément demandé à V3-INTERFACE : PRÉSENT ET BRANCHÉ (avec la preuve), INCOMPLET ou MANQUANT, à 2a49433. | Complet, par lecture du code seulement : les tests de l'interface n'ont pas été relancés |
| `plan.md` | Les règles R1 à R6, le but et les critères de V3-PERF et de V4-RECETTE, ceux de V3-ETALONNAGE et de V3-INTERFACE (pour contrôle), les lots de la reprise en cours, les décisions de l'auteur et les questions ouvertes. | Partiel : le texte de R1 et la fin des fiches V3-ETALONNAGE et V3-INTERFACE sont perdus |
| `prologue/` | La conception du prologue dans le bus : la page envoyée à l'auteur, les 4 questions ouvertes, les résumés des propositions, les décisions et consignes. Index dans `prologue/LISEZMOI.md`. | Page auteur et questions complètes ; propositions partielles ; document complet perdu |
| `codex/` | L'audit indépendant de Codex sur 2a49433 (`audit_codex.md`) et la répartition de ses trouvailles entre les lots (`routage.md`). Écrit par un autre agent de la reprise. | Chaque point est à vérifier avant d'être corrigé |

**À voir aussi :**

- `dev/atelier/` : les outils de test et d'image. On y trouve `run_all.sh`, la suite d'environ 60 variantes,
  ainsi que `preview.sh`, `stats.py`, `pck_list.py`, `planche.py`, `analyse_tout.gd` et `installer.sh`. Le
  mode d'emploi est dans `dev/atelier/LISEZMOI.md`.
- Le dossier de travail (non versionné) garde une trace de ce qui a été récupéré :
  - `recup/notif_vague3_etal_interf.txt` : la fin de la vague 3, avec le rapport d'ETAL ;
  - `recup/revue4_et_resultats_v2.txt` ;
  - `recup/wf/` : les scripts des workflows wf1 à wf4.

## Ce qui est perdu

Ces éléments n'ont pas pu être récupérés. Il ne faut pas les réinventer sans le dire.

- **Plan et règles :** `plan.json` en entier, dont le texte exact de R1, la fin des fiches V3-ETALONNAGE et
  V3-INTERFACE (étapes et acceptation) et les fiches des lots des vagues 1 et 2.
- **Rapport final de V3-INTERFACE :** son rapport, ses « requests », ses captures et `planche_interface.jpg`.
  Les tests `ecrans`, `aurelia`, `textes` et `miroir_*` n'ont pas été relancés sur 2a49433.
- **Rapport d'ETAL :** le détail de ses « requests » et de ses tests. Seul le résumé de la notification reste.
- **Réglage final du débordement de la lampe :** ETAL l'avait ramené à 1,2 % sur 45°, mais ce retour n'a
  jamais été commité. Le code dit toujours 2 % sur 58° (défaut ETAL-02).
- **Revues :**
  - `revues_v4.json` en entier : il ne reste que les titres, les fichiers et les gravités ;
  - les tableaux d'état complets des 32 et 20 défauts de la revue 3 (tronqués dans l'historique).
- **`integ4/api_for_next.txt` en entier :** il est remplacé par `etat_aaa.md`, revérifié dans le code.
- **Prologue :**
  - le document complet `prologue_bus.md` (27 909 mots) ;
  - les propositions B et C complètes, la synthèse et la critique ;
  - les dossiers de vérification des concepteurs.
- **Dossier de travail de l'ancien conteneur :** captures avant/après (`verif_033`, `integ3`, `integ4`),
  planches, tableaux de luminance, et les outils de cette époque. Ces outils ont été réécrits dans
  `dev/atelier/`.
