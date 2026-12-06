# Prologue du bus — ce qui a été retrouvé

Le prologue (cinématique dans le bus sans chauffeur de 2040, menu et choix du personnage dans le bus, arrivée devant la
maison des grands-parents) a été **conçu** dans la conversation précédente (workflow « conception-prologue-bus », 19 au
22/11/2026). **Rien n'est fabriqué dans le jeu** : il démarre toujours sur l'écran-titre de `menu.gd`, puis dans la
chambre de Manon à 3 h 12. Les fichiers de conception vivaient hors du dépôt et ont disparu avec l'ancien conteneur.

| Fichier ici | Contenu | État |
|---|---|---|
| `prologue_bus_auteur.md` | La page envoyée à l'auteur (22/11/2026), dans sa version finale : texte v0 relu dans l'historique + les deux corrections appliquées ensuite (section « Le temps que ça prendra, honnêtement » à la place de « Le prix, honnêtement » ; maquette grise « en quelques jours » au lieu de « en 4 à 6 semaines »). | **COMPLET** (reconstitué mot pour mot) |
| `questions_auteur.md` | Les 4 questions ouvertes, leurs réponses par défaut, les 4 phrases du jeu touchées par la question 1 (vérifiées dans le code). | **COMPLET** |
| `propositions_resumes.md` | Les trois propositions (mise en scène, menu et choix, technique) et le document complet : ce qu'il en reste. | **PARTIEL** : résumé complet de la proposition A ; début du résumé de B ; C, synthèse, critique et document complet perdus |
| `decisions_et_consignes.md` | Les décisions déjà prises avec l'auteur et les consignes données aux concepteurs. | **COMPLET** (prompt du workflow conservé dans l'historique) |

## Ce qui est perdu (et ne doit pas être réinventé sans le dire)
- `prologue_bus.md` : le document complet (27 909 mots) : découpage plan par plan détaillé, maquettes du menu, maison vue de
  l'extérieur, lots de fabrication, assets CC0 vérifiés, effort, tests, mémoire, section « Ce qui a changé après la relecture ».
- Les trois propositions complètes, le verdict du relecteur adverse.
- Les dossiers de vérification (`verif/`, `verif2/`, `verif3/`, `api/`, `classcheck/`) des agents de conception.

## Suite prévue (décidée avant la perte)
- Fabrication **après** la passe triple A : maquette grise jouable d'abord (bus en volumes simples avec la vraie lumière,
  tout le trajet, la descente, 3 h 12), un petit test à lancer sur la RTX 3070, puis les beaux modèles.
- Construit **à part** et **éteint** dans le jeu tant que l'auteur n'a pas validé la maquette.
- Livraison en deux fois : v1 (menu dans le bus, choix, trajet, obstacle, maison, nuit ; ville plus courte) puis v2 (grand
  plan-séquence d'ouverture dans la ville d'Halloween, enfants déguisés, animation plus fine).
