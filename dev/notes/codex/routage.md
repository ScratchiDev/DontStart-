# Routage des trouvailles de l'audit Codex (audit_codex.md, commit 2a49433)

Chaque trouvaille DOIT être vérifiée dans le code actuel avant correction (l'audit est statique et peut se tromper ; le code a pu changer).
Rapport : dis pour chacune « confirmée et corrigée » / « confirmée, hors de mes fichiers (requests) » / « fausse (pourquoi) ».

| ID | Sujet | Lot chargé |
|---|---|---|
| C1 | Le banc mesure en phase titre, mains cachées, juge 60 i/s sur la moyenne (banc.gd, main.gd) | ETAL-FIN |
| B2 (outside.gd) | Minuterie de l'éclair/tonnerre qui continue pendant la pause | ETAL-FIN |
| B10 (main.gd) | Aberration chromatique de base réappliquée à la reconstruction (partie game.gd : INTERF-FIN) | ETAL-FIN |
| B1 | Séance 1 bloquée à la manette seule (main.gd → requests à ETAL/intégrateur ; terminal.gd, seance1.gd : partie entrées seulement) | INTERF-FIN |
| B2 (terminal.gd) | Minuterie du terminal pendant la pause | INTERF-FIN |
| B3 | L'inventaire laisse le déplacement et le scénario actifs (hud.gd ; player.gd : partie entrées/déplacement seulement) | INTERF-FIN |
| B6 | Sauvegarde écrasée directement, chargement qui accepte des structures invalides (game.gd ; main.gd → requests) | INTERF-FIN |
| B7 | Remappage : effacement/échange qui supprime la dernière touche d'une action essentielle | INTERF-FIN |
| B8 | Stick gauche : pleine vitesse dès la sortie de la zone morte (player.gd : déplacement seulement) | INTERF-FIN |
| B9 | Style rétro qui neutralise taille et fond des sous-titres (hud.gd) | INTERF-FIN |
| B4 (room.gd, crt_screen.gdshader) | « Éclairs adoucis » : explosions lumineuses et clignotements rapides | REPRISES-VISUEL |
| B5 | « Sursauts réduits » : verre du plafonnier et pas du P4 (room.gd, smart_mirror.gd) | REPRISES-VISUEL |
| B2 (door.gd) | Minuterie des portes pendant la pause | REPRISES-VISUEL |
| C4 | SubViewport du CRT redessiné en permanence (room.gd) | REPRISES-VISUEL |
| B4 (smart_bulb.gd) | « Éclairs adoucis » : clignotements rapides des ampoules | REPRISES-SON |
| B11 | Un ancien fondu arrête une piste musicale relancée (sfx.gd, seance2.gd) | REPRISES-SON |
| A2 (haunt.gd ; hud.gd → requests) | Journaux de scénario/sous-titres qui grossissent | REPRISES-SON |
| A1 | Caches de cuisson VoxelGI qui retiennent matériaux/textures (house_room.gd, main.gd) | PERF |
| A3 | Lectures GPU récurrentes pour l'éclairage des mains (viewmodel.gd) — piste n°1 de la fuite | PERF |
| C2 | Coût d'Ultra (SSR pleine résolution, SSAO Ultra, atlas 8192, deux spots ombrés) (qualite.gd, viewmodel.gd) | PERF |
| C3 | Rayons et allocations de requêtes à haute cadence (player.gd, viewmodel.gd) | PERF |
