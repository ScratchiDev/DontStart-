# Plan de la passe « triple A » : règles, lots restants, décisions de l'auteur

`plan.json` (avec son dossier `aaa_etude/`) est perdu avec l'ancien conteneur. Ce fichier rassemble ce qu'on en
a retrouvé :

- les passages cités dans l'historique de la conversation ;
- les scripts des workflows, recopiés dans le dossier de travail sous `recup/wf/` (wf1 à wf4) ;
- les commentaires du code à 2a49433.

Les passages entre guillemets sont recopiés mot pour mot. Les autres sont des résumés fidèles.
**[tronqué]** marque un texte coupé dans l'historique, dont la suite est perdue.

## 1. Règles R1 à R6

Les règles étaient écrites dans le « goal » du lot V1-RENDU de `plan.json`. Leur texte d'origine est perdu.
Voici ce qu'on en a retrouvé.

| Règle | Contenu retrouvé | Source |
|---|---|---|
| R1 | **Texte perdu.** Aucune citation retrouvée. | — |
| R2 à R4 (invariants) | « histoire, énigmes, textes, noms de nœuds, props[], collisions, boîtes d'interaction, positions du § 5.2 et ordre des tirages aléatoires inchangés ; tout effet coûteux coupé en rendu logiciel (Qualite.soft()) ; nouveautés de lumière/post coupées en style rétro ; options d'accessibilité (sursauts réduits, éclairs adoucis, sous-titres) intactes et respectées. » | Contexte commun des workflows wf1, wf2 et wf3 (`recup/wf/wf3_2026-11-19T1441.js`, l.43-45) |
| R2 (dans le code) | Rendu logiciel : « tout ce qui coûte au rendu y est coupé (R2) » | `godot/scripts/qualite.gd:21` |
| R3 (dans le code) | L'habillage (`Builder.detail()`, objets de décor, usure) se pose depuis `dress_details()`, jamais depuis `furnish()`. Il est appelé par Main après la mesure de B16, seulement avec une vraie carte graphique. Rien d'interactif, aucune collision. | `builder.gd:1932`, `wear.gd:7`, `room.gd:2413`, `house/rooms/amis.gd:2096`, `house/rooms/sdb.gd:1721` |
| « R5 (V2-AMIS) » | « les nouvelles matières se posent dans dress_details(), jamais dans furnish() ». Le résumé d'integ4 l'appelle R5, alors que le code l'appelle R3. C'est sans doute la règle 5 propre au lot V2-AMIS. | Résumé d'integ4 (historique, ligne 217) |
| R6 | « au plus 2 lancements longs avec rendu par lot (règle R6) en plus des aperçus courts ; le reste en --headless. » | wf1, wf2 et wf3 (l.40) |

