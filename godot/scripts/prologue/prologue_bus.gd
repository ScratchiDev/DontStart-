extends Node3D

signal prologue_fini(resultats: Dictionary)

const Bus = preload("res://scripts/prologue/bus.gd")
const Rue = preload("res://scripts/prologue/rue.gd")
const Interface = preload("res://scripts/prologue/interface.gd")
const Sons = preload("res://scripts/prologue/sons.gd")
const Volumes = preload("res://scripts/prologue/volumes.gd")

enum Plan {
	FLAQUE, VILLE, ENTREE, TITRE, CHOIX, CAPUCHE, DEUX, HALLE, MAMAN, SOMMEIL,
	CERAF, ROUTE, PIETON, COUPURE, RETOUR, TILLEULS, DEPART, HAIE, PERRON,
	SEUIL, SOIR, PANIER, NUIT, FIN,
}

# Les attentes sans durée appartiennent au joueur : menu, choix du héros, marche et porte.
const DUREES := [
	7.0, 12.0, 11.0, 0.0, 0.0, 5.0, 50.0, 42.0, 47.0, 42.0,
	52.0, 33.0, 24.0, 1.0, 35.0, 0.0, 20.0, 0.0, 0.0,
	16.0, 23.0, 12.0, 10.0, 0.0,
]
const HEROS := ["Alexandre", "Aurèlia"]
const MESSAGE_MAMAN := "mon cœur tu le laisses débranché il est cassé de toute façon promis"
const AIDE_PASSER := "Tab  ·  Continuer    /    Échap  ·  Pause"
const PORTEE_PORTE := 1.65
const VITESSE := 1.85

var plan := -1
var temps := 0.0
var age := 0.0
var t_reponse := 0.0
var repere_promesse := false
var survol := 0
var depuis_survol := 0.0
var hero := 0
var aine := 1
var pause := false
var camera_active := false
var video_auto := false
var check_entendu := false
var pas_mamie_entendu := false
var pas_papi_entendu := false
var serrure_entendue := false
var panier_entendu := false
var compteur_pas := 0.0
var age_camera := -1.0
var age_volets := -1.0
var bus_depart_z := 0.0
var corps := Vector3.ZERO
var lacet := 0.0
var tangage := 0.0
var origine := Vector3.ZERO
var cible := Vector3.FORWARD
var resultats := {
	"personnage": "Alexandre", "aine": "Aurèlia", "promesse": "non_repondue",
	"delai_promesse_s": null, "passagers": [], "prologue_passe": false,
	"plans_passes": [],
}
var rue := Rue.new()
var bus := Bus.new()
var ui := Interface.new()
var son := Sons.new()
var cam := Camera3D.new()
var accessoire: Node3D
var poing: Node3D
var tissu: MeshInstance3D
var moteur_repris := false
var preuve_panne := 0.0
var banc: Node


func _ready() -> void:
	var soft := Qualite.soft()
	add_child(rue)
	rue.construire(soft)
	add_child(bus)
	bus.construire(soft)
	add_child(cam)
	cam.current = true
	cam.near = 0.045
	cam.far = 112.0
	add_child(ui)
	ui.construire()
	add_child(son)
	son.construire()
	_construire_accessoires()
	_construire_menus()
	Game.settings_changed.connect(_reglages)
	_reglages()
	_entrer(Plan.FLAQUE)
	var chemin := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--prologue-captures="):
			chemin = argument.trim_prefix("--prologue-captures=")
	video_auto = not chemin.is_empty()
	if get_parent() == get_tree().root and (video_auto or OS.get_cmdline_user_args().has("--prologue-auto")):
		son.effets_actifs = false
		banc = load("res://scripts/prologue/autotest.gd").new()
		add_child(banc)
		banc.lancer(self, chemin)


func _reglages() -> void:
	cam.fov = Game.fov
	ui.style_menu()
	if Qualite.soft():
		var viewport := get_viewport()
		viewport.positional_shadow_atlas_size = 1024
		viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		viewport.use_debanding = false


func _construire_accessoires() -> void:
	var v := Volumes.new()
	accessoire = v.groupe(cam, Vector3(0.335, -0.34, -0.68))
	accessoire.rotation = Vector3(-0.38, -0.17, -0.23)
	v.boite(accessoire, Vector3.ZERO, Vector3(0.17, 0.275, 0.023), v.mat("252d32"))
	v.boite(accessoire, Vector3(0, 0.008, 0.013), Vector3(0.153, 0.239, 0.006),
		v.mat("506c78", 0.6, 0.5))
	v.texte(accessoire, Vector3(0, 0.063, 0.018), "Messages", 0.025, "d3e2e9")
	poing = v.groupe(cam, Vector3(0.29, -0.29, -0.62))
	tissu = v.boite(poing, Vector3(0, -0.15, 0.083), Vector3(0.114, 0.27, 0.11), bus.mats.gris)
	v.boule(poing, Vector3(0, 0, 0), Vector3(0.107, 0.104, 0.105), bus.mats.gant)
	for maillage in [accessoire, poing]:
		for enfant in maillage.get_children():
			if enfant is MeshInstance3D:
				enfant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		maillage.hide()


