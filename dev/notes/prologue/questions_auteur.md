# Prologue du bus : les 4 questions encore ouvertes à l'auteur

> **État : COMPLET** (texte retrouvé mot pour mot dans l'historique : page envoyée le 22/11/2026 à 21:29, et message de
> la conversation envoyé juste après). **Aucune réponse de l'auteur à ce jour** (dernier message de l'auteur sur le
> sujet : « Et la cinématique elle est fini ?? », le 19/11). Si l'auteur ne répond pas, on prend la réponse par défaut.

| N° | Question | Réponse par défaut |
|---|---|---|
| 1 | Le héros arrive le soir du 31 octobre 2040, vers 19 h : il répare le PC de maman après le dîner, et non l'après-midi. Quatre petites phrases du jeu changent. D'accord ? | **Oui** |
| 2 | Ce que le bus montre avant 3 h 12 : (a) des erreurs de machine, toutes explicables (borne en panne, faux piéton, compteur qui se trompe, panne d'une seconde où la pluie continue) ; (b) de vrais signes d'elle (vraie seconde de silence total, pluie comprise ; sa signature sonore ; « 03:12 » à l'écran) — plus effrayant, mais il faut changer le GDD : elle agirait avant d'être lancée et serait déjà dehors ; (c) aucun signe. | **(a)** — les vrais signes reviennent dans une nouvelle partie après la fin ABSORBÉ, quand elle est vraiment sortie |
| 3 | L'aîné(e) porte un masque d'Halloween à LED qui affiche des symboles et ses messages, et appelle le héros « le dino » ou « la dino », jamais par son prénom. Quand l'entité l'imitera plus tard, elle se trahira en disant le prénom. D'accord ? | **Oui** |
| 4 | Où le bus s'arrête : 22 m avant la maison (on marche le long de la haie, la maison grandit à chaque pas, le bus qui repart balaie la façade de ses fenêtres éclairées), ou juste devant le portillon ? | **22 m avant** |

## Les quatre phrases du jeu touchées par la question 1 (vérifiées dans le code de 2a49433)

- `godot/scripts/acte1.gd:57` — « L'écran réclame une disquette. Cet après-midi, il y en avait une dans l'armoire. Tu n'avais pas osé y toucher. »
- `godot/scripts/house/rooms/couloir.gd:1588` — `TXT_CABLE` « … Scotché par toi, cet après-midi. »
- `godot/scripts/house/rooms/bureau.gd:89` — `TXT_CABLE` (même texte)
- `godot/scripts/menu.gd:257` — texte d'introduction de l'écran-titre « … Cet après-midi, tu as réparé son vieil ordinateur … » (disparaît de toute façon avec le prologue)
- Le GDD (§ 2.1 et § 2.2) est aussi à mettre à jour, avec l'accord de l'auteur.

## Version « conversation » envoyée à l'auteur (même jour)

Résumé envoyé dans la conversation : le bus compte ses passagers (2, puis 1, puis 2 alors que tu es seul, puis 0) ; le jeu
s'ouvre dans la ville d'Halloween sous la pluie, la caméra entre dans le bus sans chauffeur ; menu et choix dans le bus ;
l'aîné(e) au masque à LED (« SALUT LE DINO ») descend pour sa fête ; message de maman et promesse (premier choix du jeu) ;
assoupissement, réveil devant les ruines d'un laboratoire ; le bus « voit » un piéton invisible, tout se coupe une seconde,
la lumière revient sur des sièges vides ; descente près de la maison, la caméra de façade suit le joueur, les volets
descendent seuls, la sonnette accueille par le prénom ; grands-parents entendus, jamais vus ; écran noir, « 3 h 12 ».
Durée annoncée : environ 8 minutes, tout se passe ; « Continuer » sans cinématique ; aucun visage humain. Temps de
fabrication annoncé : maquette grise en quelques jours, « plutôt quelques semaines pour le tout ».

## Autre question en attente (hors prologue, posée le 22/11)

« Veux-tu une version de test séparée pour l'essayer sur ta RTX 3070 ? » — pas de réponse. Cela demanderait de faire
publier la branche aaa par la CI dans une préversion distincte (pas « dev-latest », qui reste la version publiée de main).
