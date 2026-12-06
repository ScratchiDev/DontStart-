extends Node3D

const Volumes = preload("res://scripts/prologue/volumes.gd")
const CHAUSSEE = preload("res://shaders/prologue_chaussee.gdshader")
const TROTTOIR := Vector3(2.48, 0.13, -2.62)
const PORTE := Vector3(5.15, 0.23, -24.62)

var v := Volumes.new()
var mats := {}
var ville: Node3D
var campagne: Node3D
var ceraf: Node3D
var tilleuls: Node3D
var interieur: Node3D
var reflet: Node3D
var camera_facade: Node3D
var volets: Array[MeshInstance3D] = []
var lampe_perron: Node3D
var sonnette: Node3D
var nom_sonnette: Label3D
var porte_maison: Node3D
var telephone: Node3D
var defile: Array[Node3D] = []
var arbres: Array[Node3D] = []
var marquage: Array[MeshInstance3D] = []
var haie_positions: Array[float] = [-4.8, -7.1, -9.4, -11.7, -14.0, -16.3]


func construire(soft: bool) -> void:
	mats = {
		"trottoir": v.mat("545c60", 0.72), "bord": v.mat("727a7c", 0.59),
		"asphalte": ShaderMaterial.new(), "bande": v.mat("90989b", 0.56),
		"sol": v.mat("2e3837"), "haie": v.mat("384542"), "vert": v.mat("424c44"),
		"platre": v.mat("8d8981"), "beton": v.mat("6b7276"), "pierre": v.mat("5f6665"),
		"toit": v.mat("3f484e", 0.52), "noir": v.mat("20272a"),
		"zinc": v.mat("697982", 0.32), "bois": v.mat("554f4b"),
		"fenetre": v.mat("bea180", 0.79, 0.35), "store": v.mat("8b9391", 0.57),
		"ambre": v.mat("ffc77f", 0.75, 1.2), "vert_ecran": v.mat("9ddbba", 0.6, 0.75),
		"vitre": v.mat("232e37", 0.15)
	}
	mats.asphalte.shader = CHAUSSEE
	var ambiance := Environment.new()
	ambiance.background_mode = Environment.BG_COLOR
	ambiance.background_color = Color("263746")
	ambiance.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiance.ambient_light_color = Color("90abbf")
	ambiance.ambient_light_energy = 0.38
	ambiance.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambiance.tonemap_exposure = 1.10
	ambiance.fog_enabled = true
	ambiance.fog_light_color = Color("4a6275")
	ambiance.fog_density = 0.014
	ambiance.glow_enabled = not soft
	var monde := WorldEnvironment.new()
	monde.environment = ambiance
	add_child(monde)
	var ciel := DirectionalLight3D.new()
	ciel.light_color = Color("a4c5e4")
	ciel.light_energy = 0.30
	ciel.rotation_degrees = Vector3(-30.0, -38.0, 0)
	add_child(ciel)
	_route()
	_ville()
	_campagne()
	_laboratoire()
	_tilleuls(soft)
	_vestibule()
	secteur("ville")


func _route() -> void:
	v.boite(self, Vector3(-1.48, -0.065, -30), Vector3(7.0, 0.12, 160.0), mats.asphalte)
	for cote in [-1.0, 1.0]:
		var x: float = -1.48 + cote * 4.0
		v.boite(self, Vector3(x, 0.035, -30), Vector3(1.16, 0.16, 160.0), mats.trottoir)
		v.boite(self, Vector3(x - cote * 0.58, 0.047, -30), Vector3(0.14, 0.19, 160.0), mats.bord)
	v.boite(self, Vector3(19.9, -0.12, -30), Vector3(34, 0.18, 160.0), mats.sol)
	v.boite(self, Vector3(-23, -0.12, -30), Vector3(34, 0.18, 160.0), mats.sol)
	for z in range(-85, 30, 5):
		marquage.append(v.boite(self, Vector3(-1.49, 0.002, z), Vector3(0.078, 0.009, 2.05), mats.bande))