func _construire_menus() -> void:
	ui.entree_menu("Continuer", _continuer_titre)
	ui.entree_menu("Nouvelle partie", nouvelle_partie)
	ui.entree_menu("Options", _options)
	ui.entree_menu("Quitter", quitter.bind(0))
	for i in range(HEROS.size()):
		var bouton := ui.bouton(ui.rangee_choix, HEROS[i], choisir.bind(i))
		bouton.mouse_entered.connect(_survoler.bind(i))
		bouton.focus_entered.connect(_survoler.bind(i))
	ui.options.back_requested.connect(_fermer_options)
	var colonne := VBoxContainer.new()
	ui.pause.add_child(colonne)
	ui.bouton(colonne, "Reprendre", _basculer_pause)
	ui.bouton(colonne, "Continuer · passer le plan", passer_plan)
	ui.bouton(colonne, "Passer le prologue", passer_prologue)


func _options() -> void:
	ui.menu.hide()
	ui.ecran_options.show()
	ui.options._update_quality()
	ui.options._refresh_bindings()
	ui.options.show_tab(ui.options.tab)


func _fermer_options() -> void:
	Game.save_settings()
	ui.ecran_options.hide()
	ui.menu.show()
	ui.lignes_menu.get_child(4).grab_focus()


func _continuer_titre() -> void:
	if Game.has_save():
		Engine.set_meta(Main.CONTINUE_META, true)
		var erreur := get_tree().change_scene_to_file("res://scenes/main.tscn")
		if erreur == OK:
			return
		Engine.remove_meta(Main.CONTINUE_META)
	passer_prologue()


func nouvelle_partie() -> void:
	if plan != Plan.TITRE:
		return
	son.bip("carillon")
	_entrer(Plan.CHOIX)


func _survoler(i: int) -> void:
	if i != survol:
		bus.manches[survol].rotation = Vector3.ZERO
		survol = i
		depuis_survol = 0.0


func choisir(i: int) -> void:
	if plan != Plan.CHOIX:
		return
	hero = i
	aine = 1 - i
	resultats.personnage = HEROS[hero]
	resultats.aine = HEROS[aine]
	tissu.material_override = bus.mats.gris if i == 0 else bus.mats.prune
	_entrer(Plan.CAPUCHE)


func repondre(reponse: String) -> void:
	if plan != Plan.MAMAN or not repere_promesse or resultats.promesse != "non_repondue":
		return
	if reponse not in ["promis", "refus"]:
		return
	resultats.promesse = reponse
	resultats.delai_promesse_s = snappedf(t_reponse, 0.1)
	ui.effacer_reponses()
	ui.message("Maman", "promis" if reponse == "promis" else "je préfère rien promettre")
	_actualiser_souris()
	son.bip("telephone")


func _basculer_pause() -> void:
	pause = not pause
	ui.pause.visible = pause
	if pause:
		ui.pause.get_child(0).get_child(0).grab_focus()
	_actualiser_souris()


func passer_plan() -> void:
	if plan == Plan.FIN:
		return
	if pause:
		_basculer_pause()
	if plan in [Plan.FLAQUE, Plan.VILLE, Plan.ENTREE, Plan.TITRE]:
		if plan != Plan.TITRE:
			resultats.plans_passes.append(Plan.keys()[plan])
			_entrer(Plan.TITRE)
		return
	resultats.plans_passes.append(Plan.keys()[plan])
	match plan:
		Plan.CHOIX:
			choisir(survol)
		Plan.MAMAN:
			# Une avance sans réponse représente une promesse laissée sans réponse.
			_entrer(Plan.SOMMEIL)
		Plan.TILLEULS:
			_sortir()
		Plan.HAIE:
			_suivi_camera()
			_baisser_volets()
			rue.volets_bas(1.0)
			corps = Rue.PORTE + Vector3(0, 0, 1.18)
			_entrer(Plan.PERRON)
		Plan.PERRON:
			_reconnaitre()
			_entrer(Plan.SEUIL)
		_:
			_animer(DUREES[plan])
			_entrer(plan + 1)


func passer_prologue() -> void:
	if plan == Plan.FIN:
		return
	pause = false
	ui.pause.hide()
	resultats.prologue_passe = true
	_entrer(Plan.FIN)


