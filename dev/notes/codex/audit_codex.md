# Audit indépendant de Don't Play — commit `2a49433`

| ID | Gravité | Constat | Fichier et ligne | Certitude |
|---|---|---|---|---|
| A1 | Majeure | Les caches de cuisson VoxelGI retiennent les matériaux et textures des maisons précédentes | `house_room.gd:79`, `main.gd:167` | Élevée |
| A2 | Mineure | Les journaux de scénario et de sous-titres grossissent pendant la partie | `haunt.gd:398`, `hud.gd:1457`, `hud.gd:1524` | Élevée |
| A3 | Majeure | L’éclairage des mains déclenche des lectures GPU récurrentes. C’est le premier chemin de rendu à isoler pour le problème signalé | `viewmodel.gd:1191`, `viewmodel.gd:1256` | Élevée sur le chemin exécuté, faible sur son lien avec les 5–8 Mo/s |
| B1 | Critique | Certaines branches de la séance 1 bloquent à la manette seule | `main.gd:786`, `terminal.gd:751`, `seance1.gd:310` | Élevée |
| B2 | Majeure | Plusieurs minuteries de jeu continuent pendant la pause | `outside.gd:951`, `door.gd:887`, `terminal.gd:508` | Élevée |
| B3 | Moyenne | L’inventaire laisse le déplacement et le scénario actifs | `hud.gd:1309`, `player.gd:213` | Élevée |
| B4 | Majeure | « Éclairs adoucis » laisse passer des clignotements rapides et des explosions lumineuses | `smart_bulb.gd:131`, `room.gd:2731`, `crt_screen.gdshader:68` | Élevée |
| B5 | Moyenne | « Sursauts réduits » laisse le verre du plafonnier au volume normal et atténue les pas du P4 de 9 dB sur les 12 prévus | `room.gd:2807`, `room.gd:2822`, `smart_mirror.gd:728` | Élevée |
| B6 | Majeure | La sauvegarde unique est écrasée directement et son chargement accepte des structures invalides | `game.gd:629`, `game.gd:654`, `main.gd:776` | Élevée |
| B7 | Moyenne | Un effacement ou un échange de touches peut supprimer la dernière commande clavier d’une action essentielle | `controles.gd:239`, `options_panel.gd:569` | Élevée |
| B8 | Moyenne | Le stick gauche donne la pleine vitesse dès la sortie de la zone morte | `player.gd:214` | Élevée |
| B9 | Moyenne | Le style rétro neutralise les options de taille et de fond des sous-titres | `hud.gd:313`, `hud.gd:379`, `hud.gd:1413` | Élevée |
| B10 | Moyenne | L’aberration chromatique de base est réappliquée lors d’une reconstruction de la scène | `main.gd:57`, `main.gd:318`, `game.gd:403` | Élevée en rétro |
| B11 | Moyenne | Un ancien fondu peut arrêter une piste musicale déjà relancée | `sfx.gd:640`, `seance2.gd:232` | Élevée |
| C1 | Majeure | Le banc mesure en phase titre, mains cachées, et juge les 60 i/s sur la moyenne | `main.gd:74`, `banc.gd:93`, `banc.gd:265` | Élevée |
| C2 | Majeure | Ultra cumule SSR pleine résolution, SSAO Ultra, atlas 8192 et deux spots mobiles avec ombres pour la lampe | `qualite.gd:52`, `qualite.gd:277`, `viewmodel.gd:1037` | Élevée sur les réglages, coût à mesurer |
| C3 | Moyenne | La lampe et les mains répètent les rayons et les allocations de requêtes à haute cadence | `player.gd:280`, `viewmodel.gd:397`, `viewmodel.gd:409` | Élevée sur le travail, coût à mesurer |
| C4 | Moyenne | Le SubViewport du CRT se redessine en permanence | `room.gd:1766` | Élevée sur la cadence, coût à mesurer |

