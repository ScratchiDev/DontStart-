extends Node
## Pilote les mêmes entrées que le joueur, sur une horloge accélérée et déterministe.

const Prologue = preload("res://scripts/prologue/prologue_bus.gd")
const Plan = Prologue.Plan
const Rue = preload("res://scripts/prologue/rue.gd")
const Bus = preload("res://scripts/prologue/bus.gd")
const PAS := 0.125
const ORDRE := [
	"FLAQUE", "VILLE", "ENTREE", "TITRE", "CHOIX", "CAPUCHE", "DEUX", "HALLE",
	"MAMAN", "SOMMEIL", "CERAF", "ROUTE", "PIETON", "COUPURE", "RETOUR",
	"TILLEULS", "DEPART", "HAIE", "PERRON", "SEUIL", "SOIR", "PANIER", "NUIT", "FIN",
]
const PHOTOS := {
	Plan.FLAQUE: [4.0, "01-flaque"],
	Plan.VILLE: [7.0, "02-ville"],
	Plan.TITRE: [2.0, "03-menu"],
	Plan.CHOIX: [1.5, "04-choix"],
	Plan.DEUX: [5.0, "05-masque"],
	Plan.CERAF: [9.0, "06-ceraf"],
	Plan.PIETON: [12.0, "07-obstacle"],
	Plan.RETOUR: [7.0, "08-sieges-vides"],
	Plan.DEPART: [11.25, "09-bus-0-passager"],
	Plan.HAIE: [7.0, "10-maison"],
	Plan.PERRON: [3.0, "11-sonnette"],
	Plan.NUIT: [5.0, "12-3h12"],
}

var jeu: Prologue
var dossier := ""
var plans: Array[String] = []
var images := {}
var obtenu := {}
var signaux := 0
var iterations := 0
var occupe := false
var termine := false


func lancer(prologue: Prologue, repertoire: String) -> void:
	jeu = prologue
	dossier = repertoire
	jeu.prologue_fini.connect(_fini)
	if not dossier.is_empty():
		if DisplayServer.get_name() == "headless":
			_echec("les captures exigent un moteur de rendu")
			return
		var erreur := DirAccess.make_dir_recursive_absolute(dossier)
		if erreur != OK:
			_echec("création du dossier des captures (code %d)" % erreur)
			return
		RenderingServer.render_loop_enabled = false


func _process(_delta: float) -> void:
	if occupe or termine or jeu == null:
		return
	for i in range(112):
		iterations += 1
		if iterations > 9000:
			_echec("bloqué au plan %s, à %.2f s" % [Plan.keys()[jeu.plan], jeu.temps])
			return
		var courant := jeu.plan
		if not _verifier_entree(courant):
			return
		if not dossier.is_empty() and PHOTOS.has(courant) and not images.has(courant):
			var photo: Array = PHOTOS[courant]
			if jeu.temps >= float(photo[0]):
				_capturer(courant, str(photo[1]))
				return
		if courant == Plan.FIN:
			_verifier_fin()
			return
		_jouer(courant)