func _actualiser_souris() -> void:
	var reponse: bool = plan == Plan.MAMAN and repere_promesse and resultats.promesse == "non_repondue"
	var capturer := camera_active and not pause and not reponse
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if capturer and not video_auto else Input.MOUSE_MODE_VISIBLE


func _input(event: InputEvent) -> void:
	if ui.ecran_options.visible or banc != null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if plan == Plan.FIN:
				quitter(0)
			elif plan not in [Plan.TITRE, Plan.CHOIX]:
				_basculer_pause()
				get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_TAB and not pause:
			passer_plan()
			get_viewport().set_input_as_handled()
			return


func _unhandled_input(event: InputEvent) -> void:
	if ui.ecran_options.visible:
		if event.is_action_pressed("ui_cancel"):
			_fermer_options()
			get_viewport().set_input_as_handled()
		return
	if pause or not camera_active or banc != null:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		lacet = wrapf(lacet - event.relative.x * Game.mouse_sensitivity, -PI, PI)
		tangage = clampf(tangage - event.relative.y * Game.mouse_sensitivity, -1.05, 1.05)
	if event.is_action_pressed("interact"):
		interagir()
	elif event.is_action_pressed("ui_cancel") and event is InputEventJoypadButton:
		_basculer_pause()


func _process(delta: float) -> void:
	if banc != null:
		return
	var mouvement := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	avancer(delta, mouvement)


func avancer(delta: float, mouvement := Vector2.ZERO) -> void:
	if pause or plan == Plan.FIN:
		return
	age += delta
	var duree: float = DUREES[plan]
	var suivant := temps + delta
	var attente_reponse: bool = plan == Plan.MAMAN and repere_promesse and resultats.promesse == "non_repondue"
	if attente_reponse:
		t_reponse += delta
		suivant = minf(suivant, duree - 8.0)
	if plan == Plan.CHOIX:
		depuis_survol += delta
	if plan == Plan.COUPURE:
		preuve_panne += maxf(0.0, minf(suivant, duree) - temps)
	temps = suivant
	_animer(temps)
	if plan in [Plan.TILLEULS, Plan.DEPART, Plan.HAIE, Plan.PERRON]:
		_deplacer(mouvement, delta)
	_pose_camera()
	if duree > 0.0 and temps >= duree:
		_entrer(plan + 1)


