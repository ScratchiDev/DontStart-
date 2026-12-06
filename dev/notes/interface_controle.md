# Contrôle du lot V3-INTERFACE (vérifié dans le code à 2a49433)

Branche `aaa`, commit 2a49433 (« Passe triple A, vague 3 (en cours) : sauvegarde intermédiaire »). Le rapport
de fin de V3-INTERFACE est perdu (ancien conteneur), et ses tests et captures (`ecrans`, `aurelia`, `textes`,
`miroir_*`, `planche_interface.jpg`) n'ont pas été relancés depuis. Ce contrôle repose sur la lecture du code,
sans aucun lancement. « Branché » veut dire qu'un réglage est lu par le code qui l'applique, enregistré dans
`settings.cfg` et rechargé au démarrage.

Légende : **PRÉSENT ET BRANCHÉ** · **INCOMPLET** (présent, mais en deçà de la demande) · **MANQUANT**.

## 1. HUD minimal

| Élément demandé | Verdict | Preuve (fichier:fonction) |
|---|---|---|
| Invite d'interaction : petite, près du réticule, opacité 70 %, fondu 0,12 s | PRÉSENT ET BRANCHÉ | `hud.gd:_place_prompt` / `set_prompt` / `_fade_prompt`. La pastille [touche] + verbe est placée à `PROMPT_Y` 40 sous le réticule, avec un fondu `PROMPT_FADE` de 0,12 s, et cachée quand l'inventaire est ouvert. La touche affichée suit le périphérique (`hud.gd:_on_device`). |
| Réticule contextuel (option) | PRÉSENT ET BRANCHÉ | `hud.gd:_update_reticle` / `_draw_reticle` / `show_crosshair`, avec `Game.crosshair_mode` (« Contextuel » / « Toujours », `options_panel.gd:_page_jeu`). |
| Objectif qui s'efface après 8 s et revient (changement, inventaire, 60 s) | PRÉSENT ET BRANCHÉ | `hud.gd:_on_objective`, `_process_objective` (`OBJ_SHOW` 8, `OBJ_IDLE` 60, remis à zéro par `toggle_inventory`, l.1316) et `_draw_obj_bg`. Option `Game.objective_mode` (« S'efface » / « Toujours »). L'inventaire s'ouvre avec Tab ou I (`ui/controles.gd:DEFAULTS`). |
| Sous-titres blanc cassé, fond en option, taille | PRÉSENT ET BRANCHÉ | `ui/caption_bg.gd` est posé derrière `sub_lbl`, `snd_lbl` et `hint_lbl` (`hud.gd:_ready`, l.189-217). Les options sont `Game.subtitle_bg` (« Fond des sous-titres ») et `Game.subtitle_size` (« Normale » / « Grande », `UiStyle.SUB` 12 / `SUB_LARGE` 15). La couleur est `UiStyle.INK` (0.93, 0.91, 0.87). |
| Indicateur de sauvegarde | PRÉSENT ET BRANCHÉ | `game.gd:save_checkpoint` émet `saved` (l.635), relié dans `hud.gd:_ready` (l.276) à `hud.gd:show_saving` (`_build_save_indicator`, `_style_save`). |

## 2. Typographie