func _lampadaire(parent: Node3D, x: float, z: float, chaud: bool, ombres := false) -> void:
	var poteau := v.groupe(parent, Vector3(x, 0.0, z))
	var direction := -signf(x)
	v.tube(poteau, Vector3(0, 2.48, 0), Vector3(0.102, 4.96, 0.102), mats.zinc)
	v.barre(poteau, Vector3(0, 4.8, 0), Vector3(direction * 0.95, 5.07, 0), 0.08, mats.zinc)
	v.boite(poteau, Vector3(direction, 5.04, 0), Vector3(0.48, 0.16, 0.26), mats.noir)
	v.boite(poteau, Vector3(direction, 4.95, 0), Vector3(0.33, 0.024, 0.185), mats.ambre)
	v.spot(poteau, Vector3(direction, 4.93, 0), Vector3(direction * 1.5, 0.0, 0.6),
		"ffd0a0" if chaud else "c8dfff", 6.1, 12.0, 57.0, ombres)


func _panneau(parent: Node3D, p: Vector3, contenu: String, largeur: float, angle := 0.0) -> void:
	var panneau := v.groupe(parent, p)
	panneau.rotation.y = angle
	v.tube(panneau, Vector3(0, -p.y * 0.5, 0), Vector3(0.057, p.y, 0.057), mats.zinc)
	v.boite(panneau, Vector3.ZERO, Vector3(largeur, 0.48, 0.064), mats.noir)
	v.texte(panneau, Vector3(0, 0.025, 0.039), contenu, 0.173, "e1edf4")


func _fenetre(parent: Node3D, p: Vector3, taille: Vector2, lumiere: bool) -> void:
	v.boite(parent, p, Vector3(taille.x + 0.16, taille.y + 0.15, 0.11), mats.bois)
	v.boite(parent, p + Vector3(0, 0, 0.065), Vector3(taille.x, taille.y, 0.05),
		mats.fenetre if lumiere else mats.vitre)
	v.boite(parent, p + Vector3(0, 0, 0.101), Vector3(0.055, taille.y, 0.04), mats.bois)
	v.boite(parent, p + Vector3(0, -taille.y * 0.47, 0.105),
		Vector3(taille.x + 0.24, 0.066, 0.22), mats.pierre)


func _citrouille(parent: Node3D, p: Vector3) -> void:
	var citrouille := v.groupe(parent, p)
	citrouille.rotation.y = 0.4
	var peau := v.mat("996240", 0.78)
	for x in [-0.092, 0.0, 0.092]:
		v.boule(citrouille, Vector3(x, 0, 0), Vector3(0.23, 0.285, 0.28), peau)
	v.tube(citrouille, Vector3(0.03, 0.171, 0), Vector3(0.058, 0.087, 0.056), mats.bois)
	for x in [-0.062, 0.062]:
		v.boite(citrouille, Vector3(x, 0.03, 0.143), Vector3(0.044, 0.036, 0.013), mats.ambre)
	v.boite(citrouille, Vector3(0, -0.048, 0.145), Vector3(0.103, 0.026, 0.013), mats.ambre)


func _ville() -> void:
	ville = v.groupe(self)
	for i in range(6):
		var ilot := v.groupe(ville, Vector3(0, 0, 12.0 - 12.0 * i))
		defile.append(ilot)
		for cote in [-1.0, 1.0]:
			var x: float = -1.48 + cote * 6.65
			var facade := v.groupe(ilot, Vector3(x, 0, 0))
			facade.rotation.y = -cote * PI * 0.5
			for j in range(2):
				var decalage := 5.6 * j - 2.8
				var hauteur := 5.7 + j * 0.9
				v.boite(facade, Vector3(decalage, hauteur * 0.5, -1.3),
					Vector3(5.34, hauteur, 3.3), mats.platre if j == 0 else mats.beton)
				v.boite(facade, Vector3(decalage, hauteur, -1.32), Vector3(5.48, 0.2, 3.6), mats.toit)
				for niveau in [1.53, 4.06]:
					for s in [-1.0, 1.0]:
						_fenetre(facade, Vector3(decalage + s * 1.37, niveau, 0.38),
							Vector2(1.19, 1.21), j == 0 or niveau < 2.0)
				v.boite(facade, Vector3(decalage, 0.67, 0.65), Vector3(1.25, 1.1, 0.72), mats.bois)
			if i % 2 == 0:
				_lampadaire(ilot, -1.48 + cote * 4.15, 1.4, true)
		if i < 4:
			_citrouille(ilot, Vector3(-5.83, 0.38, 2.45))
			for j in range(5):
				var fanion := v.boite(ilot, Vector3(-5.68, 2.92 + 0.042 * pow(j - 2.0, 2), 0.55 * j),
					Vector3(0.04, 0.19, 0.24), mats.ambre if j % 2 == 0 else mats.bois)
				fanion.rotation.x = 0.23 * (j - 2.0)
	_panneau(ville, Vector3(2.72, 1.9, -3.79), "Place de la Halle", 2.07, -PI * 0.25)
	reflet = v.groupe(ville)
	var flaque := v.mat("31414c", 0.08)
	v.boule(reflet, Vector3(-2.62, 0.007, -8.22), Vector3(3.2, 0.018, 1.57), flaque)
	var ligne := v.texte(reflet, Vector3(-2.62, 0.023, -8.22), "312  ▸  SAINT-AUBIN-DES-BOIS", 0.17, "b09270")
	ligne.rotation.x = -PI * 0.5
	ligne.scale.y = -0.60
	ligne.double_sided = true
	v.boite(reflet, Vector3(-4.44, 0.123, -8.85), Vector3(0.65, 0.27, 0.89), mats.pierre)
	_citrouille(reflet, Vector3(-4.4, 0.405, -8.85))
	v.omni(reflet, Vector3(-4.33, 0.51, -8.69), "ffc079", 0.53, 2.3)
	_lampadaire(reflet, -4.95, -10.0, true)