func _entrer(prochain: int) -> void:
	if prochain == Plan.FLAQUE or plan == Plan.FLAQUE:
		var ouverture := prochain == Plan.FLAQUE
		rue.flaque(ouverture)
		bus.cadrage_flaque(ouverture)
	plan = prochain
	temps = 0.0
	# Chaque plan présente son interface et son point de départ, y compris après un saut.
	ui.menu.hide()
	ui.choix.hide()
	ui.mobile.hide()
	ui.effacer_reponses()
	ui.carte.text = ""
	ui.note.text = ""
	ui.aide.text = AIDE_PASSER if plan < Plan.FIN and plan != Plan.TITRE else ""
	ui.noir(0.0)
	ui.pluie.set_shader_parameter("intensite", 0.0)
	accessoire.hide()
	poing.hide()
	bus.cadrage_masque(aine, plan == Plan.DEUX)
	camera_active = plan in [Plan.DEUX, Plan.HALLE, Plan.MAMAN, Plan.CERAF, Plan.ROUTE,
		Plan.PIETON, Plan.COUPURE, Plan.RETOUR, Plan.TILLEULS, Plan.DEPART, Plan.HAIE, Plan.PERRON]
	ui.repere.visible = plan in [Plan.TILLEULS, Plan.HAIE, Plan.PERRON]
	match plan:
		Plan.FLAQUE:
			rue.secteur("ville")
			son.ambiance(true, true)
		Plan.TITRE:
			rue.secteur("ville")
			son.ambiance(false, true, true)
			ui.menu.show()
			ui.lignes_menu.get_child(3).grab_focus()
		Plan.CHOIX:
			ui.choix.show()
			ui.rangee_choix.get_child(survol).grab_focus()
			depuis_survol = 0.0
		Plan.CAPUCHE:
			bus.spot_choix.hide()
			bus.manches[survol].rotation = Vector3.ZERO
			bus.arret.text = "ARRÊT DEMANDÉ"
		Plan.DEUX:
			son.ambiance(false, true)
			_pov(_siege(), Vector3(-_siege().x, 1.68, Bus.Z_SIEGE))
			_position_aine()
			_compter(2)
			bus.masques[aine].get_parent().show()
			bus.masques[aine].text = "SALUT\n%s" % _dino().to_upper()
			bus.masques[aine].pixel_size = 0.00102
			ui.message(HEROS[aine], "salut %s" % _dino())
			accessoire.show()
		Plan.HALLE:
			son.ambiance(false, false)
			bus.arret.text = "Place de la Halle"
			_position_aine()
			_pov(_siege(), Vector3(0, 1.72, 0.21))
			son.effet_3d("door_slide", bus.to_global(Bus.SEUIL), -7.0)
		Plan.MAMAN:
			_asseoir_seul()
			_compter(1)
			son.ambiance(false, true)
			_pov(_siege(), Vector3(0, 1.68, -3.6))
			accessoire.show()
			ui.message("Maman", MESSAGE_MAMAN)
			son.bip("telephone")
		Plan.SOMMEIL:
			_asseoir_seul()
			son.ambiance(false, true)
		Plan.CERAF:
			rue.secteur("ceraf")
			bus.ouvrir(1.0)
			bus.arret.text = "ZA DU CERAF"
			son.ambiance(false, false)
			son.effet_3d("door_slide", bus.to_global(Bus.SEUIL), -10.0)
			_pov(Vector3(0.03, 1.98, -1.16), Vector3(4.8, 1.28, -6.15))
		Plan.ROUTE:
			rue.secteur("campagne")
			bus.ouvrir(0.0)
			bus.arret.text = "Prochain arrêt  ·  Les Tilleuls"
			son.ambiance(false, true)
			_pov(_siege(), Vector3(0, 1.68, -4.0))
		Plan.PIETON:
			rue.rouler_campagne(DUREES[Plan.ROUTE] * 3.45)
			bus.diagnostic.show()
			bus.arret.text = "Arrêt de sécurité"
			son.ambiance(false, false)
			son.bip("carillon")
			_pov(Vector3(0.04, 1.96, 2.27), bus.diagnostic.position + Vector3(0, -0.12, 0))
		Plan.COUPURE:
			bus.courant(false)
			son.courant(false)
			ui.noir(0.92)
		Plan.RETOUR:
			_asseoir_seul()
			bus.courant(true)
			bus.diagnostic.hide()
			_compter(2, true)
			son.courant(true)
			moteur_repris = true
			_pov(Vector3(0.0, 2.03, 3.5), Vector3(0.16, 1.57, -4.2))
		Plan.TILLEULS:
			rue.rouler_campagne(0.0)
			rue.secteur("tilleuls")
			bus.arret.text = "Les Tilleuls  ·  19 h"
			bus.ouvrir(1.0)
			son.ambiance(false, false)
			son.effet_3d("door_slide", bus.to_global(Bus.SEUIL), -8.0)
			corps = Vector3(0.0, 0.495, -0.32)
			_pov(corps + Vector3.UP * 1.62, Vector3(1.1, 1.53, Bus.Z_PORTE))
			ui.note.text = "Descends aux Tilleuls."
			ui.aide.text = _aide_marche()
		Plan.DEPART:
			_compter(0)
			son.ambiance(true, true)
			son.effet_3d("door_slide", bus.to_global(Bus.SEUIL), -7.0)
			_pov(corps + Vector3.UP * 1.62, Vector3(0.45, 1.78, -12.0))
			ui.aide.text = _aide_marche()
		Plan.HAIE:
			bus.hide()
			bus.balayage.hide()
			son.courant(false)
			ui.note.text = "Longe la haie jusqu’à la maison."
			ui.aide.text = _aide_marche()
		Plan.PERRON:
			_pov(corps + Vector3.UP * 1.62, Rue.PORTE + Vector3(0.99, 1.48, 0.15))
			ui.aide.text = _aide_marche()
		Plan.SEUIL:
			rue.porte_maison.rotation.y = 0.0
			son.ambiance(true, false)
			son.courant(false)
			son.effet_3d("footstep_wood_001", Rue.PORTE + Vector3(0.6, 0, -1.7), -7.0)
		Plan.SOIR:
			rue.secteur("interieur")
			son.pluie.volume_db = -32.0
			son.toit.volume_db = -55.0
			son.bip("telephone")
			ui.message(HEROS[aine] + "  ·  20 h 56", "bien arrivé%s %s ?" % ["e" if hero == 1 else "", _dino()])
		Plan.PANIER:
			ui.carte.text = "21 h"
			ui.carte.modulate.a = 0.0
		Plan.NUIT:
			ui.carte.text = "3 h 12"
			ui.carte.modulate.a = 0.0
			ui.aide.text = ""
		Plan.FIN:
			ui.noir(1.0)
			ui.carte.text = "FIN DE LA MAQUETTE"
			ui.carte.modulate.a = 1.0
			son.tout_arreter()
			prologue_fini.emit(resultats.duplicate(true))
			if banc == null:
				ui.note.text = "Échap  ·  Quitter"
	if plan < Plan.FIN and plan != Plan.PANIER and plan != Plan.NUIT:
		ui.carte.modulate.a = 1.0
	_actualiser_souris()
	_animer(0.0)
	_pose_camera()


