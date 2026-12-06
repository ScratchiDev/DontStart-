extends CanvasLayer

const PLUIE = preload("res://shaders/prologue_pluie.gdshader")
const CLAIR := Color("eee9dc")
const DOUX := Color("b4c9d2")
const AMBRE := Color("ffcc88")

var racine: Control
var pluie: ShaderMaterial
var fondu: ColorRect
var carte: Label
var note: Label
var aide: Label
var repere: Label
var mobile: PanelContainer
var mobile_titre: Label
var mobile_texte: Label
var commandes: HBoxContainer
var menu: PanelContainer
var lignes_menu: VBoxContainer
var choix: PanelContainer
var rangee_choix: HBoxContainer
var pause: PanelContainer
var options: OptionsPanel
var ecran_options: ColorRect


func construire() -> void:
	racine = Control.new()
	racine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(racine)
	racine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var averses := _voile(Color.WHITE)
	pluie = ShaderMaterial.new()
	pluie.shader = PLUIE
	averses.material = pluie
	fondu = _voile(Color(0, 0, 0, 0))
	repere = _etiquette("·", 16, DOUX)
	_poser(repere, Vector2(0.5, 0.5), Rect2(-5, -10, 10, 20))
	repere.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	repere.hide()

	carte = _etiquette("", 39, CLAIR, true)
	_poser(carte, Vector2(0.5, 0.5), Rect2(-250, -26, 500, 52))
	carte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	carte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	note = _etiquette("", 17, CLAIR, true)
	_poser(note, Vector2(0.5, 1), Rect2(-300, -75, 600, 36))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_shadow_color", Color.BLACK)
	note.add_theme_constant_override("shadow_offset_x", 1)
	note.add_theme_constant_override("shadow_offset_y", 2)

	aide = _etiquette("", 12, DOUX)
	_poser(aide, Vector2(1, 1), Rect2(-415, -32, 397, 26))
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	aide.add_theme_color_override("font_shadow_color", Color.BLACK)
	aide.add_theme_constant_override("shadow_offset_y", 2)

	mobile = _panneau(Rect2(-231, -174, 212, 128), Vector2.ONE, 0.95)
	var mobile_colonne := _colonne(mobile)
	mobile_titre = _etiquette("", 13, AMBRE, true)
	mobile_colonne.add_child(mobile_titre)
	mobile_texte = _etiquette("", 16, CLAIR)
	mobile_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mobile_texte.custom_minimum_size = Vector2(185, 58)
	mobile_colonne.add_child(mobile_texte)
	commandes = HBoxContainer.new()
	mobile_colonne.add_child(commandes)
	mobile.hide()

	menu = _panneau(Rect2(28, -135, 210, 233), Vector2(0, 0.5), 0.93)
	lignes_menu = _colonne(menu, 4)
	lignes_menu.add_child(_etiquette("DON'T PLAY", 35, CLAIR, true))
	var separateur := HSeparator.new()
	lignes_menu.add_child(separateur)
	menu.hide()

	choix = _panneau(Rect2(-241, -114, 482, 85), Vector2(0.5, 1), 0.95)
	var choix_lignes := _colonne(choix, 4)
	rangee_choix = HBoxContainer.new()
	rangee_choix.add_theme_constant_override("separation", 10)
	choix_lignes.add_child(rangee_choix)
	var explication := _etiquette("Tu joues le cadet de 16 ans. L’autre part à une fête.", 14, DOUX)
	explication.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	choix_lignes.add_child(explication)
	choix.hide()

	ecran_options = _voile(Color(0.023, 0.036, 0.047, 0.95))
	ecran_options.mouse_filter = Control.MOUSE_FILTER_STOP
	options = OptionsPanel.new()
	ecran_options.add_child(options)
	options.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ecran_options.hide()

	pause = _panneau(Rect2(-131, -67, 262, 134), Vector2(0.5, 0.5), 0.985)
	pause.hide()


func _voile(couleur: Color) -> ColorRect:
	var objet := ColorRect.new()
	objet.color = couleur
	objet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	racine.add_child(objet)
	objet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return objet


func _poser(objet: Control, ancre: Vector2, rect: Rect2) -> void:
	racine.add_child(objet)
	objet.anchor_left = ancre.x
	objet.anchor_right = ancre.x
	objet.anchor_top = ancre.y
	objet.anchor_bottom = ancre.y
	objet.offset_left = rect.position.x
	objet.offset_top = rect.position.y
	objet.offset_right = rect.end.x
	objet.offset_bottom = rect.end.y


func _style(couleur: Color, bord: Color, marge: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = couleur
	style.border_color = bord
	style.border_width_left = 2
	style.content_margin_left = marge
	style.content_margin_right = marge
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func _panneau(rect: Rect2, ancre: Vector2, opacite: float) -> PanelContainer:
	var panneau := PanelContainer.new()
	panneau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panneau.add_theme_stylebox_override("panel", _style(Color(0.025, 0.045, 0.059, opacite),
		Color("829da6"), 12))
	_poser(panneau, ancre, rect)
	return panneau


func _colonne(parent: Container, separation := 5) -> VBoxContainer:
	var pile := VBoxContainer.new()
	pile.add_theme_constant_override("separation", separation)
	parent.add_child(pile)
	return pile


func _etiquette(texte: String, taille: int, couleur: Color, gras := false) -> Label:
	var l := Label.new()
	l.text = texte
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", UiStyle.sans_semi() if gras else UiStyle.sans())
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	return l


func bouton(parent: Container, texte: String, action: Callable, aligner := false) -> Button:
	var b := Button.new()
	b.text = texte
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT if aligner else HORIZONTAL_ALIGNMENT_CENTER
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", UiStyle.sans_semi())
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", CLAIR)
	b.add_theme_color_override("font_hover_color", AMBRE)
	b.add_theme_color_override("font_pressed_color", AMBRE)
	b.add_theme_stylebox_override("normal", _style(Color("14252f"), Color.TRANSPARENT, 8))
	b.add_theme_stylebox_override("hover", _style(Color("263943"), AMBRE, 8))
	b.add_theme_stylebox_override("pressed", _style(Color("293d48"), AMBRE, 8))
	var focus := _style(Color.TRANSPARENT, AMBRE, 8)
	focus.draw_center = false
	b.add_theme_stylebox_override("focus", focus)
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func effacer_reponses() -> void:
	for enfant in commandes.get_children():
		commandes.remove_child(enfant)
		enfant.queue_free()


func message(qui: String, contenu: String) -> void:
	mobile_titre.text = qui
	mobile_texte.text = contenu
	mobile.show()


func noir(alpha: float) -> void:
	fondu.color.a = clampf(alpha, 0.0, 1.0)
