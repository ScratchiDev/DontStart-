extends Node3D
## Navette autonome (l'avant est vers −Z). L'alimentation du bus est indépendante de la pluie.

const Volumes = preload("res://scripts/prologue/volumes.gd")
const VITRE = preload("res://shaders/prologue_vitre.gdshader")
const COUCHE_FRATRIE := 1 << 2
const X_SIEGE := 0.87
const Z_SIEGE := 1.27
const Z_PORTE := -2.62
const SEUIL := Vector3(1.5, 0.0, Z_PORTE)
const Z_LUMINAIRES := Vector4(-3.0, -0.8, 1.45, 3.65)

var v := Volumes.new()
var mats := {}
var doux: bool
var ecran: Label3D
var arriere: Label3D
var arret: Label3D
var diagnostic: Node3D
var point: MeshInstance3D
var portes: Array[Node3D] = []
var habillage: Array[Node3D] = []
var silhouettes: Array[Node3D] = []
var manches: Array[Node3D] = []
var masques: Array[Label3D] = []
var zones: Array[Node3D] = []
var electrique: Node3D
var balayage: SpotLight3D
var spot_choix: SpotLight3D
var contre_jour: SpotLight3D
var phares: Array[SpotLight3D] = []
var essuie: Node3D
var buee: Array[ShaderMaterial] = []
var vitres: Array[ShaderMaterial] = []
var empreinte := false
var compteur := 2
var alimente := true


func construire(soft: bool) -> void:
	doux = soft
	mats = {
		"coque": v.mat("485760", 0.42), "bas": v.mat("252f36", 0.54),
		"sol": v.mat("303b43", 0.67), "plafond": v.mat("697580"),
		"pneu": v.mat("1d2428"), "metal": v.mat("57636a", 0.43),
		"siege": v.mat("26343e", 0.97), "coque_siege": v.mat("404f5b", 0.68),
		"trait": v.mat("ac905a"), "led": v.mat("c5dcf1", 0.48, 0.75),
		"ambre": v.mat("f3b877", 0.85, 1.3), "rouge": v.mat("bc3022", 0.6, 1.8),
		"ecran": v.mat("14252d", 0.51, 0.42), "noir": v.mat("182026"),
		"gris": v.mat("252c32", 0.95), "prune": v.mat("292332", 0.95), "gant": v.mat("23262b"),
		"masque": v.mat("090b0e")
	}
	mats.metal.metallic = 0.56
	mats.metal.anisotropy_enabled = not soft
	mats.metal.anisotropy = 0.42
	mats.masque.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	electrique = v.groupe(self)
	_coque()
	_interieur()
	_ecrans()
	for i in range(2):
		_ado(i)
	spot_choix = v.spot(electrique, Vector3(-2.8, 3.5, 2.1), Vector3(-X_SIEGE, 1.2, Z_SIEGE),
		"ffd0a0", 4.2, 7.0, 23.0)
	spot_choix.hide()
	contre_jour = v.spot(electrique, Vector3.ZERO, Vector3.FORWARD, "acc6e0", 1.65, 1.8, 27.0)
	contre_jour.light_cull_mask = COUCHE_FRATRIE
	contre_jour.hide()
	balayage = v.spot(electrique, Vector3(1.39, 1.83, 0.1), Vector3(8.0, 2.3, -3.2),
		"d4eaff", 5.6, 13.0, 35.0)
	balayage.hide()


