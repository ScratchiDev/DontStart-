# État et API de la passe « triple A » (vérifiés dans le code à 2a49433)

Ce fichier remplace `integ4/api_for_next.txt`, perdu avec l'ancien conteneur. Chaque point a été vérifié dans
le code (fichier:fonction ou fichier:ligne), en lecture seule et sans lancement.

- **Dépôt :** branche `aaa`, HEAD 2a49433. L'arbre de travail est propre, sauf `dev/`, qui n'est pas encore
  versionné : `dev/atelier/` (outils de test) et `dev/notes/` (ces notes).
- **`main` :** en 0.3.3 (4218725). La CI publie `main` : on n'y pousse jamais.
- **Projet :** Godot 4.7.2, Forward+, GDScript. Le monde est construit en code.

Le commit 2a49433 est une « sauvegarde intermédiaire » de la vague 3. Les lots V3-ETALONNAGE et V3-INTERFACE
ont été menés à 2a49433, mais leurs rapports finaux sont perdus. Les lots de reprise et V3-PERF n'ont pas
commencé. Les défauts ouverts sont dans `defauts.json`.

## 1. Couches

**Couches de rendu (visibilité, 1 à 20) :**

| N° | Constante | Rôle | Preuve |
|---|---|---|---|
| 1 | `Builder.LAYER_WORLD` | le monde | `builder.gd:8` |
| 11 | `Builder.LAYER_FEED_ONLY` | vue seulement par les caméras de flux qui l'acceptent (le miroir), jamais par le joueur | `builder.gd:15` ; retirée de la caméra du joueur dans `player.gd:127` |
| 12 | `Builder.LAYER_HIDDEN_FROM_FEEDS` | vue par le joueur, jamais par les caméras de flux | `builder.gd:16` |
| 13 | `Qualite.LAYER_NO_PROBE` | lumières que les sondes de reflets ignorent (la lampe de poche) | `qualite.gd:46`, `Qualite.hide_from_probes(l)` |
| 14 | `Viewmodel.LAYER` | mains, manche et lampe en vue à la première personne, vues par la seule caméra du joueur | `viewmodel.gd:62` ; l'appoint n'éclaire que cette couche (`light_cull_mask`, l.231) |
| 15 | `sdb.LAYER_EAU` | l'eau du bain (vue comme la couche 1, reflets par SSR et VoxelGI, pas de sonde figée) | `house/rooms/sdb.gd:56` |
| 16 | `room.LAYER_SCREEN_GLASS` et `bureau.LAYER_LAMP_SELF` | vitre de l'écran du PC (la lueur de l'écran ne l'éclaire pas) ; la lampe de bureau elle-même | `room.gd:83`, `house/rooms/bureau.gd:59` |
| 18 | `FeedCam.LAYER_IR` | appoint infrarouge des captures des caméras de flux (retiré de la caméra du joueur) | `devices/feed_cam.gd:27` |

`Builder.layer_bit(n)` renvoie `1 << (n - 1)`. `Builder.set_vis_layers(node, layers)` accepte un masque ou une
liste de numéros (`builder.gd:28-35`).

**Couches de collision :**

- 1 `LAYER_WORLD` : le monde.
- 4 `LAYER_INTERACT` : objets qu'on peut viser mais qui ne bloquent pas le joueur. Le rayon d'interaction a le
  masque 5.
- 20 à 24 et plus : zones acoustiques. 20 est `Builder.LAYER_ACOUSTIC` (`builder.gd:21`). `Acoustique.ROUTES`
  donne Master 20, Ambiance 21, Voix! 22, Master! 23 et Ambiance! 24, les suivantes à la demande, jusqu'à
  `ROUTE_LAYER_MAX` 32 (`acoustique.gd:49-50`).

## 2. Qualite (`scripts/qualite.gd`, `class_name Qualite`)

Le niveau va de 0 à 3 : `enum { BASSE, MOYENNE, ELEVEE, ULTRA }`, avec `NOMS`, `CLES` (pour `--qualite=`) et
`AIDE`.

**Tables par niveau (Basse / Moyenne / Élevée / Ultra) :**

| Table | Valeurs |
|---|---|
| `SCALE_3D` | 0,75 / 0,87 / 1 / 1 |
| `ANISO` | 2× / 4× / 8× / 16× |
| `LOD` | 1 / 2 / 1 / 0,5 |
| `FOG_GRID` | 96 / 64 / 96 / 128 |
| `ATLAS` | 4096 / 2048 / 4096 / 8192 |
| `SSR_STEPS` | 0 / 0 / 48 / 96 |

**Fonctions statiques :**