func _arbre(parent: Node3D, p: Vector3, taille: float) -> void:
	v.tube(parent, p + Vector3(0, taille * 0.29, 0), Vector3(0.22, taille * 0.58, 0.22), mats.bois)
	v.boule(parent, p + Vector3(0, taille * 0.68, 0), Vector3(taille * 0.82, taille, taille * 0.83), mats.haie)


func _campagne() -> void:
	campagne = v.groupe(self)
	for i in range(14):
		var cote := -1.0 if i % 2 == 0 else 1.0
		var bosquet := v.groupe(campagne, Vector3(0, 0, 14.0 - 6.1 * i))
		arbres.append(bosquet)
		_arbre(bosquet, Vector3(cote * (7.1 + i % 3), 0, 0), 3.6 + i % 4)
	_lampadaire(campagne, -5.68, -32, false)
	_lampadaire(campagne, 3.35, 10, false)


func _laboratoire() -> void:
	ceraf = v.groupe(self)
	_lampadaire(ceraf, 3.45, -6.5, false)
	var labo := v.groupe(ceraf, Vector3(6.2, 0, -8.2))
	labo.rotation.y = -PI * 0.4
	for i in range(6):
		var x := 1.49 * (i - 2.5)
		var h := 3.5 if i < 4 else 1.58
		v.boite(labo, Vector3(x, h * 0.5, -1.1), Vector3(0.33, h, 0.41), mats.beton)
		v.boite(labo, Vector3(x, 0.45, -1.08), Vector3(1.42, 0.9, 0.39), mats.beton)
		if i < 4:
			v.boite(labo, Vector3(x, 3.54, -1.13), Vector3(1.45, 0.38, 0.45), mats.beton)
		else:
			var debris := v.boite(labo, Vector3(x, 0.19, -0.23), Vector3(0.76, 0.32, 0.47), mats.pierre)
			debris.rotation.y = i * 0.53
		v.barre(labo, Vector3(x, 0.44, -0.08), Vector3(x, 1.74, -0.08), 0.041, mats.zinc)
	v.boite(labo, Vector3(-2.1, 1.35, -2.5), Vector3(4.8, 2.7, 0.32), mats.noir)
	_panneau(ceraf, Vector3(2.82, 1.79, -4.58), "ZA DU CERAF", 1.66, -PI / 3.0)
	v.boite(ceraf, Vector3(2.86, 0.59, -2.38), Vector3(0.26, 1.18, 0.32), mats.zinc)
	v.boite(ceraf, Vector3(2.86, 1.018, -2.203), Vector3(0.185, 0.13, 0.028), mats.ambre)