func _aide_marche() -> String:
	return "%s %s %s %s  ·  Marcher    /    %s" % [
		_touche("move_forward"), _touche("move_left"),
		_touche("move_back"), _touche("move_right"), AIDE_PASSER]


func _dino() -> String:
	return "le dino" if hero == 0 else "la dino"


func _siege() -> Vector3:
	return Vector3(Bus.X_SIEGE * (2.0 * hero - 1.0), 1.71, Bus.Z_SIEGE - 0.17)


func _position_aine() -> void:
	bus.silhouettes[hero].hide()
	var fratrie := bus.silhouettes[aine]
	fratrie.position = Vector3(-_siege().x, 0.98, Bus.Z_SIEGE)
	fratrie.rotation.y = 1.49 if hero == 0 else -1.49
	fratrie.show()


func _asseoir_seul() -> void:
	for silhouette in bus.silhouettes:
		silhouette.hide()
	bus.ouvrir(0.0)


func _compter(nombre: int, inexact := false) -> void:
	bus.passagers(nombre, inexact)
	var compteurs: Array = resultats.passagers
	if compteurs.is_empty() or compteurs.back() != nombre:
		compteurs.append(nombre)


func _pov(p: Vector3, vise: Vector3) -> void:
	origine = p
	cible = vise
	lacet = 0.0
	tangage = 0.0


func _cadrer(p: Vector3, vise: Vector3) -> void:
	origine = p
	cible = vise


func _pose_camera() -> void:
	cam.position = origine
	var vise := Basis(Vector3.UP, lacet) * (cible - origine).normalized()
	var droite := vise.cross(Vector3.UP).normalized()
	if not droite.is_zero_approx():
		vise = Basis(droite, tangage) * vise
	if not vise.is_zero_approx():
		cam.look_at_from_position(origine, origine + vise)
	if plan == Plan.FLAQUE:
		rue.actualiser_reflet(cam)