| Fonction | Ce qu'elle rend |
|---|---|
| `soft()` | `Main.software_renderer()`, le rendu logiciel |
| `wanted()` | le niveau voulu |
| `effective()` | le niveau voulu, plafonné à Élevée en rendu logiciel |
| `at_least(q)` | vrai si le niveau effectif est au moins `q` |
| `details_on()` | vrai hors rendu logiciel |
| `extras_on()` | vrai hors rendu logiciel et hors style rétro (`Game.style_retro`) |
| `reflections_on()` | `extras_on()` et au moins Élevée |
| `ssil_on()` | `extras_on()`, `tune("ssil", 1) > 0,5`, et Ultra, ou bien tune > 1,5 et au moins Élevée |
| `old_high()` | l'ancienne case « Qualité élevée » : au moins Moyenne en rétro, au moins Élevée en net |
| `gi_on()` | VoxelGI, brouillard volumétrique, SSAO et ombres de l'écran : au moins Moyenne en net, `old_high()` en rétro |
| `name_of(q)`, `from_name(s)` | conversion entre niveau et nom |
| `detect()` | carte intégrée → Moyenne, sinon Élevée |
| `describe()` | description du réglage |
| `fsr2_on(q, s)` | vrai en Ultra, ou en Élevée sauf avec `-- --aa-elevee=smaa` |
| `fsr2_scale(h)` | 1,0 jusqu'à 1440 px de haut, 0,77 jusqu'à 1800, 0,67 au-delà |
| `pcss_size(taille)` | taille de la pénombre des ombres douces |
| `apply(main)` | règle tout le rendu (détail plus bas) |
| `shadow_quality(q, retro, extras)` | qualité des ombres |

`ssil_on()` utilise `SSIL_RADIUS` 1,5, `SSIL_INTENSITY` 0,5 et `SSIL_SHARPNESS` 0,98. `fsr2_on()` utilise
`FSR2_SHARPNESS` 0,2.

`apply(main)` règle :

- la visibilité de la GI et le brouillard ;
- le SSAO, ses passes et sa qualité ;
- l'anticrénelage : FSR, FSR 2, SMAA ou FXAA ;
- la GI en demi-résolution ;
- le filtrage anisotrope et les LOD ;
- le SSR et la grille de brouillard ;
- l'atlas des ombres ;
- la VoxelGI en qualité haute (Ultra) ;
- la qualité du SSIL et le filtrage des décalques ;
- le PCSS, depuis la méta `"taille"` des lumières (la méta `"energie_base"` garde l'énergie d'origine).

**Règle R2 :** tout ce qui coûte au rendu est coupé quand `soft()` est vrai. Les nouveautés de lumière et de
post-traitement sont coupées en rétro (`extras_on()`).

## 3. Main (`scripts/main.gd`)

- **`_ready` :** crée la hantise (Haunt) et construit la maison. Ensuite, il lance l'Autotest si
  `Game.autotest`, sinon le Banc si `Banc.wanted()`, sinon `menu.show_start`.
- **Mesures :** `build_ms` (l.26, construction de la maison) et `gi_ms` (l.27, cuisson de la VoxelGI de la
  chambre).
- **`_apply_quality` :** appelle `Qualite.apply`, `_apply_video` et `_update_reflections`.
- **`_apply_video` (l.225) :**
  - courbe de tons : ACES en rétro ; en net, AgX avec `AGX_EXPOSURE` 1,3, `AGX_WHITE` 3 et `AGX_CONTRAST` 1,35 ;
  - halo `FULL_GLOW_*` (seuil 1,3, intensité 0,45) sur une vraie carte ;
  - SSIL (`ssil_k`) ;
  - lumière ambiante `tune("ambiant", NET_AMBIENT 0,22)` ;
  - cookie de la lampe (`flash_cookie_net()`, si `tune cookie`) ;
  - `light_indirect_energy` de la lampe `flash_gi_net()` (`FLASH_GI_NET` 2,0, `FLASH_GI_SOFT` 6) ;
  - lune de la chambre de la mère : `MERE_MOON_NET` 2,4 et brouillard `MERE_MOON_FOG_NET` 0,25 ;
  - `_apply_auto_exposure` ;
  - paramètres du filtre plein écran : `black_point` et `toe` (de `net_curve`), `white_point` (`NET_WHITE_POINT`
    0,74), genou d'épaule 0,45, `lut` et `lut_mix`.
- **`software_renderer()` (l.682) :** rendu logiciel si la carte est llvmpipe, lavapipe, swiftshader ou
  « basic render », ou en mode sans affichage, sauf avec `--rendu-complet`. `Main._soft` force la valeur.