func _tilleuls(soft: bool) -> void:
	tilleuls = v.groupe(self)
	_lampadaire(tilleuls, 3.44, -7.9, true)
	_lampadaire(tilleuls, -5.46, -20.4, false, not soft)
	_panneau(tilleuls, Vector3(2.87, 2.04, -1.35), "Les Tilleuls", 1.65, -PI / 4.0)
	for z in haie_positions:
		v.boite(tilleuls, Vector3(3.77, 0.61, z), Vector3(0.84, 1.28, 2.34), mats.haie)
		v.boule(tilleuls, Vector3(3.81, 1.18, z), Vector3(1.09, 0.54, 2.46), mats.vert)
	v.boite(tilleuls, Vector3(4.05, 0.075, -20.88), Vector3(3.45, 0.17, 6.9), mats.trottoir)
	v.boite(tilleuls, Vector3(5.17, 0.15, -23.7), Vector3(2.14, 0.28, 1.73), mats.pierre)
	var maison := v.groupe(tilleuls, PORTE)
	v.boite(maison, Vector3(2.1, 2.68, -3.29), Vector3(10.25, 5.36, 6.48), mats.platre)
	v.boite(maison, Vector3(2.1, 0.43, -0.04), Vector3(10.37, 0.86, 0.19), mats.pierre)
	v.boite(maison, Vector3(2.1, 3.02, 0.02), Vector3(10.36, 0.14, 0.14), mats.pierre)
	for signe in [-1.0, 1.0]:
		var pan := v.boite(maison, Vector3(2.1, 6.19, -3.29 + signe * 1.8),
			Vector3(10.85, 0.22, 4.12), mats.toit)
		pan.rotation.x = signe * 0.446
	v.boite(maison, Vector3(4.95, 6.83, -3.93), Vector3(0.78, 1.74, 0.62), mats.pierre)
	v.boite(maison, Vector3(4.95, 7.74, -3.93), Vector3(0.92, 0.16, 0.76), mats.toit)
	for p: Vector2 in [Vector2(-1.86, 1.39), Vector2(2.51, 1.39), Vector2(5.75, 1.39),
			Vector2(-1.86, 4.15), Vector2(1.04, 4.15), Vector2(5.75, 4.15)]:
		var baie := Vector3(p.x, p.y, 0.02)
		_fenetre(maison, baie, Vector2(1.31, 1.27), true)
		v.boite(maison, baie + Vector3(0, 0.69, 0.122), Vector3(1.48, 0.15, 0.19), mats.store)
		volets.append(v.boite(maison, baie + Vector3(0, 0.65, 0.144), Vector3(1.32, 1.29, 0.064), mats.store))
	volets_bas(0.0)
	v.boite(maison, Vector3(0, 1.09, 0.025), Vector3(1.49, 2.21, 0.18), mats.noir)
	porte_maison = v.groupe(maison, Vector3(-0.635, 0, 0.133))
	v.boite(porte_maison, Vector3(0.635, 1.07, 0), Vector3(1.27, 2.14, 0.13), mats.bois)
	v.boite(porte_maison, Vector3(1.12, 1.02, 0.085), Vector3(0.12, 0.053, 0.054), mats.zinc)
	v.boite(maison, Vector3(0, 2.52, 0.56), Vector3(2.39, 0.16, 1.3), mats.toit)
	lampe_perron = v.groupe(maison, Vector3(0.0, 2.34, 0.64))
	v.boite(lampe_perron, Vector3.ZERO, Vector3(0.29, 0.115, 0.22), mats.ambre)
	v.spot(lampe_perron, Vector3(0, -0.07, 0), Vector3(0.2, -2.25, 1.45),
		"ffce9f", 5.0, 6.4, 65.0, not soft)
	v.boule(maison, Vector3(-1.21, 2.77, 0.18), Vector3(0.24, 0.14, 0.24), mats.zinc)
	camera_facade = v.groupe(maison, Vector3(-1.21, 2.7, 0.21))
	v.boule(camera_facade, Vector3.ZERO, Vector3(0.18, 0.17, 0.18), mats.noir)
	v.boule(camera_facade, Vector3(0, 0, -0.084), Vector3(0.075, 0.075, 0.065), mats.vitre)
	v.boite(maison, Vector3(0.99, 1.25, 0.106), Vector3(0.28, 0.38, 0.073), mats.noir)
	sonnette = v.groupe(maison, Vector3(0.99, 1.29, 0.153))
	v.boite(sonnette, Vector3.ZERO, Vector3(0.24, 0.09, 0.021), mats.vert_ecran)
	v.omni(sonnette, Vector3(0, 0, 0.1), "b1f1d4", 0.43, 1.12)
	v.boite(sonnette, Vector3(0, 0.28, 0.015), Vector3(0.44, 0.19, 0.045), mats.noir)
	nom_sonnette = v.texte(sonnette, Vector3(0, 0.28, 0.045), "", 0.059, "b1f1d4")
	sonnette.hide()
	_clovis(maison)


