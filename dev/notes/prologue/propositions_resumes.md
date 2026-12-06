# Propositions de conception du prologue (résumés retrouvés)

> **État : PARTIEL.** Les trois propositions complètes (fichiers `proposition_mise_en_scene.md` 63,9 Ko,
> `proposition_menu_choix.md` 77,4 Ko, `proposition_technique.md` 93,4 Ko, écrites le 19/11/2026) sont **perdues** avec
> l'ancien conteneur. Il ne reste que ce que la notification de fin du workflow « conception-prologue-bus » a montré
> dans l'historique de la conversation, coupé à 10 Ko : le résumé complet de la proposition A, le début du
> résumé de la proposition B, et rien de la proposition C (seul son nom de fichier est connu). Rien n'est inventé ici.

## A. « Ligne 312 » : découpage plan par plan du bus de nuit jusqu'à 3 h 12 (angle : réalisateur) — résumé COMPLET

Fichier perdu : `proposition_mise_en_scene.md` (11 152 mots).

Réponse à la question de l'auteur : non, la cinématique n'est pas finie. Rien n'est encore construit dans le jeu, qui démarre toujours dans la chambre de Manon à 3 h 12. Le document est le découpage, c'est-à-dire le scénario plan par plan à partir duquel on la fabriquera.

Le prologue se déroule le mercredi 31 octobre 2040, de 18 h 04 à 3 h 12.
- **A. Ouverture (55 s, premier lancement seulement).** Un plan-séquence traverse le pare-brise d'un bus sans chauffeur et finit dans l'objectif de sa caméra, puis le titre apparaît.
- **B. Le menu dans le bus.** Il s'affiche sur une boucle filmée depuis le fond du bus. La musique du menu est celle qui fuit des écouteurs des ados. « Continuer » ne lance aucune cinématique.
- **C. Le choix du personnage.** On survole un nom et la mise au point passe d'Alexandre à Aurèlia. On entre ensuite dans le personnage choisi par l'arrière de sa capuche.
- **D. Deux à bord, en vue subjective.** Le frère ou la sœur aîné(e) porte un masque d'Halloween à LED qui affiche des visages en pixels et les messages qu'il ou elle tape.
- **E. Place de la Halle.** L'aîné(e) descend pour sa fête : un check du poing, puis « BONNE NUIT LE DINO » sous la pluie.
- **F. Seul(e).** Message de Manon et promesse : c'est le premier choix du jeu. On peut dessiner sur la buée, puis le héros s'assoupit.
- **G. ZA du CERAF.** Il se réveille portes ouvertes à un arrêt demandé par personne.
- **H. L'obstacle.** L'écran affiche « PIÉTON (0,41) » que seul l'écran voit, puis vient une seconde de silence total. Ensuite, « 2 passagers à bord. Éclairage rétabli. » : la lumière revient sur un bus vide.
- **I. Les Tilleuls.** Le héros descend. Le bus repart en s'éteignant, avec « 0 PASSAGER » et le dessin du joueur à l'envers sur la vitre.
- **J. La maison, à pied.** Clovis est de dos et regarde la maison, la caméra dôme suit le joueur et les volets descendent à 19 h. Henriette et Albert sont seulement entendus (« mon grand », « Petit. »), puis la serrure se verrouille.
- **K. Ellipse.** Téléphone à 21 h, panier, puis « 3 h 12 », et l'ouverture actuelle de l'acte I sans changement.

Durée : environ 10 minutes de « Nouvelle partie » à 3 h 12 (9 à 12 selon le joueur), dont à peu près 6 où le joueur a la main. Une version resserrée fait environ 7 minutes. Tout peut être passé (maintenir une touche, ou « Passer le prologue » dans la pause), et un joueur qui revient atteint la maison en 1 minute environ.

Le document contient aussi :
- le tableau des signes de l'entité, chacun avec une explication technique possible ;
- les textes en premier jet ;
- le son et la lumière ;
- le raccord technique ;
- une faisabilité honnête : ce qui est sûr, difficile ou risqué, la fabrication en 3 étapes et l'ordre des coupes ;
- 11 questions à l'auteur.