func _animer(t: float) -> void:
	var f := clampf(t / maxf(DUREES[plan], 0.01), 0.0, 1.0)
	if plan in [Plan.FLAQUE, Plan.VILLE, Plan.ENTREE, Plan.TITRE, Plan.CHOIX, Plan.CAPUCHE,
			Plan.DEUX, Plan.MAMAN, Plan.SOMMEIL, Plan.ROUTE, Plan.DEPART]:
		bus.roulant(age)
	match plan:
		Plan.FLAQUE:
			ui.pluie.set_shader_parameter("intensite", 0.85)
			ui.noir(1.0 - smoothstep(0.9, 2.8, t))
			_cadrer(Vector3(-2.74, 0.29, -6.09).lerp(Vector3(-2.82, 0.40, -6.44), f),
				Vector3(-3.15, 0.04, -8.52))
		Plan.VILLE:
			ui.pluie.set_shader_parameter("intensite", 0.8)
			ui.carte.text = "31 octobre 2040" if t > 0.8 and t < 6.0 else ""
			_cadrer(Vector3(-4.31, 1.28, 3.7).lerp(Vector3(-2.65, 1.8, -8.25), f),
				Vector3(-1.9, 1.58, -7.9).lerp(Vector3(0.1, 1.63, -4.77), f))
		Plan.ENTREE:
			var p := Vector3(-2.65, 1.8, -8.25).lerp(Vector3(0, 1.89, -4.32), smoothstep(0.0, 0.34, f))
			p = p.lerp(Vector3(0, 2.08, 2.75), smoothstep(0.23, 0.61, f))
			p = p.lerp(Vector3(0, 2.47, -3.62), smoothstep(0.72, 1.0, f))
			var vers_cabine := Vector3(0.6, -0.06, 0.8).normalized()
			var rotation_cabine := PI * smoothstep(0.43, 0.69, f)
			var vise := Basis(Vector3.UP, -rotation_cabine) * vers_cabine
			vise = vise.lerp(Vector3(0, -0.22, -1.0), smoothstep(0.66, 0.79, f))
			vise = vise.lerp(Vector3(0, 0.06, -1.0), smoothstep(0.83, 1.0, f))
			_cadrer(p, p + vise)
			ui.pluie.set_shader_parameter("intensite", 0.75 * (1.0 - smoothstep(0.22, 0.36, f)))
			ui.noir(smoothstep(0.92, 1.0, f))
		Plan.TITRE:
			rue.rouler(t * 1.75)
			ui.noir(1.0 - smoothstep(0.0, 0.9, t))
			_cadrer(Vector3(-0.36 + sin(t * 0.33) * 0.09, 1.97, 3.79), Vector3(0.15, 1.72, -2.95))
		Plan.CHOIX:
			rue.rouler(age * 1.75)
			bus.choix(survol, depuis_survol)
			var x := Bus.X_SIEGE * (2.0 * survol - 1.0)
			var poids := smoothstep(0.0, 0.9, depuis_survol)
			_cadrer(Vector3(lerpf(-0.38, -x * 0.24, poids), 2.03, 3.63),
				Vector3(x * 0.27 * poids, 1.55, 0.15))
		Plan.CAPUCHE:
			rue.rouler(age * 1.75)
			var p := Vector3(0, 2.03, 3.63).lerp(_siege() + Vector3(0, 0.05, 0.16), smoothstep(0.0, 1.0, f))
			_cadrer(p, _siege() + Vector3(0, 0.01, -0.28))
			ui.noir(smoothstep(0.73, 0.98, f))
		Plan.DEUX:
			rue.rouler(age * 1.75)
			accessoire.position.y = -0.34 + 0.005 * sin(t * 2.0)
			if t >= 17.0:
				ui.message(HEROS[hero], "tu mets vraiment ce masque toute la soirée ?")
				bus.masques[aine].text = "··  ··"
			if t >= 32.0:
				ui.message(HEROS[aine], "oui. tu me diras si clovis tient toujours debout")
				bus.masques[aine].text = "CLOVIS ?"
			if t >= 46.0:
				ui.mobile.hide()
		Plan.HALLE:
			_halle(t)
		Plan.MAMAN:
			rue.rouler(age * 1.75)
			if t >= 6.0 and not repere_promesse:
				repere_promesse = true
				ui.bouton(ui.commandes, "Promis", repondre.bind("promis")).grab_focus()
				ui.bouton(ui.commandes, "Ne pas promettre", repondre.bind("refus"))
				_actualiser_souris()
			if t >= 43.0:
				ui.mobile.hide()
				accessoire.hide()
		Plan.SOMMEIL:
			rue.rouler(age * 1.5)
			_cadrer(_siege(), Vector3(0, lerpf(1.69, -0.21, smoothstep(0.2, 0.8, f)), -1.75))
			ui.noir(smoothstep(0.52, 0.84, f))
		Plan.CERAF:
			ui.noir(1.0 - smoothstep(0.1, 3.3, t))
			ui.pluie.set_shader_parameter("intensite", 0.13)
			if t >= 12.0:
				bus.arret.text = "Borne d’arrêt  ·  Hors service"
			if t >= 43.0:
				bus.ouvrir(1.0 - smoothstep(44.0, 47.0, t))
		Plan.ROUTE:
			rue.rouler_campagne(t * 3.45)
		Plan.PIETON:
			bus.point_capteur(smoothstep(5.0, 21.0, t))
			if t >= 16.0:
				bus.arret.text = "Détection latérale  ·  Porte"
		Plan.RETOUR:
			ui.noir(0.1 * (1.0 - smoothstep(0.0, 1.0, t)))
			if t >= 21.0:
				bus.arret.text = "Prochain arrêt  ·  Les Tilleuls"
		Plan.TILLEULS:
			if corps.distance_to(Bus.SEUIL + Vector3(0, 0.45, 0)) <= PORTEE_PORTE:
				ui.note.text = "%s  ·  Descendre" % _touche("interact")
			else:
				ui.note.text = "Descends aux Tilleuls."
		Plan.DEPART:
			bus.ouvrir(1.0 - smoothstep(0.0, 2.3, t))
			bus.position.z = -46.0 * pow(smoothstep(1.6, 20.0, t), 1.45)
			bus_depart_z = bus.position.z
			bus.balayage.visible = t > 3.5 and t < 17.0
			bus.balayage.light_energy = 5.6 * (1.0 - smoothstep(12.0, 17.0, t))
			bus.extinction_progressive(t)
			ui.pluie.set_shader_parameter("intensite", 0.82)
		Plan.HAIE:
			_promener()
		Plan.PERRON:
			ui.pluie.set_shader_parameter("intensite", 0.68)
			if t >= 1.8:
				_reconnaitre()
			if t >= 4.5:
				ui.note.text = "%s  ·  Entrer" % _touche("interact")
				rue.porte_maison.rotation.y = 0.32 * smoothstep(4.5, 6.5, t)
		Plan.SEUIL:
			_seuil(t)
		Plan.SOIR:
			_cadrer(Vector3(0.48, 1.55, 34.07), Vector3(0, 1.26, 32.53))
			ui.noir(1.0 - smoothstep(0.0, 3.0, t))
			rue.telephone.position.y = 1.82
			rue.telephone.rotation.x = 0.5
			if t >= 11.0:
				ui.message("Maman  ·  20 h 56", "bonne nuit mon cœur")
		Plan.PANIER:
			_cadrer(Vector3(0.36, 1.58, 33.52), Vector3(0, 1.17, 32.52))
			rue.telephone.position.y = lerpf(1.82, 1.082, pow(smoothstep(2.0, 3.15, t), 1.55))
			rue.telephone.rotation.x = lerpf(0.5, 0.02, smoothstep(2.0, 3.15, t))
			if t >= 3.15 and not panier_entendu:
				panier_entendu = true
				son.effet("impactWood_heavy_001", -15.0)
			ui.noir(smoothstep(7.0, 12.0, t))
			ui.carte.modulate.a = smoothstep(3.5, 5.0, t) * (1.0 - smoothstep(7.2, 9.0, t))
		Plan.NUIT:
			ui.noir(1.0)
			ui.carte.modulate.a = smoothstep(1.6, 3.4, t) * (1.0 - smoothstep(7.5, 10.0, t))
		Plan.FIN:
			ui.noir(1.0)