func _clovis(maison: Node3D) -> void:
	var statue := v.groupe(maison, Vector3(2.47, -0.12, 3.04))
	statue.rotation.y = 0.27
	v.boite(statue, Vector3(0, 0.095, 0), Vector3(0.86, 0.19, 0.56), mats.beton)
	v.texte(statue, Vector3(0, 0.093, 0.285), "CLOVIS", 0.082, "c5c7bd")
	v.boule(statue, Vector3(0, 0.65, 0), Vector3(0.35, 0.44, 0.73), mats.beton)
	v.barre(statue, Vector3(0, 0.67, 0.25), Vector3(0.04, 0.52, 0.95), 0.104, mats.beton)
	v.barre(statue, Vector3(0, 0.7, -0.21), Vector3(0, 1.075, -0.38), 0.162, mats.beton)
	v.boule(statue, Vector3(0, 1.075, -0.48), Vector3(0.23, 0.2, 0.4), mats.beton)
	for s in [-1.0, 1.0]:
		v.barre(statue, Vector3(s * 0.13, 0.6, 0.02), Vector3(s * 0.22, 0.19, -0.11), 0.136, mats.beton)
		v.barre(statue, Vector3(s * 0.12, 0.78, -0.19), Vector3(s * 0.2, 0.64, -0.49), 0.069, mats.beton)


func _vestibule() -> void:
	interieur = v.groupe(self, Vector3(0, 0, 34))
	var centre := v.groupe(interieur, Vector3(0, 0, 0))
	v.boite(centre, Vector3(0, -0.09, 0), Vector3(6, 0.18, 7), mats.bois)
	v.boite(centre, Vector3(0, 1.5, -2.6), Vector3(6, 3, 0.2), mats.platre)
	v.boite(centre, Vector3(-2.27, 1.5, 0), Vector3(0.2, 3, 6), mats.platre)
	v.spot(centre, Vector3(-0.75, 2.45, 0.47), Vector3(0.75, 0, -1.55), "ffce9e", 4.8, 7.0, 56.0)
	v.boite(centre, Vector3(0, 0.47, -1.53), Vector3(2.1, 0.95, 0.67), mats.bois)
	var panier := v.groupe(centre, Vector3(0, 1.015, -1.48))
	v.boite(panier, Vector3.ZERO, Vector3(0.61, 0.095, 0.39), mats.beton)
	for s in [-1.0, 1.0]:
		v.boite(panier, Vector3(0, 0.09, s * 0.185), Vector3(0.65, 0.19, 0.059), mats.pierre)
		v.boite(panier, Vector3(s * 0.308, 0.09, 0), Vector3(0.061, 0.19, 0.39), mats.pierre)
	telephone = v.groupe(centre, Vector3(0, 1.82, -1.47))
	v.boite(telephone, Vector3.ZERO, Vector3(0.16, 0.033, 0.29), mats.noir)
	v.boite(telephone, Vector3(0, 0.02, 0), Vector3(0.143, 0.012, 0.27), mats.vitre)


func secteur(nom: String) -> void:
	ville.visible = nom == "ville"
	campagne.visible = nom in ["ceraf", "campagne", "tilleuls"]
	ceraf.visible = nom == "ceraf"
	tilleuls.visible = nom == "tilleuls"
	interieur.visible = nom == "interieur"


func rouler(distance: float) -> void:
	for i in range(defile.size()):
		defile[i].position.z = 12.0 - fposmod(12.0 * i - distance, 72.0)
	_defiler_marquage(distance)


func rouler_campagne(distance: float) -> void:
	for i in range(arbres.size()):
		arbres[i].position.z = 14.0 - fposmod(6.1 * i - distance, 85.4)
	_defiler_marquage(distance)


func _defiler_marquage(distance: float) -> void:
	var offset := fposmod(distance, 5.0)
	for i in range(marquage.size()):
		marquage[i].position.z = -85.0 + 5.0 * i + offset


func volets_bas(fraction: float) -> void:
	for volet in volets:
		volet.visible = fraction > 0.001
		volet.scale.y = maxf(0.002, 1.29 * fraction)
	for i in range(volets.size()):
		var centre := 1.39 if i < 3 else 4.15
		volets[i].position.y = centre + 0.65 - 0.645 * fraction


func suivre(joueur: Vector3) -> void:
	camera_facade.look_at(joueur + Vector3(0, 0.2, 0))