| Élément | Verdict | Preuve |
|---|---|---|
| Polices du style net (et non plus VT323 partout) | PRÉSENT ET BRANCHÉ | `ui/ui_style.gd`. Le style net utilise `sans()`, `sans_semi()` et `sans_it()` (Source Sans Pro), `serif_it()` (Source Serif Pro) et `mono()` (IBM Plex Mono). `pixel()` (VT323) reste pour le rétro, les terminaux et les caméras. Les tailles sont `SUB`, `BODY`, `MENU`, `SMALL`, `TINY`, `HEAD` et `LOGO`. |
| Écran-titre avec logo typographique | PRÉSENT | `menu.gd:_build_title` (« DON'T PLAY », rôle « logo » dans `menu.gd:_text`). Le rendu n'a pas été revu en image depuis la perte des captures. |
| Licences des polices | INCOMPLET | Les fichiers `OFL-*.txt` sont dans `godot/assets/fonts/` (dont `OFL-SourceSansPro.txt` et `OFL-SourceSerifPro.txt`), et la CI les copie dans `licences/`. Mais `CREDITS.md` ne nomme ni Source Sans Pro ni Source Serif Pro (défaut INTERF-06). |

## 3. Menu pause

| Élément | Verdict | Preuve |
|---|---|---|
| Vraie pause | PRÉSENT ET BRANCHÉ | `main.gd:pause` règle `get_tree().paused = true` (l.808), et `main.gd:resume` le remet à faux. `menu.gd:_pause_sounds` met la musique en pause (les autres sons s'arrêtent avec l'arbre). |
| Fond flouté | INCOMPLET | `menu.gd:_build` (l.83) utilise `shaders/ui_blur.gdshader`, qui lit `hint_screen_texture`. C'est l'écran en direct, pas une capture figée au moment de la pause. L'image est bien figée puisque l'arbre est en pause, mais le flou est recalculé à chaque image (défaut INTERF-05). |
| Entrées | PRÉSENT ET BRANCHÉ | `menu.gd:_build_pause` : Reprendre, Options, Commandes, Quitter vers le titre, Quitter le jeu. La boîte de confirmation est faite par `_build_confirm` / `_ask` / `_do_quit`, et `_fill_pause_info` affiche l'acte et l'objectif (`ACT_TITLES`). |

## 4. Options à onglets

| Élément | Verdict | Preuve |
|---|---|---|
| Onglets Image / Son / Commandes / Accessibilité / Jeu | PRÉSENT ET BRANCHÉ | `ui/options_panel.gd:TABS`, `show_tab`. On change d'onglet avec LB/RB ou avec Q/E physiques et PgUp/PgDn (`_input`, l.617-619). |
| Accessibles depuis le titre et la pause | PRÉSENT ET BRANCHÉ | `menu.gd:show_options("title")` (l.263, l.307) et `show_options("pause")` (l.342-344). Le retour se fait par `_options_back`. |
| Image : qualité, luminosité (avec mire), champ de vision, plein écran, style rétro, mains visibles, aberration chromatique | PRÉSENT ET BRANCHÉ | `options_panel.gd:_page_image`, `_update_quality`, `_build_mire` / `_update_mire`. Ces options sont lues par `game.gd:apply_settings` et `_apply_aberration`, `player.gd:fov_now` / `apply_settings` et `viewmodel.gd` (`Game.mains_visibles`, l.50 et l.769). |
| Son : volume général, musique et ambiance, voix, respiration (Oui / Discrète / Non), chuchotements | PRÉSENT ET BRANCHÉ | `options_panel.gd:_page_son`. Ces options sont appliquées par `game.gd:apply_ui_settings` : les bus Ambiance et Voix passent par `AudioEffectAmplify` (méta `reglage_volume`), `Sfx.breath_on` et `Sfx.breath_gain_db` règlent la respiration (−6 dB en « Discrète »). |
| Commandes : sensibilité souris ; manette (sensibilité du stick droit 0,3 à 2,5, inversion verticale, zone morte 0,05 à 0,35) ; touches | PRÉSENT ET BRANCHÉ | `options_panel.gd:_page_commandes`. Les réglages sont lus par `ui/manette.gd:_process` / `shape` (`Game.pad_sensitivity`, `pad_invert_y`, `pad_deadzone`) et enregistrés dans la section `[manette]` de `settings.cfg`. |
| Accessibilité : sous-titres des sons, fond et taille des sous-titres, sursauts réduits, éclairs adoucis, mouvements de la caméra | PRÉSENT ET BRANCHÉ | `options_panel.gd:_page_access`. `presence.gd:add_trauma` (l.183) lit `reduced_scares`, `presence.gd` (l.201) lit `soft_flashes` et `presence.gd:step` (l.307) lit `mouvements_camera`. |
| Jeu : point de visée, objectif, cartes de chapitre, transcription | PRÉSENT ET BRANCHÉ | `options_panel.gd:_page_jeu`, enregistrées dans la section `[jeu]`. |
| Indication des touches d'onglet en AZERTY | INCOMPLET | `options_panel.gd:_build` (l.80 et l.103) affiche `_tab_key("=Q", "LB")` et `_tab_key("=E", "RB")`. Le test est fait sur les touches physiques Q et E (l.618-619), qui portent « A » et « E » sur un clavier AZERTY : l'indication « Q » est donc fausse en AZERTY (défaut INTERF-03). |

## 5. Réaffectation des touches

| Élément | Verdict | Preuve |
|---|---|---|
| Deux emplacements par action, capture, conflits, échange | PRÉSENT ET BRANCHÉ | `ui/controles.gd:ACTIONS` / `SLOTS` 2 / `conflicts` / `assign` (l'échange se signale par une notice), `options_panel.gd:_start_capture` / `_end_capture` / `_refresh_bindings`. |
| Rétablir les touches par défaut | PRÉSENT ET BRANCHÉ | `options_panel.gd:_page_commandes` : le bouton appelle `Game.bindings = Controles.defaults()`, puis `Game.apply_bindings()`. |
| Enregistrement et application à l'InputMap | PRÉSENT ET BRANCHÉ | La section `[touches]` de `settings.cfg` est écrite par `game.gd:save_settings` et relue par `game.gd:_load_settings` avec `Controles.sanitize`. `ui/controles.gd:apply` met à jour l'InputMap. Pause reste fixée sur Échap (`Controles.FIXED`). |
| Réaffectation des boutons de manette | Non demandée | `ui/controles.gd:PAD` fixe la disposition Xbox. |

## 6. Manette

| Élément | Verdict | Preuve |
|---|---|---|
| Déplacement au stick gauche, boutons | PRÉSENT ET BRANCHÉ | `ui/controles.gd:PAD` ([axe, sens] pour les sticks, boutons Xbox) ajoutés à l'InputMap par `Controles.setup` / `apply`. |
| Regard au stick droit, zone morte, courbe, sensibilité, inversion | PRÉSENT ET BRANCHÉ | `ui/manette.gd:_process` / `look_vector` / `shape` (zone morte radiale, `CURVE` 1,7, `PITCH_K` 0,75). Le mouvement est injecté comme un `InputEventMouseMotion` (`Input.parse_input_event`, `FAKE_DEVICE` 77). |
| Navigation au focus dans tous les menus | PRÉSENT ET BRANCHÉ (menus) | `menu.gd:_focus_first` et `options_panel.gd:focus_first` / `_on_row_focus`. Le curseur est caché en manette (`ui/manette.gd:_set_pad`). |
| Invites selon le périphérique (glyphes Xbox / PlayStation) | PRÉSENT ET BRANCHÉ | `game.gd` émet le signal `input_device_changed` depuis `ui/manette.gd:_set_pad`. Il est reçu par `hud.gd:_on_device` et `ui/key_hints.gd:_rebuild`, qui utilisent `Controles.glyph` / `pad_glyphs` / `pad_names` (`PAD_NAMES`, `PAD_NAMES_PS`). |
| Manette dans les séances du terminal | MANQUANT | `terminal.gd:key_input(e: InputEventKey)` ne gère que le clavier : `KEY_1`..`KEY_3` pour les choix, la saisie de texte (`ask("MOT")`, `seance1.gd:310` ; « PROCHAIN JOUEUR », `seance1.gd:370`) et Espace ou Entrée pour avancer. Aucune action ni aucun bouton de manette n'y est lu, alors qu'on s'assoit au terminal pour les séances (défaut INTERF-02, majeur). |

## 7. Documents, inventaire, cartes de chapitre

| Élément | Verdict | Preuve |
|---|---|---|
| Documents sur papier avec transcription | PRÉSENT ET BRANCHÉ | `hud.gd:_build_paper` / `_style_paper` utilisent `shaders/ui_paper.gdshader` et `Paper002` (albédo et normale, l.916-918). La transcription s'ouvre avec `toggle_transcript` (touche T ; X en manette selon `Controles.PAD`), ou reste toujours visible avec `Game.transcript_always`. Les autres fonctions sont `read_paper`, `read_pages`, `read_image` et `close_paper`. |
| Inventaire sur papier, aperçu 3D en option | INCOMPLET | `hud.gd:_build_inventory` / `_style_inventory` / `_refresh_inventory` en font un panneau de texte (`RichTextLabel` dans un `PanelContainer`). Il n'y a ni aperçu 3D, ni sélection d'objet, ni fond Paper001 (défaut INTERF-04 ; l'aperçu 3D était facultatif). |
| Cartes de chapitre des actes I et II, titres du GDD, désactivables | PRÉSENT ET BRANCHÉ | `hud.gd:chapter_card` / `_show_chapter` / `_chapter_blocked` sont appelées par `acte1.gd:54` (« Acte I », « Lecteur A: ») et `acte2.gd:187` (« Acte II », « Essais réels »). Option `Game.chapter_cards`. |

## 8. Autres points relevés au contrôle

| Élément | Verdict | Preuve |
|---|---|---|
| Bouton « Tester les performances » (lance le banc) | MANQUANT | `banc.gd:launch` existe (méta `LAUNCH_META`), mais aucun script ne l'appelle : aucun menu n'a ce bouton (défaut INTERF-01). Le banc ne se lance qu'en ligne de commande (`-- --banc[=…]`). |
| Invite du miroir | À revoir | Voir le défaut INTERF-08 dans `defauts.json`. |
| Tests de l'interface (`ecrans`, `aurelia --sous-titres`, `textes`, `miroir_*`) et `planche_interface.jpg` | NON REFAITS | Les variantes existent dans `dev/atelier/run_all.sh` (`ecrans`, `migration_033`, `aurelia`, `textes`, `miroir_fixe`, `miroir_retourne`, `miroir_fui`, `miroir_retourne_aurelia`). Aucun résultat n'est conservé pour 2a49433 (défaut INTERF-07). |
| Texte « Cet après-midi… » de l'écran-titre | En attente de l'auteur | `menu.gd:257` dépend de la réponse aux questions du prologue (`prologue/questions_auteur.md`). |

## Résumé

- **Manquants :**
  - la manette dans les séances du terminal (`terminal.gd:key_input`) ;
  - le bouton « Tester les performances » (`banc.gd:launch` n'est appelé nulle part).
- **Incomplets :**
  - le fond de pause, flouté en direct (`hint_screen_texture`) au lieu d'une capture ;
  - l'inventaire, en texte sans papier, sans aperçu 3D ni sélection ;
  - l'indication Q/E des onglets, fausse en AZERTY ;
  - les crédits des polices Source Sans Pro et Source Serif Pro, absents de `CREDITS.md` ;
  - les tests et la planche de l'interface, à refaire.
- **Tout le reste de la liste de V3-INTERFACE est présent et branché :**
  - HUD, invite, réticule, objectif, sous-titres, indicateur de sauvegarde ;
  - typographie ;
  - pause vraie ;
  - options à onglets, depuis le titre et la pause, avec tous les réglages demandés ;
  - réaffectation des touches ;
  - manette dans le jeu et les menus, avec invites selon le périphérique ;
  - documents et transcription ;
  - cartes de chapitre.