**Autres consignes communes à tous les lots (wf3, l.34-55, et résumé d'integ4) :**

- **Vraie carte et rendu net.** « Vraie carte » veut dire `not Builder.soft_render()`, fixé à la construction.
  « Net hors rétro » veut dire `Qualite.extras_on()`, relu à l'usage. La suite tourne en rendu logiciel : les
  réglages « vraie carte » se jugent en `--rendu-complet`, puis sur la RTX 3070 de l'auteur.
- **Lancements avec rendu :**
  - un seul Godot rendu à la fois (`flock …/godot_render.lock`) ;
  - écran Xvfb de la même taille que `--resolution` ;
  - `XDG_DATA_HOME` neuf à chaque lancement ;
  - toujours un `timeout` ;
  - aucun processus laissé vivant ;
  - en profil complet, ajouter `--aa-elevee=smaa` (mémoire), avec un swap temporaire permis, un seul à la fois.
- **Assets :** CC0 de préférence, CC-BY seulement avec attribution, jamais NC ni ND. Chaque source se note dans
  `SOURCES.md`. On ne touche pas à `CREDITS.md` ni à `ASSETS_CC0.md` : les lignes à ajouter vont dans les
  « requests ».
- **Suivi :** `progression.md` est tenu à jour au fil du travail, pour pouvoir reprendre après une coupure.
- **Économie :** lire seulement ce qui sert, pas de lancement avec rendu inutile.
- **Priorité :** les consignes d'un workflow l'emportent sur le plan quand elles diffèrent.
- **Consigne abrogée :** « BUDGET SERRÉ : pck 355,5 Mo pour une limite de 360 … zip 272,9 / 300 » (wf3, l.49)
  est annulée par la décision de l'auteur du 19/11/2026 (voir la section 6).

## 2. Lots de la vague 3, pour contrôle

### V3-ETALONNAGE : « Étalonnage final, exposition automatique, profondeur de champ, extras Ultra et banc d'essai »

**But :** « Régler l'image sur le contenu final de la vague 2 (le bon moment pour étalonner) et donner à
l'auteur l'outil qui manque le plus : des mesures sur de vraies cartes. Impact 3 à 4, effort 2. »

**Étapes retrouvées :**

1. Recalibrer `AGX_EXPOSURE`, la courbe et la luminosité par défaut, avec les cibles de luminance de V1-RENDU.
2. LUT 32³ générée en code, appliquée dans `retro_post`, avec `lut_mix` à 0 en rétro :
   - la valider d'abord avec une LUT identité (écart ≤ 1/255) ;
   - « ombres légèrement froides, hautes lumières légèrement ambrées, saturation −30 % dans les ombres, courbe
     en S de 12 % ».
3. Exposition automatique bornée :
   - une `CameraAttributesPractical` sur `player.camera`, dès Moyenne, jamais en rendu logiciel ni en rétro ;
   - « +0,75 IL au plus dans le noir, −1,5 IL au plus en plein éclat » ;
   - vitesse 0,5, et 2,5 pendant 1 s après `outside.lightning_struck` ;
   - « vitesse 20 si Game.autotest, pour que le… » **[tronqué]**.

La suite des étapes (profondeur de champ, extras Ultra, banc) et l'acceptation sont perdues.

**Consignes du workflow wf3 (l'emportaient sur le plan) :**

- P1 : la nuit.
  - Cible à la lampe : médiane de 4 à 10/255, et 20 à 45 % des pixels sous 4/255.
  - Le faisceau : 99e centile ≥ 190.
  - La main n'est jamais plus claire que ce que la lampe éclaire.
- P2 : l'éclair, avec au plus 3 % de pixels écrêtés.
- P3 : la LUT, l'exposition, les extras Ultra et `banc.gd`.
- P4 : la photo 39d, l'eau, le parquet et la moquette, le verre, les caméras des aperçus, l'éclairage du
  portrait.

**Résultat (notification de fin de la vague 3) :**

- La suite est verte : principal en 543 s, maison 2480 ms, GI 590 ms, complet (SMAA) en 771 s.
- La régression de nuit d'integ4 est corrigée : couloir 26 → 7,6/255, mère_a 16,4 → 6,2.
- **La cible n'est tenue qu'en partie** : les vues larges sont trop noires, avec des médianes de 1 à 3.
- Le banc ne fait que des vues fixes.
- Le reste est repris par le lot ETAL-FIN (section 5).
- Les détails du rapport sont dans `recup/notif_vague3_etal_interf.txt` (dossier de travail, non versionné).

### V3-INTERFACE : « Interface « nette » : police à la résolution de l'écran, invite discrète, objectif qui s'efface, documents sur papier »

**But :** « Aujourd'hui, toute l'interface est en VT323 dans une grille de 640×360, même en rendu net ;
l'invite « [E] … » est un bandeau vert posé sur l'objet ; l'inventaire est une boîte de terminal. Impact 3,
effort 2. Coût de rendu : nul. »

**Étapes :**

1. Thème du rendu net en IBM Plex, à la résolution de l'écran ; VT323 reste en rétro, dans les terminaux et
   sur les caméras.
2. Invite petite, près du réticule, à 70 % d'opacité, avec un fondu de 0,12 s ; `hud.hint_lbl.text` inchangé
   au mot près.
3. Objectif en fondu après 8 s ; il revient quand il change, à l'ouverture de l'inventaire (Tab) et après
   60 s sans progrès.
4. Sous-titres en blanc cassé, avec un fond en option.
5. Documents et inventaire sur Paper001 ou Paper002.
6. Point de visée contextuel en option.
7. Écran-titre avec logo typographique et vignette, sans travelling.

**Acceptation :** « ecrans, aurelia (--sous-titres), miroi… » **[tronqué]**.

**Le workflow wf3 a élargi le lot (« interface triple A ») :**

- HUD minimal et indicateur de sauvegarde ;
- pause floutée, avec une vraie pause ;
- options à onglets, avec tous les réglages, dont la respiration, l'aberration, le fond des sous-titres, la
  sensibilité et l'inversion de la manette ;
- réaffectation des touches, avec conflits, défauts et enregistrement ;
- manette complète, avec navigation au focus et invites selon le périphérique ;
- cartes de chapitre des actes I et II ;
- captures et `planche_interface.jpg`.

**Contrôle à 2a49433 :** voir `interface_controle.md`. Le rapport final du lot est perdu.

## 3. V3-PERF : « Marge B16 et C8 (lot conditionnel) »

**Fichiers du lot :** `builder.gd`, `house_room.gd`, `tools/assets_cc0.py`.

**But :** « N'est lancé que si, après la vague 2, la médiane de build_ms (principal, 3 lancements) dépasse
3 150 ms, ou si C8 dépasse 650 s. Il faut rendre de la marge avec de vrais gains, pas en déplaçant du travail
hors du chrono. Impact 0 à l'image, effort 2. »

La NOTE de l'auteur sur la taille (section 6) avait été placée en tête de ce but.

**Étapes :**

1. « Préchargement en tâche de fond (ResourceLoader.load_threaded_request) de tous les .scn Poly Haven de
   l'étage, lancé par Builder au premier _ph_scene() … _ph_scene() récupère ensuite le résultat par
   load_threaded_get. C'est un vrai chargement en parallèle, pas un déplacement de travail. »
2. « Plafonds de 512 supplémentaires sur les textures des modèles vus de loin (table SIZE_LIMIT). » Depuis la
   décision de l'auteur, cette étape n'est permise que sans perte visible.
3. « Proxies de cuisson (HouseRoom._bake_proxy) pour les nouvelles matières de 512 px … »
4. « Chrono par pièce : repérer la ou les pièces qui ont dépassé leur budget de 15 ms et faire rouvrir le lot
   concerné. »

**Acceptation :** « Médiane de build_ms ≤ 3 100 ms (marge ≥ 275 ms) ; gi_ms ≤ 1 100 ms ; C8 ≤ 620 s ;
principal et complet OK. »

**Risques :** « Les chargements en tâche de fond se disputent les 4 cœurs avec la construction : mesurer avant
de garder. »

**Limites des tests à 2a49433 :** B16 : `build_ms` ≤ 3375 ms et `gi_ms` ≤ 1425 ms. C8 < 900 s.

**État :** le lot n'a pas été fait en vague 3. Les mesures en logiciel (2480 ms, 590 ms, 543 s) sont sous les
seuils de déclenchement. Le travail de performance a été repris et élargi dans le lot PERF de la reprise
(section 5).

## 4. V4-RECETTE : « Recette : suite complète, avant/après, tailles, crédits, export »

**Fichiers du lot :** `CREDITS.md`, `godot/assets/ASSETS_CC0.md`, `godot/project.godot` (`config/version`
seulement), `godot/LISEZMOI.txt`, la suite de tests (aujourd'hui `dev/atelier/run_all.sh`).

**But :** « Un seul intégrateur prouve que la passe tient ses promesses, avec des mesures (la même procédure
de fusion sert à la fin de chaque vague). Effort 2. »

**Étapes :**

1. Fusion des lots, import sans rendu, puis la suite complète : 32 variantes, plus `complet`,
   `ultra_logiciel`, `apercus_basse`, `retro_apercus` et `presence`, soit environ 1 h 45 sous le verrou.
2. Captures en 960×540 :
   - aperçus en Élevée et en Ultra (sdb, couloir, mere) ;
   - jeu complet (`--autotest --rendu-complet`) ;
   - rétro ;
   - planches avant/après face à `verif_033/rendu_complet` ;
   - tableaux de luminance.
3. Export Windows et Linux, avec la taille du pck et du zip, et un tableau par dossier.
4. Fusion des `SOURCES.md` dans `ASSETS_CC0.md` et `CREDITS.md` :
   - aucune licence NC ou ND ;
   - le CC-BY attribué : la tête de Lee Perry-Smith, en CC BY 3.0, déjà créditée.
5. `config/version` 0.3.3 → 0.3.4, **à confirmer par l'auteur**. Le LISEZMOI présente les préréglages et les
   nouvelles options.

**Acceptation :**

- « Les 37 variantes OK, avec 0 ÉCHEC, 0 erreur de script et 0 sortie bloquée ; C8 ≤ 620 s ; médiane de
  build_ms ≤ 3 150 ms ; gi_ms ≤ 1 100 ms. »
- L'ancien critère « pck ≤ 360 Mo … » est remplacé, sur décision de l'auteur, par : « Taille du pck et du zip
  RELEVÉE et rapportée (plus de plafond, décision de l'auteur) ; aucun fichier de plus de 100 Mo dans le
  dépôt ; zip < 2 Go ».
- « Cibles de luminance tenues ; planches avant/après des 6 pièces jour et nuit, plus 09, 16, 24, 34, 41
  et 43. »
- « Chaque asset ajouté a sa ligne de licence ; textes OK. »

**Écart :** la suite d'aujourd'hui (`dev/atelier/run_all.sh`) compte environ 60 variantes, et non plus 37. Le
critère « 0 ÉCHEC » s'applique à toutes.

## 5. La reprise en cours (workflow « aaa-vague-3-reprise », lancé le 06/12/2026)

**Lots, dans l'ordre annoncé à l'auteur :**

1. Remonter l'atelier perdu : `dev/atelier/` et `dev/notes/`, rangés cette fois dans le dépôt.
2. **ETAL-FIN** : « Fin de l'étalonnage : nuit lisible et qui fait peur, faisceau, salle de bain, éclair, banc
   d'essai en mouvement ».
   - Les vues larges de nuit sont trop noires. Cible : médiane de 4 à 10/255.
   - Le faisceau est trop faible au loin.
   - La salle de bain est trop éclairée.
   - Le banc doit gagner un parcours en mouvement.
3. **INTERF-FIN** : « Fin de l'interface triple A : tout ce qui manque, bouton du banc d'essai, manette et
   lisibilité ».
   - Bouton « Tester les performances » (Options › Image et/ou écran-titre).
   - Navigation au focus dans tous les menus.
   - Lisibilité en 1080p et en 1440p.
4. **REPRISES-VISUEL** : les objets et matières signalés par les revues : portrait du couloir, miroir,
   serviette et flexible, mannequin, Henriette, radiateur, abat-jour, manteau, empreintes, visage du sursaut.
5. **REPRISES-SON** : le sursaut doit dominer le bourdonnement ; les à-coups du corps doivent s'entendre aussi
   sur un portable ; les secousses de présence doivent être branchées partout. Pas de voix.
6. **PERF** : « Performance et mémoire (fuite), temps de construction, coût par image sur RTX 3070 ».
   - Il passe après ETAL-FIN, INTERF-FIN et REPRISES-SON.
   - « PAS DE PLAFOND DE TAILLE : ne compresse rien au détriment de la qualité. »
   - Priorité à la mémoire : en profil complet sous lavapipe, Godot monte à environ 13,5 Go, puis grossit de 5
     à 8 Mo/s.
7. Vérification, puis relecture par trois « directeurs » (image, peur, interface) et correction de ce qu'ils
   jugent bloquant. Ensuite viennent la recette (V4-RECETTE) et la publication après accord de l'auteur.

**Défauts ouverts, par lot :** voir `defauts.json`.

**Codex :** branché le 06/12/2026 à la demande de l'auteur. Il relit tout le code sur sa propre copie, sans
rien modifier, et cherche la fuite de mémoire, les bugs et les lenteurs. Les lots de reprise, de son et de
performance doivent vérifier chacun de ses points avant de corriger.

## 6. Décisions de l'auteur

| Date | Décision | Texte de l'auteur, ou citation |
|---|---|---|
| 18/11/2026 | Alexandre et Aurèlia sont frère et sœur (16 et 17 ans). Le bus sans chauffeur de 2040 est validé pour le prologue. | « C'est des frère et sœur et le bus sans chauffeur de 2040 me vas » |
| 19/11/2026 | **Plus de plafond de taille.** | « On sans fou de ton plafond, on fait un gros jeux nous ». Note ajoutée au plan : « DÉCISION DE L'AUTEUR (19/11/2026) : « On s'en fout de ton plafond, on fait un gros jeu. » Il n'y a PLUS de plafond de taille (ni pck ≤ 360 Mo, ni zip ≤ 300 Mo). On ne réduit plus la qualité pour gagner de la place … Seules limites techniques réelles : aucun fichier de plus de 100 Mo dans le dépôt git (sinon Git LFS) et 2 Go par fichier publié … optimisations SANS perte … bienvenues si elles accélèrent le chargement ou réduisent la mémoire ». |
| (vagues 2 et 3) | Pas de voix pour l'instant. | Consigne reprise dans tous les lots de son (« Pas de voix. »). |
| (GDD) | Pas de visage humain généré visible. Le visage de l'entité fait exception. | Consigne de REPRISES-VISUEL : « pas de visage humain généré visible — paysage, intérieur, personnages de dos ou à contre-jour, peinture ancienne sombre et craquelée ». |
| (permanente) | On ne pousse jamais sur `main`, que la CI publie. On publie seulement après avoir montré des captures avant/après et reçu l'accord de l'auteur. Le passage en 0.3.4 attend sa confirmation. | Consignes répétées dans tous les workflows et dans les messages à l'auteur. |
| 06/12/2026 | Brancher Codex et le faire travailler sur le projet. | « non il faut qu'on branche codex et que tu fait bosser codex dessus » |
| 06/12/2026 | Relancer la vague 3 perdue. | « mais refait moi je t autorise » |

## 7. Questions ouvertes pour l'auteur

1. **Prologue :** les 4 questions et leurs réponses par défaut (oui / (a) / oui / 22 m avant) sont dans
   `prologue/questions_auteur.md`. Elles touchent 4 lignes du jeu : `acte1.gd:57`, `couloir.gd:1588`,
   `bureau.gd:89` et `menu.gd:257`.
2. **Build de test à part pour la RTX 3070,** avec le bouton « Tester les performances » et le rapport
   `banc.txt` à renvoyer.
3. **Version 0.3.4** au moment de la publication.
4. **Tests sur le PC de l'auteur** (RTX 3070). Proposé le 06/12/2026, c'est bloqué tant qu'aucun dossier de ce
   PC n'est partagé avec les sessions cloud.