func _halle(t: float) -> void:
	var fratrie := bus.silhouettes[aine]
	var interieur := Vector3(-_siege().x, 0.98, Bus.Z_SIEGE)
	var milieu := Vector3(0.15, 1.04, 0.25)
	var dehors := Vector3(2.57, 0.57, Bus.Z_PORTE)
	var leve := smoothstep(7.8, 13.0, t)
	fratrie.position = interieur.lerp(milieu, leve)
	fratrie.position = fratrie.position.lerp(Vector3(0.25, 1.01, Bus.Z_PORTE),
		smoothstep(12.0, 20.0, t))
	fratrie.position = fratrie.position.lerp(dehors, smoothstep(18.0, 24.0, t))
	fratrie.position.z -= 1.72 * smoothstep(30.0, 38.0, t)
	fratrie.rotation.y = lerp_angle(1.49 if hero == 0 else -1.49, PI * 0.68, smoothstep(17.5, 23.0, t))
	bus.ouvrir(smoothstep(12.0, 17.0, t) * (1.0 - smoothstep(31.0, 35.0, t)))
	bus.manches[aine].rotation.x = -1.17 * sin(PI * smoothstep(1.0, 6.0, t))
	poing.visible = t > 1.0 and t < 6.0
	poing.position = Vector3(0.13, -0.39, -0.66).lerp(Vector3(0.03, -0.13, -0.93),
		sin(PI * smoothstep(1.0, 6.0, t)))
	if t >= 3.5 and not check_entendu:
		check_entendu = true
		son.effet("cloth1", -17.0)
	if t >= 7.8:
		cible = Vector3(0.85, 1.49, -2.54)
	if t >= 23.0 and bus.compteur != 1:
		_compter(1)
		bus.arret.text = "Place de la Halle"
	if t >= 23.0 and t < 32.0:
		bus.masques[aine].text = "BONNE NUIT\n%s" % _dino().to_upper()
		ui.message(HEROS[aine], "bonne nuit %s" % _dino())
	if t >= 32.0:
		ui.mobile.hide()
		if not bus.empreinte:
			bus.trace(hero)
			son.effet("cloth2", -14.0)
		cible = Vector3(_siege().x * 1.59, 1.66, 0.65).lerp(Vector3(0, 1.95, -4.4),
			smoothstep(36.0, 40.0, t))
		if t < 35.0:
			poing.show()
			poing.position = Vector3(0.17, -0.22, -0.61)
	if t >= 38.0:
		fratrie.hide()


func _deplacer(mouvement: Vector2, delta: float) -> void:
	if mouvement.length_squared() < 0.001:
		return
	if plan == Plan.DEPART and temps < 3.0:
		return
	var avant := Basis(Vector3.UP, lacet) * (cible - origine)
	avant.y = 0.0
	avant = avant.normalized()
	var droite := avant.cross(Vector3.UP)
	var pas := (droite * mouvement.x - avant * mouvement.y) * delta * VITESSE
	var prochain := corps + pas
	if plan == Plan.TILLEULS:
		prochain.z = clampf(prochain.z, -4.26, 0.62)
		var a_la_porte := absf(prochain.z - Bus.Z_PORTE) < 0.83
		var limite := 1.47 if a_la_porte else 0.39
		prochain.x = clampf(prochain.x, -0.39, limite)
		if a_la_porte and prochain.x >= 1.40:
			_sortir()
			return
	else:
		var limite_z := -10.18 if plan == Plan.DEPART else Rue.PORTE.z + 0.76
		prochain.z = clampf(prochain.z, limite_z, 1.3)
		var jardin := prochain.z < -17.54
		prochain.x = clampf(prochain.x, 2.06, 6.18 if jardin else 3.26)
		prochain.y = 0.24 if prochain.z < -22.75 and prochain.x > 4.11 else 0.13
	var ecart := prochain - corps
	corps = prochain
	origine += ecart
	cible += ecart
	compteur_pas += Vector2(ecart.x, ecart.z).length()
	if compteur_pas >= 0.68:
		compteur_pas = 0.0
		son.effet("footstep00" if plan == Plan.TILLEULS else "wet_step", -18.0, randf_range(0.9, 1.1))