func _coque() -> void:
	v.boite(self, Vector3(0, 0.38, 0), Vector3(2.76, 0.22, 10.06), mats.sol)
	v.boite(self, Vector3(0, 2.82, 0), Vector3(2.78, 0.25, 9.84), mats.coque)
	v.boite(self, Vector3(0, 2.67, 0), Vector3(2.64, 0.12, 9.65), mats.plafond)
	v.boite(self, Vector3(0, 0.7, -4.78), Vector3(2.72, 0.63, 0.32), mats.bas)
	v.boite(self, Vector3(0, 2.5, -4.83), Vector3(2.72, 0.46, 0.26), mats.coque)
	v.boite(self, Vector3(0, 0.71, 4.82), Vector3(2.73, 0.61, 0.32), mats.bas)
	v.boite(self, Vector3(0, 2.46, 4.85), Vector3(2.73, 0.53, 0.32), mats.coque)
	_vitre(self, Vector3(0, 1.63, -4.91), Vector2(2.53, 1.28), 0.0)
	_vitre(self, Vector3(0, 1.59, 4.93), Vector2(2.53, 1.14), 0.0)
	for cote in [-1.0, 1.0]:
		var x: float = cote * 1.36
		v.boite(self, Vector3(x, 2.49, 0), Vector3(0.15, 0.43, 9.7), mats.coque)
		for z in [-4.82, -3.62, -1.62, 0.0, 1.62, 3.23, 4.82]:
			v.boite(self, Vector3(x, 1.64, z), Vector3(0.14, 1.48, 0.09), mats.bas)
		for fenetre: Vector2 in [Vector2(-4.22, 1.12), Vector2(-2.62, 1.94),
				Vector2(-0.81, 1.55), Vector2(0.81, 1.55), Vector2(2.42, 1.55), Vector2(4.02, 1.51)]:
			if cote > 0.0 and is_equal_approx(fenetre.x, Z_PORTE):
				continue
			v.boite(self, Vector3(x, 0.72, fenetre.x), Vector3(0.15, 0.53, fenetre.y + 0.06), mats.coque)
			v.boite(self, Vector3(x * 1.04, 0.9, fenetre.x), Vector3(0.043, 0.045, fenetre.y), mats.trait)
			var verre := _vitre(self, Vector3(x, 1.63, fenetre.x), Vector2(fenetre.y, 1.23), PI * 0.5)
			if is_equal_approx(fenetre.x, 0.81):
				buee.append(verre)
		for z in [-3.12, 3.08]:
			var roue := v.tube(self, Vector3(x * 1.01, 0.45, z), Vector3(0.82, 0.28, 0.82), mats.pneu)
			roue.rotation.z = PI * 0.5
			var moyeu := v.tube(self, Vector3(x * 1.12, 0.45, z), Vector3(0.38, 0.05, 0.38), mats.metal)
			moyeu.rotation.z = PI * 0.5
		var phare := v.boite(electrique, Vector3(cote * 0.96, 0.72, -4.955),
			Vector3(0.58, 0.14, 0.08), mats.led)
		phare.layers |= Volumes.COUCHE_REFLET
		phares.append(v.spot(electrique, Vector3(cote * 0.96, 0.74, -5.02),
			Vector3(cote * 1.2, 0.0, -15.0), "ccdfff", 4.1, 17.0, 18.0, not doux and cote < 0.0))
		v.boite(electrique, Vector3(cote * 1.02, 0.73, 4.99), Vector3(0.38, 0.14, 0.05), mats.rouge)
		v.spot(electrique, Vector3(cote * 1.02, 0.71, 5.034), Vector3(cote * 1.12, 0.0, 8.4),
			"ff5036", 0.85, 5.5, 28.0)
	for sens in [-1.0, 1.0]:
		var battant := v.groupe(self, Vector3(1.365, 0.0, Z_PORTE + sens * 0.49))
		portes.append(battant)
		v.boite(battant, Vector3(0, 0.7, 0), Vector3(0.12, 0.72, 0.94), mats.bas)
		v.boite(battant, Vector3(0, 2.21, 0), Vector3(0.12, 0.16, 0.94), mats.bas)
		for bord in [-0.44, 0.44]:
			v.boite(battant, Vector3(0, 1.62, bord), Vector3(0.08, 1.24, 0.075), mats.metal)
		_vitre(battant, Vector3(0, 1.62, 0), Vector2(0.84, 1.14), PI * 0.5)
	v.boite(self, Vector3(1.25, 0.37, Z_PORTE), Vector3(0.31, 0.1, 1.95), mats.trait)
	essuie = v.groupe(self, Vector3(-0.43, 1.01, -4.94))
	v.boite(essuie, Vector3(0, 0.44, 0), Vector3(0.045, 0.89, 0.028), mats.noir)
	v.boite(essuie, Vector3(0.03, 0.63, 0), Vector3(0.059, 0.48, 0.037), mats.noir)
	var camera := v.groupe(self, Vector3(0.0, 2.53, -3.75))
	v.boule(camera, Vector3.ZERO, Vector3(0.23, 0.16, 0.23), mats.noir)
	v.boule(camera, Vector3(0.0, -0.045, -0.065), Vector3(0.081, 0.081, 0.081), mats.pneu)