Un point d'histoire à valider : si le héros arrive le soir du 31, le PC est réparé le soir et non l'après-midi. Quatre textes changent : acte1.gd ligne 57, couloir.gd ligne 1588, bureau.gd ligne 89, et menu.gd ligne 257, qui disparaît de toute façon.

Je n'ai rien écrit dans le dépôt. Un dernier git status y montre des fichiers modifiés (autotest.gd, feed_cam.gd, outside.gd, player.gd, rain_glass_net.gdshader) : ce n'est pas moi, c'est le travail de l'autre équipe en cours.

### Points forts (selon l'agent)
- Une idée qui tient tout le prologue : le bus compte ses passagers (2, puis 1, puis 2 alors que le héros est seul, puis 0 au départ). C'est inquiétant, sans monstre et sans sursaut, et ça colle au thème de la technologie connectée qui décide à ta place.
- Une inversion mémorable : la peur arrive avec le retour de la lumière (« 2 passagers à bord. Éclairage rétabli. »), pas avec le noir.
- Cohérence avec le GDD : rien ne prouve que c'est elle (elle reste suspendue jusqu'à 3 h 12, donc l'enjeu « elle veut sortir par la box » tient), mais chaque signe reprend sa langue : seconde de silence, étiquette « 0,41 » du Bac à sable, sa signature sonore dans le carillon, LED rouge utilisée au plus deux fois. L'explication rationnelle est prête : le « passager en trop » est la montre connectée du héros, celle par laquelle elle lit son pouls à la séance 1.
- Le trajet refait le chemin de la disquette, du CERAF à la maison : le mot CERAF est planté sur un arrêt de bus sans aucune exposition.
- Le masque à LED de l'aîné(e) règle d'un coup la règle des visages en regard libre, l'absence de voix et le thème. Les surnoms « le dino » / « la dino » donnent une nouvelle signature pour démasquer les imitations plus tard.
- Le prologue apprend au joueur les signatures de Manon (minuscules, aucune ponctuation), d'Henriette (« mon grand ») et d'Albert (« Petit. ») avant qu'il en ait besoin. Le premier choix du jeu est la promesse faite à Manon.
- Il respecte le pilier 4 : Henriette et Albert sont entendus derrière une porte, jamais montrés.
- Il réutilise beaucoup de l'existant : pluie, éclairs, Clovis, lampadaire, silhouette d'en face, sons de l'entité, silence, acoustique, menu, options, mains MakeHuman, système de stress.
- Le raccord est propre et sert d'écran de chargement : l'ellipse au noir (téléphone à 21 h, panier, « 3 h 12 ») cache la construction de la maison, puis l'ouverture actuelle de l'acte I suit sans changement.
- « Continuer » reste immédiat (0,8 s de fondu), tout est passable, et les réglages d'image se prévisualisent en direct sur le bus.

