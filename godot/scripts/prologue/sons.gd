extends Node
## Boucles locales. La panne coupe le moteur et les essuie-glaces, en laissant la pluie jouer.

var pluie: AudioStreamPlayer
var toit: AudioStreamPlayer
var moteur: AudioStreamPlayer
var musique: AudioStreamPlayer
var essuie: AudioStreamPlayer
var actif := true
var effets_actifs := true


func construire() -> void:
	pluie = Sfx.loop("rain_loop", -22.0, Vector3.INF, self) as AudioStreamPlayer
	toit = Sfx.loop("rain_roof", -24.0, Vector3.INF, self) as AudioStreamPlayer
	moteur = _joueur(_synthese("moteur", 2.0, true), -20.0)
	musique = _joueur(_synthese("musique", 4.0, true), -27.0)
	essuie = _joueur(_synthese("essuie", 2.6, true), -31.0)


func ambiance(dehors: bool, roule: bool, ecouteurs := false) -> void:
	pluie.volume_db = -11.5 if dehors else -24.0
	toit.volume_db = -62.0 if dehors else -23.0
	moteur.volume_db = -22.0 if roule else -33.0
	essuie.volume_db = -29.0 if roule else -44.0
	_boucle(moteur, actif)
	_boucle(essuie, actif)
	_boucle(musique, ecouteurs and actif)


func courant(en_marche: bool) -> void:
	actif = en_marche
	_boucle(moteur, en_marche)
	_boucle(essuie, en_marche)


func tout_arreter() -> void:
	for lecteur in [pluie, toit, moteur, musique, essuie]:
		lecteur.stop()


func effet(nom: String, db: float, hauteur := 1.0) -> void:
	if effets_actifs:
		Sfx.play(nom, db, hauteur)


func effet_3d(nom: String, position_son: Vector3, db: float) -> void:
	if effets_actifs:
		Sfx.play_at(nom, position_son, db)


func bip(type: String) -> void:
	if not effets_actifs:
		return
	var lecteur := AudioStreamPlayer.new()
	lecteur.stream = _synthese(type, 0.32)
	lecteur.volume_db = -15.0
	add_child(lecteur)
	lecteur.finished.connect(lecteur.queue_free)
	lecteur.play()


func _boucle(lecteur: AudioStreamPlayer, marche: bool) -> void:
	if marche and not lecteur.playing:
		lecteur.play()
	elif not marche:
		lecteur.stop()


func _joueur(flux: AudioStream, db: float) -> AudioStreamPlayer:
	var lecteur := AudioStreamPlayer.new()
	lecteur.bus = &"Ambiance"
	lecteur.stream = flux
	lecteur.volume_db = db
	add_child(lecteur)
	return lecteur


func _synthese(type: String, duree: float, boucle := false) -> AudioStreamWAV:
	const TAUX := 16000
	var taille := int(duree * TAUX)
	var echantillons := PackedByteArray()
	echantillons.resize(taille * 2)
	var notes := [220.0, 261.625, 329.63, 293.665, 220.0, 196.0, 261.625, 0.0]
	var rng := RandomNumberGenerator.new()
	rng.seed = 312
	var filtre := 0.0
	for i in range(taille):
		var t := float(i) / TAUX
		var y := 0.0
		match type:
			"moteur":
				y = (sin(TAU * 48.0 * t) * 0.54 + sin(TAU * 97.0 * t) * 0.18) * (0.77 + 0.15 * cos(TAU * t))
			"essuie":
				var enveloppe := maxf(0.0, 1.0 - absf(t - 0.45) * 3.4)
				enveloppe += maxf(0.0, 1.0 - absf(t - 1.35) * 2.8)
				filtre = lerpf(filtre, rng.randf_range(-1.0, 1.0), 0.24)
				y = filtre * enveloppe * 0.48
			"musique":
				var phase := fposmod(t, 0.5)
				var freq: float = notes[int(t * 2.0)]
				y = (sin(TAU * freq * phase) + 0.17 * sin(TAU * freq * 2.0 * phase)) * exp(-phase * 7.0)
				y *= minf(1.0, phase * 70.0) * 0.25
			_:
				var freq := 740.0 if type == "telephone" else 520.0
				y = (sin(TAU * freq * t) + 0.33 * sin(TAU * 1.5 * freq * t)) * exp(-t * 13.5)
				y *= minf(1.0, t * 450.0) * 0.41
		echantillons.encode_s16(i * 2, int(clampf(y, -1.0, 1.0) * 30000.0))
	var flux := AudioStreamWAV.new()
	flux.format = AudioStreamWAV.FORMAT_16_BITS
	flux.mix_rate = TAUX
	flux.data = echantillons
	if boucle:
		flux.loop_mode = AudioStreamWAV.LOOP_FORWARD
		flux.loop_end = taille
	return flux