func _vitre(parent: Node3D, p: Vector3, taille: Vector2, angle: float) -> ShaderMaterial:
	var quad := QuadMesh.new()
	quad.size = taille
	var matiere := ShaderMaterial.new()
	matiere.shader = VITRE
	matiere.set_shader_parameter("z_luminaires", Z_LUMINAIRES)
	vitres.append(matiere)
	var vitrage := v.forme(parent, quad, p, Vector3.ONE, matiere)
	vitrage.rotation.y = angle
	vitrage.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return matiere


func _interieur() -> void:
	for i in range(4):
		var z := Z_LUMINAIRES[i]
		var zone := v.groupe(electrique)
		zones.append(zone)
		for cote in [-1.0, 1.0]:
			v.boite(zone, Vector3(cote * 0.82, 2.588, z), Vector3(0.09, 0.032, 1.45), mats.led)
		v.omni(zone, Vector3(0, 2.28, z), "c1dcf6", 0.64, 3.1)
	for cote in [-1.0, 1.0]:
		for z in [-0.13, Z_SIEGE, 2.64, 3.96]:
			var x: float = cote * X_SIEGE
			v.boite(self, Vector3(x, 0.61, z), Vector3(0.13, 0.32, 0.48), mats.metal)
			v.boite(self, Vector3(x, 0.88, z), Vector3(0.7, 0.16, 0.65), mats.coque_siege)
			v.boite(self, Vector3(x, 0.969, z - 0.026), Vector3(0.59, 0.057, 0.51), mats.siege)
			var dossier := v.boite(self, Vector3(x, 1.32, z + 0.32),
				Vector3(0.69, 0.78, 0.14), mats.coque_siege)
			dossier.rotation.x = 0.13
			var tissu := v.boite(self, Vector3(x, 1.33, z + 0.24), Vector3(0.57, 0.65, 0.08), mats.siege)
			tissu.rotation.x = 0.13
			v.boite(self, Vector3(cote * 0.51, 1.15, z + 0.02), Vector3(0.066, 0.055, 0.4), mats.metal)
		for z in [-3.64, -1.61, 2.07]:
			v.tube(self, Vector3(cote * 0.49, 1.54, z), Vector3(0.042, 2.1, 0.042), mats.metal)
		v.boite(self, Vector3(cote * 0.44, 0.498, 0.1), Vector3(0.025, 0.013, 8.62), mats.trait)
	v.boite(self, Vector3(0, 1.028, -4.48), Vector3(2.54, 0.23, 0.65), mats.bas)
	v.boite(self, Vector3(0, 0.78, -4.47), Vector3(2.57, 0.26, 0.54), mats.coque)
	v.boite(self, Vector3(1.13, 1.14, -3.65), Vector3(0.14, 0.26, 0.2), mats.noir)
	v.boite(electrique, Vector3(1.055, 1.18, -3.61), Vector3(0.012, 0.075, 0.106), mats.ambre)