func _touche(action: String) -> String:
	return Controles.glyph(action, Game.pad_active)


func interagir() -> void:
	match plan:
		Plan.HALLE:
			if temps >= 23.0 and not bus.empreinte:
				bus.trace(hero)
				son.effet("cloth2", -14.0)
		Plan.TILLEULS:
			if corps.distance_to(Bus.SEUIL + Vector3(0, 0.45, 0)) <= PORTEE_PORTE:
				_sortir()
		Plan.PERRON:
			if temps >= 4.5 and corps.distance_to(Rue.PORTE) <= 1.9:
				_entrer(Plan.SEUIL)


func _sortir() -> void:
	corps = Rue.TROTTOIR
	_entrer(Plan.DEPART)


func _promener() -> void:
	ui.pluie.set_shader_parameter("intensite", 0.8)
	if corps.z < -10.65:
		_suivi_camera()
	if age_camera >= 0.0:
		rue.suivre(corps + Vector3.UP * 1.48)
	if corps.z < -17.1 and age_camera >= 0.0 and age >= age_camera + 4.0:
		_baisser_volets()
	if age_volets >= 0.0:
		rue.volets_bas(smoothstep(0.0, 2.3, age - age_volets))
	if corps.z < -20.0:
		ui.note.text = "Monte au perron."
	if corps.z < -23.0 and corps.x > 4.15 and age_volets >= 0.0 and age > age_volets + 3.6:
		_entrer(Plan.PERRON)


func _suivi_camera() -> void:
	if age_camera < 0.0:
		age_camera = age
		rue.suivre(corps + Vector3.UP * 1.48)
		son.effet_3d("metalClick", rue.camera_facade.global_position, -10.0)


func _baisser_volets() -> void:
	if age_volets < 0.0:
		age_volets = age
		son.effet_3d("door_slide", Rue.PORTE + Vector3(2.0, 2.0, 0.0), -11.0)


func _reconnaitre() -> void:
	if rue.sonnette.visible:
		return
	rue.lampe_perron.hide()
	rue.nom_sonnette.text = "VISITEUR RECONNU\n%s" % HEROS[hero]
	rue.sonnette.show()
	ui.note.text = "Visiteur reconnu : %s" % HEROS[hero]
	son.bip("telephone")


func _seuil(t: float) -> void:
	var p := Rue.PORTE + Vector3(0, 1.52, 1.32).lerp(Vector3(0, 1.52, -0.42), smoothstep(3.0, 7.0, t))
	_cadrer(p, p + Vector3(0.13, -0.14, -1.0))
	ui.pluie.set_shader_parameter("intensite", 0.66 * (1.0 - smoothstep(3.0, 6.0, t)))
	rue.porte_maison.rotation.y = 1.35 * smoothstep(0.0, 5.6, t) * (1.0 - smoothstep(8.0, 10.0, t))
	ui.noir(smoothstep(4.0, 6.7, t))
	if t < 3.6:
		ui.note.text = "Mamie  —  C’est ouvert, %s…" % ("ma grande" if hero == 1 else "mon grand")
	elif t < 8.2:
		ui.note.text = "Papi  —  %s. Les chaussures." % ("Petite" if hero == 1 else "Petit")
	else:
		ui.note.text = ""
	if t >= 1.2 and not pas_mamie_entendu:
		pas_mamie_entendu = true
		son.effet_3d("footstep_wood_002", Rue.PORTE + Vector3(-0.7, 0, -1.1), -10.0)
	if t >= 5.2 and not pas_papi_entendu:
		pas_papi_entendu = true
		son.effet_3d("footstep_wood_003", Rue.PORTE + Vector3(0.7, 0, -1.8), -8.0)
	if t >= 10.0 and not serrure_entendue:
		serrure_entendue = true
		son.effet("metalLatch", -9.0)


func quitter(code: int) -> void:
	# Main peut avoir lancé le modelage des sanitaires au chargement des scripts.
	# Laisser le fil principal tourner jusqu’à la fin de cette tâche avant de sortir.
	const SDB := "res://scripts/house/rooms/sdb.gd"
	if ResourceLoader.has_cached(SDB):
		var salle_de_bain: Script = load(SDB)
		var tache := int(salle_de_bain.get("_mesh_task"))
		if tache >= 0:
			while not WorkerThreadPool.is_task_completed(tache):
				await get_tree().process_frame
			salle_de_bain.call("_await_meshes")
	Game.quit_game(code)