### Risques (selon l'agent)
- Les mouvements humains (se lever, marcher, check, l'aîné(e) qui s'éloigne) sont l'endroit où l'illusion triple A peut casser sans capture de mouvement. Parade : peu de gestes, de dos, de loin, derrière la pluie. Les sources d'animations CC0 (Quaternius « Universal Animation Library », Kenney) doivent être vérifiées côté licence avant usage.
- Le plan-séquence d'ouverture, surtout sa partie aérienne au-dessus de la ville, demande beaucoup de décor et pèse sur les performances (Ultra, 1440p, 60 images par seconde sur RTX 3070). Repli prévu : commencer au niveau de la rue.
- Le jardin, le portillon (qui n'existe pas encore) et la maison d'en face ont été faits pour être vus du premier étage : vus de la rue, il faut les reprendre en détail.
- Arriver le soir du 31 change l'histoire : le PC est réparé le soir. Quatre textes du jeu et le GDD (§ 2.1, § 2.2) sont à mettre à jour, avec l'accord de l'auteur.
- Game.reset_state() est appelé dans Main._ready et Acte1.start() : les choix du prologue seraient effacés s'ils ne sont pas réappliqués après. « Quitter vers le titre » doit aussi viser la nouvelle scène du prologue.
- Limites de Godot à garder en tête : pas de flou de mouvement fourni de base, éclairage indirect précalculé qui ne suit pas un objet en mouvement (d'où le bus immobile et le monde qui défile), brouillard volumétrique qui traîne derrière les lumières rapides.
- Durée d'environ 10 minutes : l'auteur peut la trouver longue. Une version d'environ 7 minutes et l'ordre des coupes sont prévus.
- Volume de travail : estimé en trois étapes (environ 40 %, 45 % et 15 % du total). L'équipe doit affiner le calendrier ; rien n'est encore fabriqué.
- Plusieurs décisions restent à l'auteur (11 questions) : ligne 312, noms des lieux, « 0 » ou « 1 » final, masque à LED, Henriette seulement entendue, mot CERAF dès le prologue, ouverture à chaque lancement ou non.

## B. « Le bus » : le menu, le choix du personnage et la première minute (angle : direction UX) — résumé PARTIEL

Fichier perdu : `proposition_menu_choix.md` (9 529 mots). Seul le début du résumé a survécu :

> Réponse honnête à « Et la cinématique, elle est finie ? » : non. Le prologue du bus n'en est qu'à la conception, et aucune
> image n'est fabriquée. Le jeu s'ouvre toujours sur l'ancien écran-titre (menu.gd), et la partie commence à 3 h 12 dans l[…]

(coupé à cet endroit dans l'historique)

Ce que la commande de l'agent lui demandait (prompt du workflow, conservé) : comment le menu vit DANS le bus (diégétique :
écrans du bus, téléphone, reflets dans la vitre… ou une interface sobre posée sur la scène), comment choisir Alexandre ou
Aurèlia clairement sans voir de visage, Continuer / Nouvelle partie / Options / Quitter à la souris, au clavier et à la
manette, l'accessibilité (sous-titres, sursauts réduits), « Continuer » rapide, le passage de la cinématique, le retour au
menu depuis le jeu, la première minute du joueur, avec des maquettes en texte de chaque écran.

## C. Faisabilité technique (angle : directeur technique Godot) — PERDUE

Fichier perdu : `proposition_technique.md` (14 661 mots). Aucun résumé n'a survécu. La commande demandait : bus intérieur et
extérieur (code et/ou assets CC0 Poly Haven vérifiés par l'API : sièges, barres, route, arbres, lampadaires, abribus ;
matières ambientCG), les deux ados (MakeHuman CC0, assis, de dos), la route qui défile, ville puis campagne, pluie sur les
vitres (rain_glass existe), l'extérieur de la maison des grands-parents (aujourd'hui : étage intérieur + jardin vu par la
fenêtre), caméras de cinématique (AnimationPlayer, rails), chargement qui cache la construction de la maison (B16 ~2,4 s),
préréglages Basse→Ultra, insertion dans l'autotest sans casser les 38 variantes, budget mémoire RTX 3070, lots de
fabrication avec effort et liste d'assets réels.

## Synthèse, critique adverse, version finale — documents PERDUS

Le workflow a ensuite écrit `prologue_bus.md` (document complet, 27 909 mots, 176 Ko, daté du 22/11/2026 21:28), relu par
un « relecteur adverse » (verdict et liste de problèmes perdus), puis corrigé, avec à la fin une section « Ce qui a changé
après la relecture ». Ce document n'a jamais été lu dans la conversation principale : son contenu est **perdu**. Seule sa
version d'une page (`prologue_bus_auteur.md`, dans ce dossier) a survécu en entier.

Plan imposé au document complet (prompt de la synthèse, conservé) :
1. Résumé en 10 lignes pour l'auteur.
2. Le récit et la chronologie (raccord avec le GDD et l'ouverture actuelle du jeu).
3. Le découpage plan par plan (durées, caméra, lumière, son, textes), avec ce qu'on peut passer.
4. Le menu et le choix du personnage dans le bus (maquettes), Continuer rapide, Options, manette.
5. La maison vue de l'extérieur : ce qui la rend très flippante, ce qu'il faut construire.
6. La fabrication : lots, fichiers, assets CC0 précis (vérifiés), effort, risques, tests automatiques, préréglages, mémoire.
7. Les questions à l'auteur (3 au plus au départ ; 4 dans la version envoyée), chacune avec une réponse par défaut.