func _ecrans() -> void:
	var facade := v.groupe(electrique, Vector3(0, 2.48, -4.99))
	facade.rotation.y = PI
	v.boite(facade, Vector3.ZERO, Vector3(2.39, 0.3, 0.04), mats.noir)
	var destination := v.texte(facade, Vector3(0, 0, 0.023), "312  ▸  SAINT-AUBIN-DES-BOIS", 0.122, "ffcb86")
	destination.layers |= Volumes.COUCHE_REFLET
	v.boite(electrique, Vector3(0, 2.46, 5.04), Vector3(1.88, 0.3, 0.04), mats.noir)
	arriere = v.texte(electrique, Vector3(0, 2.46, 5.068), "312  ▸  LES TILLEULS", 0.124, "ffbf79")
	v.boite(self, Vector3(0, 2.36, -4.54), Vector3(1.7, 0.34, 0.13), mats.noir)
	v.boite(electrique, Vector3(0, 2.36, -4.46), Vector3(1.64, 0.282, 0.014), mats.ecran)
	ecran = v.texte(electrique, Vector3(0, 2.39, -4.44), "2 passagers à bord", 0.121, "caeeff")
	arret = v.texte(electrique, Vector3(0, 2.275, -4.44), "312  ·  Service autonome", 0.078, "ffcc88")
	diagnostic = v.groupe(electrique, Vector3(0, 1.85, -3.19))
	v.boite(diagnostic, Vector3(-0.41, 0.48, -0.07), Vector3(0.058, 0.63, 0.09), mats.bas)
	v.boite(diagnostic, Vector3.ZERO, Vector3(0.97, 0.64, 0.05), mats.noir)
	v.boite(diagnostic, Vector3(0, 0, 0.03), Vector3(0.91, 0.58, 0.014), mats.ecran)
	v.texte(diagnostic, Vector3(0, 0.235, 0.045), "CAPTEUR AVANT  /  312", 0.072, "a8d4e3")
	v.texte(diagnostic, Vector3(0, -0.23, 0.045), "PIÉTON (0,41)", 0.104, "ffcc88")
	var cadre := v.mat("789da6", 0.75, 0.75)
	for cote in [-1.0, 1.0]:
		v.boite(diagnostic, Vector3(cote * 0.24, 0.02, 0.046), Vector3(0.012, 0.29, 0.016), cadre)
		v.boite(diagnostic, Vector3(0, 0.02 + cote * 0.145, 0.046), Vector3(0.48, 0.012, 0.016), cadre)
	point = v.boite(diagnostic, Vector3(0.04, 0.06, 0.052), Vector3(0.037, 0.037, 0.016), mats.ambre)
	diagnostic.hide()


func _ado(i: int) -> void:
	var x := X_SIEGE * (2.0 * i - 1.0)
	var veste: Material = mats.gris if i == 0 else mats.prune
	var ado := v.groupe(self, Vector3(x, 0.98, Z_SIEGE))
	silhouettes.append(ado)
	habillage.append(v.groupe(ado))
	var corps := habillage[i]
	v.boule(corps, Vector3(0, 0.32, 0), Vector3(0.48, 0.67, 0.35), veste)
	v.boule(corps, Vector3(0, 0.54, 0.012), Vector3(0.38, 0.31, 0.33), veste)
	var capuche := v.boule(corps, Vector3(0, 0.713, 0.023), Vector3(0.365, 0.47, 0.37), veste)
	capuche.rotation.x = -0.15
	v.boule(corps, Vector3(0, 0.725, -0.113), Vector3(0.26, 0.28, 0.12), mats.masque)
	var fenetre := signf(x)
	var manche := v.groupe(corps, Vector3(0.22 * fenetre, 0.37, -0.03))
	manches.append(manche)
	var poignet := Vector3(0.05 * fenetre, -0.29, -0.15)
	v.barre(manche, Vector3.ZERO, poignet, 0.115, veste)
	v.boule(manche, poignet, Vector3(0.103, 0.104, 0.105), mats.gant)
	v.barre(corps, Vector3(-0.21 * fenetre, 0.37, 0), Vector3(-0.22 * fenetre, 0.07, -0.21), 0.113, veste)
	for cote in [-1.0, 1.0]:
		var jambe := v.groupe(corps, Vector3(cote * 0.113, -0.016, -0.05))
		v.barre(jambe, Vector3.ZERO, Vector3(0, -0.01, -0.37), 0.135, mats.pneu)
		v.barre(jambe, Vector3(0, -0.01, -0.34), Vector3(0, -0.415, -0.36), 0.116, mats.pneu)
		v.boite(jambe, Vector3(0, -0.42, -0.4), Vector3(0.14, 0.089, 0.24), mats.noir)
	var affiche := v.groupe(corps, Vector3(0, 0.74, -0.188))
	affiche.rotation.y = PI
	v.boite(affiche, Vector3.ZERO, Vector3(0.255, 0.162, 0.046), mats.masque)
	var led := v.texte(affiche, Vector3(0, 0, 0.028), "··  ··", 0.062, "ffc68e")
	masques.append(led)
	affiche.hide()
	for mesh in corps.find_children("*", "MeshInstance3D", true, false):
		mesh.layers |= COUCHE_FRATRIE