func _verifier_entree(courant: int) -> bool:
	if plans.size() > courant:
		return true
	var nom: String = Plan.keys()[courant]
	if plans.size() >= ORDRE.size() or ORDRE[plans.size()] != nom:
		return _echec("ordre des plans : %s après %s" % [nom, plans])
	plans.append(nom)
	var bus := jeu.bus
	var rue := jeu.rue
	match courant:
		Plan.FLAQUE:
			return _exiger(rue.ville.visible and rue.reflet.visible and jeu.son.pluie.stream != null, "flaque ou pluie absente")
		Plan.VILLE, Plan.ENTREE:
			return _exiger(rue.ville.visible and not rue.reflet.visible and bus.visible, "ouverture de ville")
		Plan.TITRE:
			return _exiger(jeu.ui.menu.visible and jeu.ui.lignes_menu.get_child_count() == 6, "menu du bus")
		Plan.CHOIX:
			return _exiger(jeu.ui.choix.visible and jeu.ui.rangee_choix.get_child_count() == 2, "choix du héros")
		Plan.CAPUCHE:
			return _exiger(bus.arret.text == "ARRÊT DEMANDÉ", "arrêt demandé à la validation")
		Plan.DEUX:
			return _exiger(jeu.camera_active and bus.compteur == 2 and bus.silhouettes[1].visible
				and not bus.silhouettes[0].visible and "LE DINO" in bus.masques[1].text, "deux à bord / masque")
		Plan.HALLE:
			return _exiger(bus.silhouettes[1].visible and bus.arret.text == "Place de la Halle", "arrêt de la fête")
		Plan.MAMAN:
			return _exiger(bus.compteur == 1 and bus.empreinte and not bus.silhouettes[1].visible
				and jeu.ui.mobile_texte.text == Prologue.MESSAGE_MAMAN, "départ de l’aînée / empreinte / SMS")
		Plan.SOMMEIL:
			return _exiger(jeu.resultats.promesse == "promis" and is_equal_approx(jeu.resultats.delai_promesse_s, 6.3)
				and not jeu.ui.mobile.visible, "promesse chronométrée")
		Plan.CERAF:
			return _exiger(rue.ceraf.visible and bus.compteur == 1 and bus.portes[0].position.z < Bus.Z_PORTE - 1.0,
				"réveil au CERAF, portes ouvertes")
		Plan.ROUTE:
			return _exiger(rue.campagne.visible and not rue.ceraf.visible, "route de campagne")
		Plan.PIETON:
			return _exiger(bus.diagnostic.is_visible_in_tree() and bus.compteur == 1, "diagnostic sans passager")
		Plan.COUPURE:
			return _exiger(not bus.alimente and not bus.electrique.visible and not jeu.son.moteur.playing
				and not jeu.son.essuie.playing and jeu.son.pluie.playing, "coupure et pluie indépendante")
		Plan.RETOUR:
			return _exiger(is_equal_approx(jeu.preuve_panne, 1.0) and bus.alimente and jeu.son.moteur.playing
				and not bus.diagnostic.visible and bus.compteur == 2 and not bus.silhouettes[1].visible
				and bus.arret.text == "Éclairage rétabli", "une seconde de coupure / compteur erroné")
		Plan.TILLEULS:
			return _exiger(rue.tilleuls.visible and jeu.camera_active and jeu.corps.z > Bus.Z_PORTE,
				"descente jouable")
		Plan.DEPART:
			return _exiger(bus.compteur == 0 and bus.arriere.text == "0 PASSAGER"
				and is_equal_approx(absf(jeu.corps.z - Rue.PORTE.z), 22.0), "zéro passager / arrêt à 22 mètres")
		Plan.HAIE:
			return _exiger(not bus.visible and jeu.bus_depart_z <= -45.9, "départ complet du bus")
		Plan.PERRON:
			return _exiger(jeu.age_camera >= 0.0 and jeu.age_volets > jeu.age_camera and rue.volets[0].visible,
				"suivi de la caméra et volets")
		Plan.SEUIL:
			return _exiger(rue.sonnette.visible and not rue.lampe_perron.visible
				and rue.nom_sonnette.text.ends_with("Alexandre"), "reconnaissance à la sonnette")
		Plan.SOIR:
			return _exiger(jeu.serrure_entendue and jeu.ui.mobile_titre.text.ends_with("20 h 56"), "serrure et derniers SMS")
		Plan.PANIER:
			return _exiger(rue.interieur.visible and jeu.ui.carte.text == "21 h", "ellipse du panier")
		Plan.NUIT:
			return _exiger(jeu.panier_entendu and jeu.ui.carte.text == "3 h 12"
				and is_equal_approx(rue.telephone.position.y, 1.082), "téléphone déposé avant 3 h 12")
		Plan.FIN:
			return _exiger(jeu.ui.carte.text == "FIN DE LA MAQUETTE", "écran de fin")
	return true


func _jouer(courant: int) -> void:
	var m := Vector2.ZERO
	match courant:
		Plan.TITRE:
			if jeu.temps >= 2.125:
				jeu.nouvelle_partie()
				return
		Plan.CHOIX:
			if jeu.temps >= 2.125:
				jeu.choisir(0)
				return
		Plan.MAMAN:
			if jeu.t_reponse >= 6.25:
				jeu.repondre("promis")
		Plan.TILLEULS:
			if jeu.corps.distance_to(Bus.SEUIL + Vector3(0, 0.45, 0)) <= 1.57:
				jeu.interagir()
				return
			m = _vers(Vector3(0.15, 0.495, Bus.Z_PORTE))
		Plan.HAIE:
			var cible := Vector3(2.49, 0.13, -18.65)
			if jeu.corps.z < -17.7:
				cible = Rue.PORTE + Vector3(0, 0, 0.80)
			m = _vers(cible)
		Plan.PERRON:
			if jeu.temps >= 5.0:
				jeu.interagir()
				return
	jeu.avancer(PAS, m)


