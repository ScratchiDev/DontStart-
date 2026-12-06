# Prologue du bus : décisions de l'auteur et consignes de conception

> **État : COMPLET.** Extrait mot pour mot du prompt du workflow « conception-prologue-bus » (19/11/2026), conservé dans
> l'historique. C'est ce que savaient les concepteurs ; les réponses aux 4 questions (voir `questions_auteur.md`) sont
> encore attendues.

## Demande et décisions (texte d'origine)

- DEMANDE DE L'AUTEUR (non technicien, francophone), mot pour mot : « Une cinématique où les deux personnages jouables sont dans un bus, tout est bien modélisé et parfait,
  ainsi qu'une cinématique incroyable ; le menu, et là on choisit le personnage ; un des personnages descend, et le personnage qui reste continue jusqu'à la maison des
  grands-parents avant de descendre devant la maison des grands-parents, qui est très flippante, et le jeu commence là ! »
- DÉCISIONS DÉJÀ PRISES AVEC L'AUTEUR :
  * Alexandre et Aurèlia sont FRÈRE ET SŒUR (pas jumeaux). Le personnage choisi a 16 ans (né en 2024, inchangé) ; l'autre est l'aîné(e), 17 ans, qui descend en ville pour une fête
    d'Halloween chez des amis (soir du 31 octobre 2040) ; le cadet, un peu seul, préfère la semaine chez les grands-parents. Clovis (le vélociraptor en béton) et la boîte à biscuits
    restent le lien du héros avec Albert. Le téléphone du héros pourra recevoir des messages de l'aîné(e) pendant la nuit.
  * Le bus est un bus AUTONOME SANS CHAUFFEUR de 2040 (validé). Thème du jeu : la technologie connectée qui s'impose ; le bus autonome est donc thématique (écrans, annonces de synthèse,
    caméras) — l'entité peut déjà s'y manifester discrètement.
  * RÈGLE DU GDD : AUCUN visage humain généré visible (silhouettes, contre-jour, de dos, reflets flous, visage hors cadre). Les corps peuvent être modélisés (base MakeHuman CC0,
    déjà utilisée pour les vraies mains du joueur : godot/tools/make_hands.py, godot/assets/models/mains/).
  * Pas de voix enregistrées pour l'instant : sous-titres, textes à l'écran, messages de téléphone, annonces écrites du bus, et un sound design soigné (le jeu a déjà un système
    de son 3D avec réverbération par pièce, occlusion, pluie, et des sons de l'entité).
  * Qualité visée : triple A sur RTX 3070 (Ultra 60 i/s en 1440p), avec des préréglages plus bas. Assets CC0 (Poly Haven, ambientCG) ou faits en code.
- L'écran-titre actuel sera remplacé par ce prologue : le menu (Continuer, Nouvelle partie, Options, Quitter) doit vivre dans le bus. Les options existent déjà (menu à onglets
  en cours de fabrication) : le prologue les ouvre. « Continuer » doit rester rapide (pas de cinématique forcée pour un joueur qui reprend sa partie).

## Messages de l'auteur à l'origine du prologue (mot pour mot)

- Avant le 18/11/2026 (cité par le résumé de conversation), à la question du style d'interface : « Une cinématique où les deux personnages MHz jouable sont dans un bus
  tout est bien modéliser et parfait ainsi qu'une cinématique incroyable le menue et là on choisie le personnage, un des
  personnage dessent et le personnage qui reste continue jusqu'à la maison des grand parent avant de decendre devant la
  maison des grand parent qui est très flippante et le jeux commence la ! C'est faisable ça ? »
- 18/11/2026 : « C'est des frère et sœur et le bus sans chauffeur de 2040 me vas »
- 19/11/2026 : « Et la cinématique elle est fini ?? » (réponse : non, conception lancée ; rien n'est fabriqué)
