extends RefCounted
## Primitives communes à la carrosserie et à la rue. Un mètre par unité.

const COUCHE_REFLET := 1 << 1

var cube := BoxMesh.new()
var sphere := SphereMesh.new()
var cylindre := CylinderMesh.new()

func _init() -> void:
	sphere.radial_segments = 10
	sphere.rings = 5
	cylindre.radial_segments = 10
	cylindre.rings = 0


func mat(couleur: String, rugosite := 0.82, emission := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(couleur)
	m.roughness = rugosite
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = Color(couleur)
		m.emission_energy_multiplier = emission
	return m


func groupe(parent: Node3D, p := Vector3.ZERO) -> Node3D:
	var objet := Node3D.new()
	parent.add_child(objet)
	objet.position = p
	return objet


func forme(parent: Node3D, mesh: Mesh, p: Vector3, taille: Vector3, m: Material) -> MeshInstance3D:
	var objet := MeshInstance3D.new()
	objet.mesh = mesh
	objet.material_override = m
	parent.add_child(objet)
	objet.position = p
	objet.scale = taille
	return objet


func boite(parent: Node3D, p: Vector3, taille: Vector3, m: Material) -> MeshInstance3D:
	return forme(parent, cube, p, taille, m)


func boule(parent: Node3D, p: Vector3, taille: Vector3, m: Material) -> MeshInstance3D:
	return forme(parent, sphere, p, taille, m)


func tube(parent: Node3D, p: Vector3, taille: Vector3, m: Material) -> MeshInstance3D:
	return forme(parent, cylindre, p, taille, m)


func barre(parent: Node3D, a: Vector3, b: Vector3, largeur: float, m: Material) -> MeshInstance3D:
	var objet := boite(parent, (a + b) * 0.5, Vector3(largeur, largeur, a.distance_to(b)), m)
	var haut := Vector3.FORWARD if (b - a).cross(Vector3.UP).is_zero_approx() else Vector3.UP
	objet.look_at(parent.to_global(b), haut)
	return objet


func texte(parent: Node3D, p: Vector3, contenu: String, largeur: float, couleur: String) -> Label3D:
	var objet := Label3D.new()
	objet.text = contenu
	objet.font_size = 48
	objet.outline_size = 0
	objet.pixel_size = largeur / 48.0
	objet.modulate = Color(couleur)
	objet.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	objet.double_sided = false
	objet.shaded = false
	parent.add_child(objet)
	objet.position = p
	return objet


func spot(parent: Node3D, p: Vector3, vise: Vector3, couleur: String, energie: float,
		portee: float, angle: float, ombres := false) -> SpotLight3D:
	var lampe := SpotLight3D.new()
	lampe.light_color = Color(couleur)
	lampe.light_energy = energie
	lampe.spot_range = portee
	lampe.spot_angle = angle
	lampe.shadow_enabled = ombres
	parent.add_child(lampe)
	lampe.position = p
	var haut := Vector3.FORWARD if is_zero_approx((vise - p).cross(Vector3.UP).length()) else Vector3.UP
	lampe.look_at(parent.to_global(vise), haut)
	return lampe


func omni(parent: Node3D, p: Vector3, couleur: String, energie: float, portee: float) -> OmniLight3D:
	var lampe := OmniLight3D.new()
	lampe.light_color = Color(couleur)
	lampe.light_energy = energie
	lampe.omni_range = portee
	parent.add_child(lampe)
	lampe.position = p
	return lampe