- **`pause()` / `resume()` (l.807 / l.812) :** mettent `get_tree().paused` à vrai ou faux.
- **`_unhandled_input` :** quand le joueur est assis, envoie au terminal les seules touches du clavier
  (`InputEventKey`).
- **`_update_dof` :** flou de profondeur `DOF_SEATED` et `DOF_PAPER`.
- **Signal `reflections_settled` :** les reflets sont prêts.

### 3.1 `Main.tune(key, fallback)` (l.509) et ses 27 clés

On peut changer une clé à chaud avec `Main.tunes[clé] = v` (variable statique). En ligne de commande,
`-- --tune=clé:valeur,clé:valeur` est lu une seule fois. Sans réglage, la clé vaut sa valeur par défaut.

| Clé | Défaut | Où | Effet |
|---|---|---|---|
| `spill` | 0,02 | `player.gd:267` (`SPILL_ENERGY`) | énergie du débordement de la lampe (SpotLight3D « Debordement ») |
| `spill_angle` | 58 | `player.gd:268` (`SPILL_ANGLE`) | angle du débordement |
| `flash_k` | 1,0 | `player.gd:205` (`FLASH_NET_K`) | énergie de la lampe en rendu net |
| `ssil_k` | 0,5 | `main.gd:279` | intensité du SSIL |
| `ambiant` | 0,22 | `main.gd:288` | lumière ambiante en net |
| `cookie` | 1 | `main.gd:293` | cookie de la lampe en net (0 : celui d'avant) |
| `lune_mere` | 2,4 | `main.gd:303` | lune de la chambre de la mère |
| `lune_mere_fog` | 0,25 | `main.gd:304` | part de cette lune dans le brouillard |
| `lut` | 1 | `main.gd:336` et l.525 | LUT d'étalonnage (0 : coupée ; 2 : LUT identité, pour contrôle) |
| `expo_auto` | 1 en jeu, 0 en autotest | `main.gd:344` | exposition automatique bornée |
| `expo_seuil` | 0,4 | `main.gd:355` (`AUTO_EXPO_SCALE`) | seuil d'exposition |
| `couronne` | 0,42 | `main.gd:575` (`COOKIE_CORONA`) | couronne du cookie |
| `flash_gi` | 2,0 | `main.gd:638` | GI de la lampe (aussi `--flash-gi=`) |
| `noir` | 0,002 | `main.gd:660` (`FULL_BLACK_POINT`) | point noir sur une vraie carte |
| `ssil` | 1 | `qualite.gd:102` | SSIL (0 : coupé ; plus de 1,5 : aussi en Élevée) |
| `aim` | 1 | `viewmodel.gd:959` | visée de la lampe tenue au point réel |
| `bal_floor` | 0,035 | `viewmodel.gd:1335` | plancher de l'équilibre de la main |
| `bal_high` | 1,0 | `viewmodel.gd:1336` | plafond de l'équilibre de la main |
| `sky` | 0,8 | `outside.gd:879` (`SKY_NET_K`) | ciel en net |
| `bolt_k` | 0,4 | `outside.gd:913` (`BOLT_NET_K`) | force de l'éclair |
| `bolt_amb` | 0,8 | `outside.gd:916` (`BOLT_AMBIENT`) | ambiance pendant l'éclair |
| `moon_flash` | 3 | `outside.gd:917` (`MOON_FLASH_K`) | lunes des fenêtres pendant l'éclair |
| `flash_expo` | 1 | `outside.gd:919` (`FLASH_EXPO_K`) | exposition pendant l'éclair |
| `tulipe` | 0,6 | `house/rooms/couloir.gd:1215` (`SHADE_GLOW_NET`) | lueur des tulipes du couloir |
| `couloir_l1`, `couloir_l2`, `couloir_l3` | 0,08 / 0,18 / 0 | `house/rooms/couloir.gd:1222` (`NIGHT_REST`) | ampoules du couloir au repos, la nuit |
| `lune_k` | 1 | `house/house.gd:634` | lunes des fenêtres |
| `ir_photo` | 0,25 | `devices/feed_cam.gd:252` (`capture_fill`) | appoint infrarouge des photos |

### 3.2 Courbe, LUT, exposition

- **`net_curve(lum)` (l.658) :** donne le point noir et le pied de courbe.
  - Point noir : `NET_BLACK_POINT` 0,008 en rendu logiciel, `tune("noir", 0,002)` sur une vraie carte.
  - Pied de courbe : `NET_TOE` 0,06.
  - La luminosité joue sur les deux (`LUMINOSITE_BLACK` 0,02, `LUMINOSITE_TOE` 0,12).
  - `net_display(v, curve)` applique la courbe.
- **LUT : `lut_texture()` (l.524), `_grade` (l.551) et `lut_on()` (l.335, qui vaut `extras_on()` et `tune lut`).**
  - Format : 32³ en RGBA8, calculée une seule fois.
  - `LUT_SATURATION` : 0,9.
  - `LUT_SHADOW_DESAT` : 0,3.
  - Ombres froides : `LUT_SHADOW_TINT` (0,97, 0,995, 1,045).
  - Hautes lumières ambrées : `LUT_HIGH_TINT` (1,035, 1, 0,93).
  - Courbe en S : `LUT_S` 0,12, avec pivot à 0,3.
- **Exposition automatique : `_apply_auto_exposure(net)` (l.343) et `_on_lightning` (l.365).**
  - Elle passe par `CameraAttributesPractical`, nommé « exposition_bornee », sur la caméra du joueur seulement
    (pas sur l'environnement partagé avec les caméras de flux).
  - Elle est active à partir de Moyenne, en rendu net, et coupée en autotest sauf avec `tune expo_auto:1`.
  - Bornes : de `s` à `s × 2^1,5` (`AUTO_EXPO_SCALE` 0,4, `AUTO_EXPO_MIN_EV` −1,5).
  - Vitesse : 0,5, et 2,5 pendant 1 s après un éclair (signal `outside.lightning_struck`).
  - **Écarts avec le plan V3-ETAL :** le code n'éclaircit jamais (« sous le seuil, le facteur vaut 1 »), alors
    que le plan demandait jusqu'à +0,75 EV dans le noir. En autotest, l'exposition est coupée au lieu de passer
    à la vitesse 20.
- **Fonctions de lancement :** `agx_exposure()` (`--expo=`), `flash_gi_net()` (`--flash-gi=`) et
  `fog_gi_inject()` (`--fog-gi=`, `FULL_FOG_GI_INJECT` 1,0), qui passent toutes par `_cmd_float`.
- **`flash_cookie_net()` (l.574) :** cookie de 192 px (`COOKIE_NET_SIZE`), profil `_cookie_profile`.

## 4. Construction : Builder, Wear, Surfaces

### Builder (`scripts/builder.gd`)

- **Création :** `prop(model, pos, rot, size, solid, tint, label, ph)` pose un accessoire, inscrit dans
  `props[]`, avec collision. `model(ph_id, pos, rot_deg, fit_size, solid, opts)` pose un modèle Poly Haven,
  adapté à sa boîte avec un étirement de `STRETCH_MIN` 0,7 à `STRETCH_MAX` 1,3.
- **`detail(ph_id, pos, rot_deg, fit, opts)` (l.1941) :** habillage, selon la règle R5 (seulement depuis
  `dress_details()`, jamais depuis `furnish()`).
  - Pas de collision, jamais dans `props`, nommé `Detail_<id>_<n>`.
  - Hors de la cuisson VoxelGI.
  - Sans ombre sous 0,3 m (`DETAIL_NO_SHADOW`), caché au-delà de 7 m (`DETAIL_RANGE`).
  - Chargé en arrière-plan avec `ResourceLoader.load_threaded_request`, puis posé à raison de 4 ms par image
    (`DETAIL_FRAME_US`).
  - Rend `null` en rendu allégé ou avec `--kenney`.
- **Chargement des détails :** `preload_details(ids)` (l.1968) lance le préchargement ; il n'est pas appelé
  pour `gp` (défaut PERF-04). `details_pending()` donne le nombre de détails en attente.
- **`HouseRoom.dress_details()` (`house_room.gd:183`, vide par défaut) :** redéfinie dans `room.gd:2415`.
  `decor.gd:dress()` est l'habillage du décor.
- **`soft_render()` (l.1373) :** rendu logiciel ou `Qualite.soft()`.
- **`box_mesh`, `bevel_box_mesh` :** boîtes à biseau (pas de biseau en rendu allégé).
- **Autres primitives :** `rounded_box_mesh`, `lathe_mesh`, `loft_mesh`, `cylinder_mesh`, `pillow_mesh`,
  `superellipse`, `rug_mesh` (tapis tissés : `RUG_*`, `_woven_rug`, `RUG_ROOM_DESIGN`).
- **Matériaux et murs :** `paper_albedo(m, k)` et `wall(...)`.

### Wear (`scripts/wear.gd`, usure en décalques)

- **`decal(parent, kind, center, normal, up, size_u, size_v, opts)`** pose un décalque ; les types sont
  `KINDS` et `STYLE`.
- **Usure d'une pièce :** `wall_base(room, h, opts)`, `ceiling_corners(room, opts)`,
  `path(room, points, width, opts)` (`PATH_TINT`, `PATH_MIX` : parquet 0,6, moquette 0,55, carrelage 0,3) et
  `footprints(parent, points, opts)` (`FOOT_SIZE`).
- **`deco_on()`** est faux en rendu logiciel et en Basse.
- **Utilitaires :** `hash_pos`, `hash01`, `basis_for`, `openings`, `subtract_spans`, `files`, `variants` et
  `release`.
- **Fondu :** `FADE_BEGIN` 9 m, `FADE_LENGTH` 2 m.
- `wear.gd` n'a pas été touché en vague 3.

### Surfaces (`scripts/surfaces.gd`, matériaux PBR)

- **Matériaux :**
  - `pbr(base, meters, tint, normal_scale, ao, aniso, rough, metal)` ;
  - `pbr_acg(base, meters, tint, normal_scale, aniso)` ;
  - `world_uv(m, meters, aniso)` ;
  - `grime(m, scale, hd)` ;
  - `grime_texture` ;
  - `schedule_hd` et `_swap_hd`, la crasse HD posée après la construction.
- **Construction :** `build(mats)`, `_build_retouches(mats)` et `after_build(tree)`.
- **Valeurs de la vague 3 :**
  - `MOQUETTE_PATH_TINT` (0,66, 0,53, 0,47) et `MOQUETTE_PATH_MIX` 0,9 ;
  - `PARQUET_SPECULAR` 0,28 ;
  - `FULL_MOQUETTE_TINT` (0,55, 0,35, 0,305) ;
  - `FULL_WALL_PAINT`.

## 5. Présence (`scripts/presence.gd`) et champ de vision

- **Mise en place :** `player.gd` crée la présence (`presence = PRESENCE.new()`) et appelle `setup(p)`.
  `presence.gd` appartient au groupe « presence ».
- **API :**
  - `add_trauma(v, scare := false)` (l.182) : ignoré si `scare` et « Sursauts réduits » (`Game.reduced_scares`).
    Les autres scripts l'appellent par `get_tree().call_group("presence", "add_trauma", v, sursaut)`.
  - `step_impact(speed)`, `on_toggle(on)`, `burst(beats, strong)`, `blend_from(xf)`, `lamp_local()`,
    `step(delta, inp)` et `bench()`.
- **Constantes :**
  - Secousse : `SHAKE_DEG` (1,6, 1,2, 2,2), `SHAKE_POS` 0,012, `TRAUMA_DECAY` 1,1, `STING_TRAUMA` 0,35.
  - Respiration : `BREATH_*`.
  - Pas : `STEP_*`.
  - Retard de la lampe : `LAG_K` 700, `LAG_C` 31,5, `LAG_MAX_DEG` 5.
  - Course : `SPRINT_*`.
  - Tremblement : `TREMOR_*`.
  - Rafales : `BURST_*`, avec `SOFT_BEAT` 0,34 s pour « Éclairs adoucis ».
- **Réglages lus :**
  - tous les mouvements sont multipliés par `Game.mouvements_camera` (0 à 1 ; 0 rend la caméra de la 0.3.3) ;
  - `soft_flashes` est lu l.201.
- **En autotest :** la présence est coupée, sauf avec `--presence` ; `--presence-trace=` enregistre une trace.
- **Appels de `add_trauma` :**
  - `outside.gd:982` : tonnerre proche, `THUNDER_SHAKE` 0,05, pas un sursaut ;
  - `door.gd:903` : porte claquée, `SLAM_TRAUMA`, sursaut ;
  - `room.gd:2865` : le visage, 1,0, sursaut ;
  - `presence.gd:516` : `_on_sting`, sur `Sfx.stung` ;
  - `presence.gd:709` et l.713 : banc interne.
- **Appels manquants :** coups à la porte, plafond qui éclate, ampoule connectée qui éclate, hantise (défaut
  RSON-03).
- **Champ de vision :**
  - `Game.fov` : défaut `FOV_DEFAULT` 62, de `FOV_MIN` 55 à `FOV_MAX` 80, réglé dans les options.
  - `player.gd:fov_now()` = `lerp(clamp(Game.fov), SEAT_FOV 46, seat_k)`, avec `STAND_FOV_TIME` 0,9 s.
  - `player.gd:apply_settings` est branché sur `Game.settings_changed`.

## 6. Mains et lampe (`scripts/viewmodel.gd`, `class_name Viewmodel`) et `player.gd`

- **Modèles :** `assets/models/mains/main_<héros>.glb`, faits par `tools/make_hands.py`. Chaque modèle a une
  main droite MakeHuman (CC0) qui tient une lampe des années 90, une manche de sweat et, pour Aurèlia, un
  bracelet.
- **Mise en place :** `setup(p, cam, flash)` (l.240), appelée par `player.gd`.
- **`wanted()` (l.768) :** la vue est montrée selon `Game.mains_visibles` (aussi lu l.50), la phase de jeu et
  la position du joueur (pas assis).
- **Visée :** la lampe vise le point réel (`tune aim`, l.959).
- **Équilibre de la main :** mesuré sur l'image (`_patch_lum`), avec `BAL_FLOOR_NET` 0,035 et `BAL_HIGH_NET`
  1,0 (l.1335-1336). `reset_balance()` le remet à zéro.
- **`player.gd` :**
  - Débordement de la lampe : `SPILL_ANGLE` 58, `SPILL_ENERGY` 0,02 (« Reprise : à 2 % sur 58° »,
    2a49433), `SPILL_ATTENUATION` 2,5, `SPILL_RANGE` 6, `SPILL_SPECULAR` 0,3. `_build_spill` et
    `_update_spill` ne l'activent que si `extras_on()`.
    - Le retour à 0,012 sur 45° voulu en fin d'étalonnage n'a jamais été commité (défaut ETAL-02).
  - Lampe en rendu net : `FLASH_NET_K` 1,0, `FLASH_SPECULAR_NET` 0,2, `FLASH_NEAR_*` et `_flash_near_target`
    (rayon lancé depuis la lampe quand les mains sont visibles).

## 7. Son

- **Sfx (`scripts/sfx.gd`, autoload) :**
  - **Signaux :** `silenced(seconds)`, `stung(db)` (émis par `sting()`, l.669) et `silence_ended`.
  - **Bus créés :**
    - Ambiance et Voix ;
    - Tonnerre, envoyé dans Ambiance ;
    - Joueur, pour les pas, avec la réverbération de la pièce ;
    - `ensure_bus(name, send, occludable)`.
  - **Lecture :**
    - `play(sound, db, pitch, bus)` : le tonnerre passe par le bus Tonnerre ;
    - `play_at`, `voice_at` (bus Voix) et `play_3d(sound, pos, opts)` ;
    - `attach(p, occlusion, reverb)` ;
    - `loop(sound, db, at, parent, bus)` ;
    - `hum_move(from, to, seconds, db)` (bus Voix) ;
    - `music(track, db, fade)`.
  - **Silence et ambiance :** `silence`, `silence_hold`, `is_silent`, `can_flash`, `duck_ambiance`.
  - **Battement de cœur :** `heart_volume(stress)` et `refresh_heart`.
  - **Respiration :** `breath_volume(drive)`, réglée par `breath_on` et `breath_gain_db` (l.784-785, venant de
    l'option « Respiration »).
  - **Pièces :** `room_of`, `listener_room`, `hearing_class`, `set_window_open`.
  - `on_house_built(main)` crée l'acoustique.
  - `sfx.gd` n'a pas été touché en vague 3.
- **CreatureSfx (`scripts/creature_sfx.gd`) :**
  - Bus « Entite ». Les sons sont `assets/audio/creature/*.wav`, faits par `make_creature.py`.
  - **Fonctions :**
    - `signature(pos, db_extra, caption)`, avec `SIGNATURE_COOLDOWN` 40 s ;
    - `announce(dev, force)` ;
    - `swell(seconds, db)` ;
    - `imitate(sound, pos, caption, db_extra)` ;
    - `parasite(pos)` ;
    - `body_jump(pos)`, `body_approach(points, interval, accel)` et `body_gone()` ;
    - `sting(db)` : `STING_LOW_DB` −9, `STING_HIGH_DB` 1 ; avec « Sursauts réduits », `STING_REDUCED_DB` −14 ;
    - les réactions `on_move`, `on_say`, `on_stress`, `on_story` et `on_knock`.
  - **Sous-titres :** `*_CAPTION`.
  - `creature_sfx.gd` n'a pas été touché en vague 3.
- **Acoustique (`scripts/acoustique.gd`, `class_name Acoustique`) :**
  - **Zones :** Area3D par pièce et par route (`ROUTES`), au rectangle intérieur des pièces
    (`HouseData.F1_ROOMS`), qui redirigent le son direct et l'envoient vers la réverbération (`Rev_feutree`,
    `Rev_chambre`, `Rev_couloir`, `Rev_carrelage`, `Rev_cage`).
  - **Occlusion :**
    - Classe d'écoute, du plus court chemin entre la pièce de l'auditeur et la source : `meme`, `ouverte`,
      `entrouverte`, `fermee`, `loin`.
    - Coûts : `COST_OPEN` 1,5, `COST_AJAR` 4, `COST_SHUT` 9, `COST_WALL` 11.
    - Bus `<bus>~<classe>` et `Rev_sourd`.
  - **Tonnerre :** filtré selon les fenêtres de la pièce (`TONNERRE`).
  - **Pluie :** pluie aux fenêtres (`RAIN_*`) et sur le toit.
  - **Bruits de la maison :** vent, frigo, charpente, tuyaux.
  - **Fonctions statiques :** `room_at(p)`, `door_rooms`, `share_wall`, `edges`, `door_state`.
  - `static var occludable` liste les bus soumis à l'occlusion.

## 8. Banc d'essai (`scripts/banc.gd`, `class_name Banc`)

- **Lancement :** `-- --banc[=rapide|basse|moyenne|elevee|ultra]`. Les options du moteur, comme
  `--resolution`, vont avant « -- ».
- **Déroulement :**
  - Pour chaque niveau, les 6 pièces `ROOMS` (`mere`, `couloir`, `sdb`, `amis`, `bureau`, `gp`), de jour et de
    nuit, soit 12 vues.
  - Chauffe de `WARMUP_S` 1,5 s, puis mesure de `MEASURE_S` 4 s par vue.
  - Synchronisation verticale coupée.
- **Mesures :**
  - images par seconde moyennes et « 1 % bas » ;
  - temps de rendu de la carte et du processeur ;
  - appels de dessin ;
  - mémoire vidéo maximale et mémoire du jeu ;
  - `build_ms` et `gi_ms`.
- **Sorties :** `user://banc.csv` (séparateur « ; », avec une colonne « rendu ») et `user://banc.txt`
  (verdict à 60 i/s).
- **Fonctions :** `Banc.wanted()` (l.56), et `Banc.launch(tree)` (l.67, méta `LAUNCH_META`), qui n'est appelé
  par aucun menu (défaut INTERF-01).
- **Limites :**
  - le banc mesure des vues fixes, pas un parcours en mouvement (défaut du lot ETAL-FIN) ;
  - en rendu logiciel, `SOFT_FRAMES` 3 : les chiffres n'y ont pas de sens.

## 9. Interface (`scripts/ui/`, `hud.gd`, `menu.gd`, `game.gd`)

Le détail, élément par élément, est dans `interface_controle.md`.

- **`scripts/ui/` :**
  - `ui_style.gd` (`UiStyle`) : couleurs `INK`, `ACCENT`, `WARN`, `PANEL` et `SCRIM`, tailles, et polices :
    - Source Sans Pro et Source Serif Pro en net ;
    - IBM Plex Mono pour le texte à chasse fixe ;
    - VT323 (`pixel()`) en rétro, sur les terminaux et les caméras.
  - `controles.gd` (`Controles`) : `ACTIONS`, `FIXED` (pause sur Échap), `SLOTS` 2, `DEFAULTS`, `PAD`,
    `PAD_NAMES`, `PAD_NAMES_PS`, et les fonctions `setup`, `apply`, `sanitize`, `conflicts`, `assign`, `glyph`,
    `pad_glyphs`.
  - `manette.gd` : le stick droit est converti en mouvement de souris ; zone morte radiale et courbe.
  - `options_panel.gd` : 5 onglets.
  - `option_row.gd`, `menu_entry.gd`, `key_hints.gd`, `caption_bg.gd`.
- **`hud.gd` :**
  - invite, réticule, objectif, sous-titres et sous-titres des sons, indicateur de sauvegarde, cartes de
    chapitre ;
  - feuille de papier (`ui_paper.gdshader`, Paper002) avec transcription ;
  - inventaire en texte ;
  - vue d'écran (`show_screen`).
- **`menu.gd` :**
  - écran-titre, avertissement, choix du héros ;
  - pause floutée (`ui_blur.gdshader`), confirmation, options ;
  - `_focus_first` et `_pause_sounds`.
- **`game.gd` (autoload Game) :**
  - **Réglages de `settings.cfg` :**
    - `[controls]` : `mouse_sensitivity` ;
    - `[audio]` : `master_volume`, `chuchotements`, `respiration`, `volume_ambiance`, `volume_voix` ;
    - `[video]` : `fullscreen`, `qualite`, `luminosite`, `fov`, `style_retro`, `mains_visibles`,
      `aberration_chromatique` ;
    - `[confort]` : `mouvements_camera` ;
    - `[accessibilite]` : `sursauts_reduits`, `eclairs_adoucis`, `sous_titres_sons`, `avertissement_vu`,
      `fond_sous_titres`, `taille_sous_titres` ;
    - `[touches]` : une clé par action ;
    - `[manette]` : `sensibilite`, `inverser_vertical`, `zone_morte` ;
    - `[jeu]` : `point_de_visee`, `cartes_de_chapitre`, `objectif`, `transcription`.
  - **Signaux :** `saved(id)`, `input_device_changed(pad)`, `ui_settings_changed`, `settings_changed`.
  - **Fonctions :** `apply_settings`, `apply_ui_settings`, `apply_bindings`, `save_settings` (l.309),
    `_load_settings` (l.261), `save_checkpoint` (l.614) et `quit_game`.
  - Le nœud Manette est un enfant de Game.

## 10. Autotest : modes et options

Dans `autotest.gd:run`, le premier mode qui correspond est lancé :

| Mode | Option | Fonction |
|---|---|---|
| Aperçus de pièces | `--preview=<pièces>` | `run_previews` |
| Étalonnage | `--preview=<pièces> --etal=<v0>/<v1>/…` | `run_etal` (variantes `clé:valeur` de `Main.tune`, `base`, `mains:0`, `jour:1`, `eclair:1`, `\|mere,gp`) |
| Séance 1 seule | `--seance=<choix>/<réponses>` | `run_seance` |
| Chargement d'une sauvegarde | `--charger=<id>` (C1, C2, C3, 031) | `run_load` |
| Séance 2 | `--seance2=changer\|delai\|confirmer\|absorbe` | `run_seance2` |
| Écrans | `--ecrans` | `run_screens` |
| Miroir | `--miroir=fixe\|retourne\|fui` | `run_miroir` |
| Fin « absorbé » | `--absorbe` | `run_absorbe` |
| Indices | `--indices` | `run_indices` |
| Revue | `--revue` | `run_revue` |
| Parcours principal (par défaut) | `--autotest` | `run_main` (A1 à A8, B1 à B18, C1 à C9) |

**Autres options du jeu, toutes après « -- » :**

- **Lancement :** `--autotest`, `--shots=<dossier>`, `--hero=<héros>`, `--qualite=basse|moyenne|elevee|ultra`
  (`game.gd:_enter_tree`, sans enregistrement).
- **Vérifications attendues :** `--attendu=<fin>:<jauge>` et `--attendu-qualite=<niveau>`.
- **Rendu :**
  - `--rendu-complet` : réglages d'une vraie carte sur un rendu logiciel ;
  - `--aa-elevee=smaa` : pas de FSR 2 en Élevée ;
  - `--kenney` : modèles Kenney seuls ;
  - `--tune=…` ; `--expo=`, `--flash-gi=`, `--fog-gi=`.
- **Étalonnage :** `--etalonnage=<vues>` (captures d'étalonnage, `calibration_shots`).
- **Présence :** `--presence` (présence active en autotest) et `--presence-trace=`.
- **Sous-titres :** `--sous-titres` (sous-titres des sons pour ce lancement).
- **Banc :** `--banc[=…]`.
- **Options des scènes de `tests/` :** `--quitter=`, `--cas=`, `--pas=`, `--voie=`, `--partie=`.

**Limites des tests :**

- B16 : `build_ms` ≤ 1,5 × `BUILD_MS_030` 2250, soit 3375 ms, et `gi_ms` ≤ 1,5 × `GI_MS_030` 950, soit
  1425 ms (`autotest.gd:2098`).
- C8 : parcours complet en moins de 900 s (`autotest.gd:658`).
- Ces durées ne valent rien en profil complet sur lavapipe (`autotest.gd:complet_logiciel`).

**Suite de tests :** `dev/atelier/run_all.sh` (environ 60 variantes : `analyse`, `textes`, `principal`, les
bancs de `tests/`, `aurelia --sous-titres`, `ultra_logiciel`, `presence`, `complet` (`--rendu-complet
--aa-elevee=smaa`), les fins, les chargements, `ecrans`, `migration_033`, les miroirs, les séances 2,
`apercus`, `apercus_basse`, `retro_apercus`, les sorties). Elle s'accompagne de `preview.sh`, `stats.py`,
`pck_list.py` et `planche.py`. Le mode d'emploi est dans `dev/atelier/LISEZMOI.md`.

**Dernières mesures connues (fin de V3-ETAL, d'après l'historique, non refaites) :**

- `principal` : 543 s ;
- maison : 2480 ms ;
- GI : 590 ms ;
- `complet` (SMAA) : 771 s.