**La hausse continue de 5 à 8 Mo/s reste à attribuer.** La lecture du code établit deux croissances distinctes, une rétention à chaque reconstruction de la maison et une accumulation de petits journaux en cours de partie. Leur cadence ne correspond pas à celle signalée. La lecture GPU des mains est le premier chemin à isoler pendant une partie, avec un point de comparaison dès le titre, où les mains sont masquées. Le banc actuel exclut ce chemin de ses mesures.

Audit statique en lecture seule des 52 scripts GDScript, des neuf shaders et de `project.godot`, confrontés à la spécification v0.3 et au GDD. Le dépôt est resté intact. Le débit mémoire, les correctifs proposés et les performances sur RTX 3070 restent à vérifier en exécution. [Spécification v0.3](../../../docs/v0.3.md) · [GDD](../../../docs/GDD.md)

## A. Fuites et croissance mémoire

### A1 — Les caches de cuisson survivent à la maison

**Majeure · certitude élevée.** `static var _proxy_of := {}` et `static var _avg_of := {}` conservent leurs clés `Material` et `Texture2D`. `_proxy_of[m] = out` retient aussi les matériaux pour lesquels `out` vaut `null`. Au retour au titre puis à la reprise, la maison reconstruite fournit de nouvelles instances de matériaux. Les anciennes restent référencées, avec les textures auxquelles elles renvoient. La croissance se fait par paliers à chaque reconstruction. [house_room.gd:79](../../../godot/scripts/house_room.gd:79) · [main.gd:152](../../../godot/scripts/main.gd:152) · [menu.gd:404](../../../godot/scripts/menu.gd:404)

Conserver le partage des caches entre toutes les cuissons d’une construction, puis les vider après la dernière.

```diff
# house_room.gd
+static func clear_bake_cache() -> void:
+	_proxy_of.clear()
+	_avg_of.clear()

# main.gd, dans _build_house()
 	(room as HouseRoom).bake_gi(VoxelGI.SUBDIV_128)
+	HouseRoom.clear_bake_cache()
```

### A2 — Les historiques de diagnostic grossissent en jeu

**Mineure · certitude élevée.** `journal.append(e)`, `caption_log.append(...)` et `subtitle_log.append(...)` tournent aussi en production. Au point C3, chaque répétition du modem ajoute au moins les événements `son` et `modem` au journal. Les entrées de pièce et les indices l’alimentent également. Le coût est faible par événement et s’accumule jusqu’au changement de scène. [haunt.gd:391](../../../godot/scripts/haunt.gd:391) · [hud.gd:1442](../../../godot/scripts/hud.gd:1442) · [room.gd:3173](../../../godot/scripts/room.gd:3173)

Encadrer les `append` de `caption_log`, `subtitle_log` et `times_lines` par `if Game.autotest:`. Dans `Haunt.log()`, garder les 256 derniers événements en production. L’émission de `logged` et l’écriture de `journal.txt` restent sur leur chemin actuel.

```gdscript
journal.append(e)
if not Game.autotest and journal.size() > 256:
	journal.pop_front()
```

### A3 — Lecture GPU récurrente pour l’éclairage des mains

