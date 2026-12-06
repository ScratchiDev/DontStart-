# Le prologue du bus, en une page

*Pour l'auteur, 22 novembre 2026, revu le même jour après une relecture. Rien n'est encore fabriqué : c'est le plan. Le détail complet est dans `prologue_bus.md` (la dernière section dit ce qui a changé).*

**L'idée qui fait peur : le bus compte ses passagers.** 2 au départ, 1 quand ton frère ou ta sœur descend, puis 2 alors que tu es seul(e), et 0 quand il repart sans toi. Pas de monstre, pas de cri : juste une machine qui se trompe et qui en est sûre. **Ce n'est pas elle** : avant 3 h 12, elle dort dans la disquette, comme le dit le GDD. Tout ce que fait le bus s'explique (une borne en panne, un faux piéton vu par la caméra, une erreur de comptage), mais le joueur, lui, aura peur que « quelque chose » soit monté.

## Ce que le joueur va vivre (environ 8 min 20, tout se passe)

1. **La flaque.** Noir, la pluie. Dans une flaque, le reflet à l'envers d'un bus : « 312 ▸ SAINT-AUBIN-DES-BOIS ». Une citrouille à bougie sur une marche.
2. **La ville d'Halloween.** La caméra glisse le long des façades décorées, rejoint un bus sans chauffeur, le dépasse et **traverse son pare-brise**. Dedans, deux capuches de dos, l'une grise, l'autre prune. Elle file au plafond et finit dans l'œil noir de la caméra du bus. Titre : DON'T PLAY.
3. **Le menu dans le bus.** Continuer, Nouvelle partie, Options, Quitter, écrits à gauche, pendant que le bus roule sous la pluie. La musique, c'est celle qui fuit d'un écouteur. « Nouvelle partie » fait sonner la clochette du bus.
4. **Le choix.** Alexandre à gauche, Aurèlia à droite. Celui qu'on désigne est éclairé par un lampadaire, et il essuie la buée avec sa manche : c'est la manche qu'on verra pendant tout le jeu. En bas, une phrase : tu joues le plus jeune des deux, 16 ans ; l'autre, 17 ans, va à une fête. On valide, « ARRÊT DEMANDÉ » s'allume, et la caméra entre dans sa capuche.
5. **Deux à bord.** On est dans ses yeux, le téléphone en main. De l'autre côté de l'allée, l'aîné(e) porte un masque d'Halloween à LED qui affiche ce qu'il ou elle écrit : « SALUT LE DINO ». Ils s'écrivent à un mètre l'un de l'autre : quelques messages seulement, le temps de les lire.
6. **Place de la Halle.** Check du poing. Sur le trottoir, sous la pluie, le masque affiche « BONNE NUIT LE DINO ». Ta main laisse une empreinte sur la buée. L'écran du bus : « 1 passager à bord ».
7. **Maman.** « mon cœur tu le laisses débranché il est cassé de toute façon promis ». On promet, ou pas : c'est le premier choix du jeu. À 3 h 12, l'entité te le ressortira : « Tu as mis 6,3 secondes à promettre à ta mère. »
8. **Le réveil.** On s'assoupit. On se réveille portes ouvertes devant les ruines d'un laboratoire, « ZA DU CERAF ». Une borne en panne a demandé l'arrêt. Personne ne monte.
9. **L'obstacle.** Le bus s'arrête sur une route noire. Son écran encadre un « PIÉTON (0,41) » là où il n'y a personne. Un point longe le bus jusqu'à la porte. **Tout le bus se coupe une seconde** : écrans, moteur, essuie-glaces ; seule la pluie continue. Puis la lumière revient, blanche, sur des sièges vides : « 2 passagers à bord. Éclairage rétabli. »
10. **La maison.** On descend aux Tilleuls, 22 m avant la maison. Le bus repart en s'éteignant rangée par rangée, avec « 0 PASSAGER » sur son écran arrière. **Le jeu commence là** : on marche sous la pluie, d'abord dans le calme. Puis trois moments, bien espacés : la caméra de la façade te suit ; les volets descendent tout seuls à 19 h ; et sur le perron, la lumière s'éteint, et dans le noir la sonnette s'allume seule : « Visiteur reconnu : Alexandre ». Clovis, de dos, regarde la maison. Derrière la porte, on entend Mamie (« C'est ouvert, mon grand… ») et Papi (« Petit. Les chaussures. »), sans jamais les voir. La serrure se verrouille derrière toi.
11. **Le noir.** Derniers messages à 20 h 56, le téléphone tombe dans le panier à 21 h, puis « 3 h 12. » et le début actuel du jeu, sans rien changer.

**Aucun visage humain**, jamais : capuches, dos, contre-jour, pluie, le masque à pixels. Les visages n'existent même pas dans les modèles (au fond des capuches, une forme noire et lisse), et les vitres ne reflètent que des silhouettes floues. **« Continuer » reste immédiat** : aucune cinématique pour un joueur qui reprend sa partie.

## Ce qui vient d'abord

Une **maquette grise jouable de bout en bout** (le bus en volumes simples mais avec la vraie lumière, tout le trajet, la descente, 3 h 12), en quelques jours, pour juger le rythme et la peur avant de fabriquer les beaux modèles. On te donnera aussi un petit test à lancer sur ta RTX 3070, pour mesurer tout de suite si l'image tient les 60 images par seconde.

**Les vidéos qu'on t'enverra servent à juger le rythme, pas la beauté de l'image** : la machine où l'on fabrique le jeu n'a pas de carte graphique, et l'image y est simplifiée. Pour juger l'image, on te donnera une commande à copier-coller qui filme la cinématique sur ton PC.

## Le temps que ça prendra, honnêtement

C'est un gros morceau : pour un studio, ce serait **plusieurs mois de travail d'une personne** (le bus, la ville, la route, la campagne, l'extérieur de la maison, deux ados animés). Ici, le travail avance beaucoup plus vite, mais il est coupé régulièrement par les limites d'utilisation : compte plutôt **quelques semaines** que quelques mois, sans date précise. On le livre en deux fois :
- **v1** : le menu dans le bus, le choix, tout le trajet, l'obstacle, la maison, la nuit. La ville est plus courte, et le jeu s'ouvre directement sur le menu dans le bus.
- **v2** : le grand plan-séquence d'ouverture dans la ville d'Halloween, les enfants déguisés et les amis de la fête, l'animation plus fine. Si tu veux la grande ouverture dès la v1, dis-le.

On commence par la **maquette grise** (quelques jours) pour que tu juges le rythme et la peur avant de fabriquer les beaux modèles. Le prologue est construit à part et reste éteint dans le jeu tant que tu ne l'as pas validé.

## Les 4 questions

1. **Le héros arrive le soir du 31 octobre, vers 19 h.** Il répare donc le PC de maman après le dîner, et non l'après-midi : quatre petites phrases du jeu changent. *D'accord ?* (Par défaut : oui.)
2. **Ce que le bus montre avant 3 h 12.** Le GDD dit qu'avant 3 h 12 elle dort dans la disquette et ne peut rien faire hors de la maison. Trois choix :
   (a) **des erreurs de machine, toutes explicables** : la borne en panne, le faux piéton, le compteur qui se trompe, la panne d'une seconde où la pluie continue ;
   (b) **de vrais signes d'elle** : une vraie seconde de silence total (pluie comprise), sa signature sonore, « 03:12 » sur l'écran. Plus effrayant, mais il faut alors changer le GDD : elle agirait avant d'être lancée, et elle serait déjà dehors ;
   (c) **aucun signe**.
   *Lequel ?* (Par défaut : (a). Les vrais signes reviennent dans une nouvelle partie après la fin ABSORBÉ, quand elle est vraiment sortie.)
3. **L'aîné(e) porte un masque à LED** qui affiche des symboles et ses messages, et il ou elle appelle le héros « le dino » ou « la dino », jamais par son prénom. Quand l'entité l'imitera, elle se trahira en disant le prénom. *D'accord ?* (Par défaut : oui.)
4. **Où le bus s'arrête.** Tu as demandé que le héros descende « devant la maison ». Le plan l'arrête **22 m avant** : on marche le long de la haie, la maison grandit à chaque pas, et le bus qui repart balaie sa façade de ses fenêtres éclairées. Sinon, il s'arrête juste devant le portillon. *Lequel ?* (Par défaut : 22 m avant.)

---
*En attendant le prologue, la version actuelle du jeu (0.3.3, du 16 novembre, sans le bus) se télécharge pour Windows ici : https://github.com/ScratchiDev/DontStart-/releases/download/dev-latest/DontPlay-windows.zip (170 Mo). Extrais le dossier, puis lance `DontPlay.exe`. Si Windows affiche « Windows a protégé votre ordinateur » : « Informations complémentaires », puis « Exécuter quand même ».*