func _vers(destination: Vector3) -> Vector2:
	var direction := destination - jeu.corps
	direction.y = 0.0
	if direction.length() < 0.16:
		return Vector2.ZERO
	var regard := Basis(Vector3.UP, jeu.lacet) * (jeu.cible - jeu.origine)
	regard.y = 0.0
	regard = regard.normalized()
	var cap := direction.normalized()
	return Vector2(cap.dot(regard.cross(Vector3.UP)), -cap.dot(regard))


func _capturer(courant: int, nom: String) -> void:
	occupe = true
	RenderingServer.render_loop_enabled = true
	for i in range(3):
		await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var fichier := dossier.path_join(nom + ".png")
	var erreur := image.save_png(fichier)
	RenderingServer.render_loop_enabled = false
	if erreur != OK or image.get_size() != Vector2i(960, 540):
		_echec("capture %s, taille %s, écriture %d" % [nom, image.get_size(), erreur])
		return
	print("CAPTURE ", fichier)
	images[courant] = true
	occupe = false


func _fini(resultat: Dictionary) -> void:
	signaux += 1
	obtenu = resultat


func _verifier_fin() -> void:
	if not _exiger(plans == ORDRE and signaux == 1, "plans ou signal de fin incomplets"):
		return
	if not _exiger(obtenu.personnage == "Alexandre" and obtenu.aine == "Aurèlia"
			and obtenu.promesse == "promis" and obtenu.passagers == [2, 1, 2, 0]
			and not obtenu.prologue_passe and obtenu.plans_passes.is_empty(), "dictionnaire de résultats"):
		return
	if not _exiger(dossier.is_empty() or images.size() == PHOTOS.size(), "captures incomplètes"):
		return
	if dossier.is_empty() and not _verifier_passage():
		return
	termine = true
	print("PROLOGUE OK — %d plans, compteurs %s, promesse à %s s" %
		[plans.size(), obtenu.passagers, ("%.1f" % obtenu.delai_promesse_s).replace(".", ",")])
	_sortir(0)


func _verifier_passage() -> bool:
	var autre := Prologue.new()
	add_child(autre)
	autre.set_process(false)
	autre.son.effets_actifs = false
	var sorties: Array[Dictionary] = []
	autre.prologue_fini.connect(func(resultat: Dictionary) -> void: sorties.append(resultat))
	autre.passer_plan()
	autre.nouvelle_partie()
	autre.choisir(1)
	autre.passer_plan()
	if not _exiger("LA DINO" in autre.bus.masques[0].text, "masque d’Alexandre quand Aurèlia est choisie"):
		return false
	autre.passer_plan()
	autre.passer_plan()
	autre.avancer(7.0)
	autre.avancer(1.5)
	autre.repondre("refus")
	for i in range(Plan.PERRON - Plan.MAMAN):
		autre.passer_plan()
	if not _exiger(autre.plan == Plan.PERRON, "passage des plans jusqu’au perron"):
		return false
	autre.avancer(2.0)
	if not _exiger(autre.rue.nom_sonnette.text.ends_with("Aurèlia"), "prénom d’Aurèlia à la sonnette"):
		return false
	autre.passer_prologue()
	autre.passer_prologue()
	autre.queue_free()
	if not _exiger(sorties.size() == 1, "signal unique en passant le prologue"):
		return false
	var sortie := sorties[0]
	return _exiger(sortie.personnage == "Aurèlia" and sortie.aine == "Alexandre"
		and sortie.promesse == "refus" and is_equal_approx(sortie.delai_promesse_s, 1.5)
		and sortie.passagers == [2, 1, 2, 0] and sortie.prologue_passe
		and "MAMAN" in sortie.plans_passes, "choix et compteurs conservés après les passages")


func _exiger(condition: bool, message: String) -> bool:
	return true if condition else _echec(message)


func _echec(message: String) -> bool:
	termine = true
	printerr("PROLOGUE ÉCHEC : ", message)
	_sortir(1)
	return false



func _sortir(code: int) -> void:
	jeu.son.tout_arreter()
	# L’horloge accélérée peut créer et arrêter plusieurs boucles dans le même tampon audio.
	await get_tree().create_timer(0.18).timeout
	jeu.quitter(code)