**Majeure · certitude élevée sur l’activité, faible sur l’attribution de la fuite.** `_balance()` appelle `_balance_request()` toutes les dix images en régime normal. Chaque requête peut effectuer jusqu’à 32 `texture_copy()`, puis un `texture_get_data_async()`. Le code réutilise un atlas de 64 × 32 pixels, limite les requêtes à une en vol et libère le RID dans `_exit_tree()`. À 60 i/s, la charge utile normale est de 48 à 96 Kio/s pour des pixels de 4 à 8 octets. Le moteur recycle ses blocs de transfert et vide ses requêtes après traitement. Le code lu ne permet donc pas d’attribuer les 5–8 Mo/s à un atlas ou à un tableau d’images retenu par le jeu. [viewmodel.gd:101](../../../godot/scripts/viewmodel.gd:101) · [viewmodel.gd:1049](../../../godot/scripts/viewmodel.gd:1049) · [viewmodel.gd:1191](../../../godot/scripts/viewmodel.gd:1191) · [Recyclage des blocs dans Godot 4.7.2](https://github.com/godotengine/godot/blob/4.7.2-stable/servers/rendering/rendering_device.cpp#L848-L898) · [Traitement des lectures asynchrones](https://github.com/godotengine/godot/blob/4.7.2-stable/servers/rendering/rendering_device.cpp#L7445-L7491)

Ajouter un interrupteur au chemin de lecture. Ce contournement le désactive par défaut et permet de le réactiver avec `-- --tune=mains_readback:1`. Remettre `_fast` à zéro évite que les mains restent indéfiniment en réglage instantané lorsque les lectures sont coupées. Le rendu des mains garde son éclairage de base et perd l’ajustement mesuré sur l’image.

```diff
 func _balance(delta: float, frozen: bool) -> void:
-	if not balance_on:
+	if not balance_on or Main.tune("mains_readback", 0.0) < 0.5:
 		_bal_result = []
+		_fast = 0.0
 		return
```

Pour attribuer la pente, comparer deux lancements à 1440p Ultra dans la même pièce, mains visibles et cadence fixée à 60 i/s, avec seulement `mains_readback` qui change. Relever séparément la mémoire du processus, `MEMORY_STATIC`, `RENDER_VIDEO_MEM_USED` et `OBJECT_COUNT`. Commencer après la capture des sondes et le chargement des détails. Si la pente existe déjà au titre, elle existe en dehors de ce chemin. Les lectures `get_image()` examinées dans le flux, l’impression et la cuisson sont ponctuelles. Le miroir, la console et le CRT affichent directement une `ViewportTexture`. [feed_cam.gd:232](../../../godot/scripts/devices/feed_cam.gd:232) · [smart_mirror.gd:165](../../../godot/scripts/devices/smart_mirror.gd:165) · [printer.gd:113](../../../godot/scripts/devices/printer.gd:113)

## B. Bugs de jeu, d’interface et d’accessibilité

### B1 — Le terminal bloque à la manette seule

**Critique pour ce mode de jeu · certitude élevée.** `Main` transmet seulement les `InputEventKey` au terminal. `pick()` choisit à l’expiration si personne ne répond, tandis que `ask()` boucle sur `while not _ask.done and not aborted`. En partie normale, seule la touche Entrée termine la saisie. « Prononcer le mot » et la saisie du prochain joueur peuvent donc immobiliser la partie. [main.gd:786](../../../godot/scripts/main.gd:786) · [terminal.gd:751](../../../godot/scripts/terminal.gd:751) · [terminal.gd:813](../../../godot/scripts/terminal.gd:813) · [seance1.gd:298](../../../godot/scripts/seance1.gd:298)

Router les boutons dans le même bloc que le clavier. Imprimer `A / X / Y` avec les options correspondantes et proposer une validation de la valeur par défaut pour les saisies. Ce correctif débloque les séances. La saisie du mot exact à la manette nécessite ensuite un clavier à l’écran branché sur `_ask.buf`.

```gdscript
# terminal.gd, appelé par Main dans la même phase que key_input().
func pad_input(e: InputEventJoypadButton) -> bool:
	if not e.pressed:
		return false
	if _waiting_any and e.button_index == JOY_BUTTON_A:
		_any_key = true
		return true
	if not _choice.is_empty():
		var i := [JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_Y].find(e.button_index)
		if i >= 0 and i < int(_choice.n):
			_choice.picked = i
			return true
	if not _ask.is_empty() and e.button_index == JOY_BUTTON_A:
		if not _ask.locked:
			_ask.done = true
		return true
	return false
```

### B2 — Des événements avancent pendant la pause

**Majeure · certitude élevée.** `create_timer(e[1])` dans l’orage et `create_timer(0.16)` pour le claquement de porte héritent de `process_always = true`. Un éclair déjà lancé peut changer de palier et son tonnerre être déclenché sous le menu. Le claquement peut aussi ajouter une secousse pendant la pause, ressentie à la reprise. La minuterie de nettoyage du grésillement CRT continue également. [outside.gd:927](../../../godot/scripts/outside.gd:927) · [door.gd:880](../../../godot/scripts/door.gd:880) · [terminal.gd:503](../../../godot/scripts/terminal.gd:503) · [Valeurs par défaut de `create_timer` dans Godot 4.7.2](https://github.com/godotengine/godot/blob/4.7.2-stable/scene/main/scene_tree.cpp#L1779)

Passer explicitement `false` aux minuteries de simulation concernées.

```gdscript
# outside.gd, dans strike() puis _sputter()
await get_tree().create_timer(e[1], false).timeout
await get_tree().create_timer(delay, false).timeout
await get_tree().create_timer(rng.randf_range(0.03, 0.09), false).timeout
await get_tree().create_timer(rng.randf_range(0.03, 0.12), false).timeout

# door.gd, dans close() puis slam(), conserver leurs callbacks
get_tree().create_timer(seconds * 0.9, false)
get_tree().create_timer(0.16, false)
get_tree().create_timer(SLAM_SEC, false)

# terminal.gd, dans glitch(), conserver le callback de nettoyage
get_tree().create_timer(0.12 + amount * 0.3, false)
```

### B3 — L’inventaire laisse le jeu tourner

**Moyenne · certitude élevée.** `toggle_inventory()` inverse `inv_open` et actualise l’affichage. Le joueur peut encore marcher et les événements avancent, alors que le GDD prévoit la pause à l’ouverture de l’inventaire. [hud.gd:1309](../../../godot/scripts/hud.gd:1309) · [player.gd:213](../../../godot/scripts/player.gd:213) · [GDD:567](../../../docs/GDD.md:567)

Réutiliser la pause de l’arbre et la suspension audio du menu. Afficher l’inventaire directement à `modulate.a = 1.0` à l’ouverture, puisque son tween serait suspendu. À l’ouverture, masquer aussi l’invite directement. Traiter la fermeture dans `Menu`, qui reste actif en pause.

```gdscript
# À la fin de Hud.toggle_inventory(), après la mise à jour de l'affichage.
get_tree().paused = inv_open
(get_parent() as Main).menu._pause_sounds(inv_open)

# Dans Menu. Le HUD traite l'ouverture en jeu.
func _input(event: InputEvent) -> void:
	var m := get_parent() as Main
	if m and m.hud and m.hud.inv_open and get_tree().paused \
			and (event.is_action_pressed("inventory") or event.is_action_pressed("pause")):
		m.hud.toggle_inventory()
		get_viewport().set_input_as_handled()
```

### B4 — « Éclairs adoucis » couvre seulement une partie des effets

**Majeure · certitude élevée.** L’orage a un profil adouci. `SmartBulb.flicker()` continue toutefois à alterner extinction et surintensité par paliers de `0.035` à `0.14` s. Le plafonnier suit une boucle de 14 paliers puis passe à `6.0`. Le CRT ajoute sa modulation `sin(TIME * 60.0)`, soit environ 9,55 cycles par seconde avant échantillonnage par les images. Ces chemins ignorent le réglage alors que le GDD exige une limite de 3 Hz pour les stroboscopes. [smart_bulb.gd:122](../../../godot/scripts/devices/smart_bulb.gd:122) · [room.gd:2720](../../../godot/scripts/room.gd:2720) · [crt_screen.gdshader:68](../../../godot/shaders/crt_screen.gdshader:68) · [GDD:592](../../../docs/GDD.md:592)

Pour les ampoules, utiliser une baisse unique avec retour progressif. Dans `Room._on_switch()`, `ceiling_flicker_on()` et `ceiling_burst()`, sauter les alternances et pics d’énergie en mode adouci, puis appliquer l’état final prévu. Pour le CRT, écrire l’uniforme depuis `Main._apply_video()`.

```gdscript
# SmartBulb.flicker(), après l'incrément de _flicker_id et avant la boucle.
if Game.soft_flashes:
	_flicker_k = 0.85
	_apply()
	await get_tree().create_timer(seconds, false).timeout
	if is_inside_tree() and my == _flicker_id:
		_flicker_k = 1.0
		_flickering = false
		_apply()
	return
```

```glsl
uniform bool soft_flashes = false;
// Remplacer le calcul de flicker dans fragment().
float flicker = soft_flashes ? 1.0 :
    0.96 + 0.04 * sin(TIME * 60.0) + (rnd(vec2(TIME)) - 0.5) * 0.03;
```

```gdscript
# Main._apply_video()
room.screen_mat.set_shader_parameter("soft_flashes", Game.soft_flashes)
```

### B5 — Les niveaux audio des sursauts réduits sont incohérents

**Moyenne · certitude élevée.** Le visage reste sur le CRT dans la branche réduite, puis `await ceiling_burst()` déclenche quand même `glass` à `+2 dB`. Au miroir, les pas passent de `−3 dB` à `−12 dB`, soit une baisse de 9 dB. La spécification demande une réduction de 12 dB. [room.gd:2799](../../../godot/scripts/room.gd:2799) · [room.gd:2813](../../../godot/scripts/room.gd:2813) · [smart_mirror.gd:728](../../../godot/scripts/devices/smart_mirror.gd:728) · [Spécification v0.3:91](../../../docs/v0.3.md:91)

```diff
# room.gd, ceiling_burst()
-	Sfx.play_at("glass", ceiling_light.global_position, 2.0)
-	Sfx.play_at("metal", ceiling_light.global_position, -8.0, 0.7)
+	Sfx.play_at("glass", ceiling_light.global_position, -10.0 if Game.reduced_scares else 2.0)
+	Sfx.play_at("metal", ceiling_light.global_position, -20.0 if Game.reduced_scares else -8.0, 0.7)

# smart_mirror.gd, _p4_timeline()
-				Sfx.play_at("wet_step", at + Vector3(0, 0.05, 0), -12.0 if Game.reduced_scares else -3.0, 1.0, 2.5)
+				Sfx.play_at("wet_step", at + Vector3(0, 0.05, 0), -15.0 if Game.reduced_scares else -3.0, 1.0, 2.5)
```

### B6 — Une écriture interrompue peut rendre l’unique sauvegarde inutilisable

**Majeure · certitude élevée.** Les deux écrivains ouvrent directement le fichier en `FileAccess.WRITE` et ignorent le résultat de `store_string()`. Le lecteur vérifie le dictionnaire extérieur puis convertit `pos` en `Array` et lit trois indices sans contrôle. Un JSON valide contenant `{"pos":[]}` fait donc échouer le chargement. Le bouton « Continuer » teste seulement l’existence du fichier. [game.gd:629](../../../godot/scripts/game.gd:629) · [game.gd:641](../../../godot/scripts/game.gd:641) · [main.gd:766](../../../godot/scripts/main.gd:766) · [menu.gd:502](../../../godot/scripts/menu.gd:502)

Faire passer les deux écritures par la fonction ci-dessous. Factoriser le lecteur en `_read_checkpoint(path)` et valider `pos` avant conversion, ainsi que `items`, ses entrées, `flags` et `choices` avant `apply_checkpoint()`. Garder les valeurs par défaut des champs historiques facultatifs. `load_checkpoint()` essaie ensuite `.bak` si le fichier principal échoue. « Continuer » s’appuie sur ce résultat et `delete_save()` supprime les deux fichiers. Le secours est utile sur Windows, où `DirAccess.rename_absolute()` peut supprimer la destination avant le renommage. [Implémentation Windows de Godot 4.7.2](https://github.com/godotengine/godot/blob/4.7.2-stable/drivers/windows/dir_access_windows.cpp#L319-L326)

```gdscript
func write_checkpoint(data: Dictionary) -> bool:
	var path := save_path()
	var tmp := path + ".tmp"
	var body := JSON.stringify(data, "\t")
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	var ok := f.store_string(body)
	f.close()
	if not ok or FileAccess.get_file_as_string(tmp) != body:
		return false
	if not _read_checkpoint(path).is_empty():
		if DirAccess.copy_absolute(path, path + ".bak") != OK:
			return false
	return DirAccess.rename_absolute(tmp, path) == OK
```

### B7 — Le remappage peut laisser une action essentielle sans touche

**Moyenne · certitude élevée.** `assign()` transfère l’ancien emplacement, qui peut être vide, à l’action qui détenait la touche. Exemple avec les réglages d’origine. Effacer `E` d’« Agir », puis attribuer son clic gauche au deuxième emplacement vide de « Transcription ». « Agir » reçoit alors deux emplacements vides. Le menu affiche un avertissement et applique quand même le résultat, puis le sauvegarde au retour. [controles.gd:239](../../../godot/scripts/ui/controles.gd:239) · [options_panel.gd:555](../../../godot/scripts/ui/options_panel.gd:555) · [menu.gd:422](../../../godot/scripts/menu.gd:422)

Valider l’échange complet avant de le publier. Dans `sanitize()`, garder les valeurs par défaut quand les deux emplacements d’une action essentielle sont déjà vides dans un ancien fichier.

```gdscript
# options_panel.gd, dans _end_capture(), remplace l'appel direct à assign().
var proposed := Game.bindings.duplicate(true)
var swapped := Controles.assign(proposed, id, r.slot_i, str(slot))
for action in ["interact", "move_forward", "move_back", "move_left", "move_right"]:
	if proposed[action] == ["", ""]:
		notice.text = "Garde une touche pour « %s »." % Controles.label_of(action)
		r.queue_redraw()
		return
Game.bindings = proposed
```

### B8 — La marche à la manette perd son amplitude analogique

**Moyenne · certitude élevée.** `Input.get_vector()` fournit une direction dont la longueur représente la déflexion après la zone morte. Le `.normalized()` suivant transforme chaque valeur non nulle en déplacement à pleine vitesse. La zone morte réglable du stick droit est bien appliquée dans `Manette.shape()`. [player.gd:213](../../../godot/scripts/player.gd:213) · [manette.gd:60](../../../godot/scripts/ui/manette.gd:60)

```diff
-	var dir := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
+	var dir := transform.basis * Vector3(input.x, 0, input.y)
```

### B9 — Les sous-titres rétro ignorent deux options d’accessibilité

**Moyenne · certitude élevée.** En rétro, le code fixe les polices à `FONT`, désactive les fonds avec `net and Game.subtitle_bg` puis les masque dans `_process()`. Les options restent visibles et modifiables dans le menu, avec aucun effet sur la taille rétro ou sur ses cartouches. [hud.gd:313](../../../godot/scripts/hud.gd:313) · [hud.gd:350](../../../godot/scripts/hud.gd:350) · [hud.gd:1409](../../../godot/scripts/hud.gd:1409) · [options_panel.gd:388](../../../godot/scripts/ui/options_panel.gd:388)

Dans les branches rétro, utiliser la taille ci-dessous pour les trois textes et leurs hauteurs de ligne. Pour chaque `CaptionBg`, choisir la même police que son texte cible et appliquer `Game.subtitle_bg` directement. Appeler les trois `refresh()` dans les deux styles, comme ci-dessous. `CaptionBg.refresh()` gère déjà le masquage lorsque le réglage est coupé.

```gdscript
var retro_fs := roundi(FONT * 1.25) if big else FONT
# Exemple pour le dialogue. Appliquer aussi à hint_lbl et snd_lbl.
sub_lbl.add_theme_font_size_override("normal_font_size", retro_fs)
sub_lbl.add_theme_font_size_override("bold_font_size", retro_fs)
_lh_sub = UiStyle.pixel().get_height(retro_fs)
sub_bg.font = UiStyle.pixel()
sub_bg.font_size = retro_fs
sub_bg.enabled = Game.subtitle_bg

# Hud._process()
sub_bg.refresh()
snd_bg.refresh()
hint_bg.refresh()
```

### B10 — La reconstruction remet l’aberration chromatique rétro

**Moyenne · certitude élevée en rétro.** `_apply_video()` réécrit `aberration` à `0.0011` en rétro. Le réglage enregistré est appliqué par `Game._apply_aberration()` sur un autre chemin. Au retour au titre ou à la reprise via un rechargement, `Main._ready()` rappelle `_apply_quality()` directement. Le rendu de base peut ainsi reprendre avec l’aberration alors que la case est décochée. [main.gd:57](../../../godot/scripts/main.gd:57) · [main.gd:318](../../../godot/scripts/main.gd:318) · [game.gd:403](../../../godot/scripts/game.gd:403)

```diff
 func _apply_quality() -> void:
 	Qualite.apply(self)
 	_apply_video()
+	Game._apply_aberration()
 	_update_reflections()
```

### B11 — Un fondu musical en retard peut arrêter la piste courante

**Moyenne · certitude élevée.** `music()` programme `tw.tween_callback(old.stop)` sans conserver le tween. « Changer d’avis » en séance 2 offre un cas concret. Le premier choix lance le fondu de `music_tension` sur trois secondes. Le second peut relancer cette piste seulement 0,5 s plus tard. L’ancien callback peut alors arrêter la lecture en cours. [sfx.gd:635](../../../godot/scripts/sfx.gd:635) · [terminal.gd:697](../../../godot/scripts/terminal.gd:697) · [terminal.gd:741](../../../godot/scripts/terminal.gd:741) · [seance2.gd:224](../../../godot/scripts/seance2.gd:224)

Utiliser cette fonction pour les trois fondus de `music()`. Passer `stop_after = true` uniquement pour la piste sortante. Appeler le fondu entrant après `cur.play()`.

```gdscript
var _music_fades := {}

func _music_fade(track: String, db: float, seconds: float, stop_after := false) -> void:
	var previous := _music_fades.get(track) as Tween
	if previous and previous.is_valid():
		previous.kill()
	var p: AudioStreamPlayer = _music[track]
	var tw := create_tween()
	_music_fades[track] = tw
	tw.tween_property(p, "volume_db", db, seconds)
	if stop_after:
		tw.tween_callback(p.stop)
```

## C. Performances et banc d’essai

### C1 — Le verdict du banc exclut un coût de jeu et masque les images lentes

**Majeure · certitude élevée.** `Main` affecte `"title"` avant de lancer le banc. `Banc.run()` cache le menu sans modifier cette phase. `Viewmodel.wanted()` exige `"room"` hors autotest. Les mains, leur second spot et leur mesure de luminance sont donc absents. Le banc annonce ensuite « 60 i/s tenus partout » à partir du seul minimum des **moyennes** par vue. Il calcule déjà le 1 % bas, mais ce chiffre ne participe pas au verdict. Ses mesures de quatre secondes et ses maximums RAM/VRAM par vue documentent un passage court. [main.gd:74](../../../godot/scripts/main.gd:74) · [viewmodel.gd:768](../../../godot/scripts/viewmodel.gd:768) · [banc.gd:157](../../../godot/scripts/banc.gd:157) · [banc.gd:265](../../../godot/scripts/banc.gd:265)

```diff
# Banc.run(), avant la chauffe de la première vue
 	main.menu.hide_all()
+	Game.phase = "room"

# Banc._write(), boucle de verdict
-			if float(r.fps) < worst:
-				worst = float(r.fps)
+			if float(r.fps_1pc) < worst:
+				worst = float(r.fps_1pc)
```

Renommer le libellé du verdict en « pire 1 % bas ». Pour la cible d’une heure, ajouter une passe distincte à qualité fixe avec une ligne mémoire toutes les secondes et sans conserver les temps de toutes les images. Le diagnostic A3 doit utiliser cette passe à cadence fixée, puis le banc court peut garder sa mesure de débit maximal.

### C2 — Ultra superpose plusieurs coûts GPU permanents

**Majeure · certitude élevée sur le chemin, impact RTX 3070 à mesurer.** En 1440p, `fsr2_scale()` garde une échelle de `1.0`. Ultra ajoute un SSR à 96 pas en pleine résolution, le SSAO Ultra pleine résolution, le SSIL, la VoxelGI haute qualité et une grille de brouillard `128 × 128` pour les paramètres de taille et de profondeur. L’atlas d’ombres passe de 4096 à 8192, soit quatre fois plus de texels. Avec les mains et le brouillard, `fog_light.shadow_enabled = light.shadow_enabled` ajoute un second spot mobile ombré. Les sondes de pièce utilisent `UPDATE_ONCE`. Leur atlas de 16 emplacements en réserve deux fois plus que les huit pièces actuellement construites. [qualite.gd:48](../../../godot/scripts/qualite.gd:48) · [qualite.gd:170](../../../godot/scripts/qualite.gd:170) · [qualite.gd:277](../../../godot/scripts/qualite.gd:277) · [viewmodel.gd:1025](../../../godot/scripts/viewmodel.gd:1025) · [house_room.gd:208](../../../godot/scripts/house_room.gd:208) · [project.godot:48](../../../godot/project.godot:48)

Premier profil à comparer dans le banc corrigé. Faire varier les trois postes séparément pour mesurer leur coût et contrôler l’image.

```diff
# qualite.gd
-const ATLAS := [4096, 2048, 4096, 8192]
+const ATLAS := [4096, 2048, 4096, 4096]
-		RenderingServer.environment_set_ssr_half_size(q != ULTRA)
+		RenderingServer.environment_set_ssr_half_size(true)

# viewmodel.gd, _update_fog()
-	var on := want and env != null and env.volumetric_fog_enabled and _fog_rest > 0.0
+	var on := want and env != null and env.volumetric_fog_enabled and _fog_rest > 0.0 \
+		and Main.tune("spot_brouillard_separe", 0.0) > 0.5
```

Avec le spot séparé coupé, la fin de `_update_fog()` rend son énergie de brouillard à la lampe principale. Le cône volumétrique repart alors de la lampe principale. Pour cette tranche de huit pièces, `reflections/reflection_atlas/reflection_count=8` permet aussi de limiter la réservation du projet.

### C3 — Les rayons de la lampe allouent leurs paramètres à chaque appel

**Moyenne · certitude élevée sur le travail, coût à mesurer.** `_flash_near_target()` lance un rayon central et huit rayons de couronne à chaque pas physique en rendu net. Les mains ajoutent des rayons de dégagement, de visée, de rebond et jusqu’à six tests d’occlusion pour leurs lumières de remplacement par image. Chaque `_ray_hits()` recrée les paramètres et le tableau d’exclusion. [player.gd:280](../../../godot/scripts/player.gd:280) · [viewmodel.gd:397](../../../godot/scripts/viewmodel.gd:397) · [viewmodel.gd:435](../../../godot/scripts/viewmodel.gd:435) · [viewmodel.gd:944](../../../godot/scripts/viewmodel.gd:944)

Garder une requête par instance de `Player` et de `Viewmodel`. Fixer `exclude` une fois dans `_ready()` ou `setup()`, puis modifier les champs avant chaque requête synchrone. Le masque central de `Player` garde `LAYER_WORLD | LAYER_INTERACT`, les rayons de couronne gardent `LAYER_WORLD`.

```gdscript
var _lamp_ray := PhysicsRayQueryParameters3D.new()

func _lamp_hit(space: PhysicsDirectSpaceState3D, origin: Vector3,
		target: Vector3, mask: int) -> Dictionary:
	_lamp_ray.from = origin
	_lamp_ray.to = target
	_lamp_ray.collision_mask = mask
	return space.intersect_ray(_lamp_ray)

# Dans Player._ready()
_lamp_ray.exclude = [get_rid()]
```

### C4 — Le CRT force le rendu d’un viewport même hors champ

**Moyenne · certitude élevée sur la cadence, coût à mesurer.** Le terminal utilise un `SubViewport` de 640 × 480 en `UPDATE_ALWAYS`. Il continue de produire sa texture quand le joueur explore un autre secteur et pendant la pause. Les dalles des appareils emploient déjà `UPDATE_WHEN_VISIBLE`. [room.gd:1765](../../../godot/scripts/room.gd:1765) · [device.gd:32](../../../godot/scripts/device.gd:32)

```diff
 	var vp := SubViewport.new()
 	vp.size = Vector2i(640, 480)
-	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
+	vp.disable_3d = true
+	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if Game.autotest \
+		else SubViewport.UPDATE_WHEN_VISIBLE
```

La cadence forcée reste disponible pour les captures d’autotest. En partie, le terminal continue son scénario et met sa texture à jour lorsqu’elle est utilisée.