func cadrage_masque(i: int, actif: bool) -> void:
	contre_jour.visible = actif
	if actif:
		var x := X_SIEGE * (2.0 * i - 1.0)
		contre_jour.position = Vector3(x * 1.47, 2.19, Z_SIEGE + 0.39)
		contre_jour.look_at(to_global(Vector3(x, 1.52, Z_SIEGE)))


func cadrage_flaque(actif: bool) -> void:
	position = Vector3(-2.15, 0.0, -20.0) if actif else Vector3.ZERO
	rotation.y = PI if actif else 0.0
	for phare in phares:
		phare.visible = not actif


func choix(i: int, t: float) -> void:
	spot_choix.show()
	var cible := silhouettes[i].position + Vector3(0, 0.55, 0)
	spot_choix.position.x = cible.x * 2.7
	spot_choix.look_at(to_global(cible))
	var geste := sin(clampf(t / 2.5, 0.0, 1.0) * PI)
	manches[i].rotation = Vector3(-0.95 * geste, 0, 1.52 * signf(cible.x) * geste)


func passagers(nombre: int, inexact := false) -> void:
	compteur = nombre
	ecran.text = "%d passager%s à bord" % [nombre, "s" if nombre != 1 else ""]
	arret.text = "Éclairage rétabli" if inexact else "312  ·  Service autonome"
	if nombre == 0:
		arriere.text = "0 PASSAGER"


func courant(actif: bool) -> void:
	alimente = actif
	electrique.visible = actif
	# Les nœuds de lumière suivent également le parent visible.
	if actif:
		for zone in zones:
			zone.show()
	_reflets_vitres(zones.size() if actif else 0)


func extinction_progressive(t: float) -> void:
	var allumees := 0
	for i in range(zones.size()):
		zones[i].visible = t < 7.0 + 2.3 * i
		allumees += int(zones[i].visible)
	_reflets_vitres(allumees)


func _reflets_vitres(allumees: int) -> void:
	for vitre in vitres:
		vitre.set_shader_parameter("decalage_bus", position.z)
		vitre.set_shader_parameter("zones_allumees", allumees)


func ouvrir(fraction: float) -> void:
	for i in range(portes.size()):
		var sens := 2.0 * i - 1.0
		portes[i].position.z = Z_PORTE + sens * (0.49 + fraction * 0.96)


func trace(i: int) -> void:
	empreinte = true
	buee[i].set_shader_parameter("traces", 1.0)


func roulant(t: float) -> void:
	if alimente:
		essuie.rotation.z = -0.64 + sin(t * 2.35) * 0.76


func point_capteur(fraction: float) -> void:
	point.position.x = lerpf(-0.17, 0.208, fraction)
	point.position.y = lerpf(0.105, -0.105, fraction)
