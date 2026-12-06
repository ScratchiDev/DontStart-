#Requires -Version 5.1
[CmdletBinding(DefaultParameterSetName = 'Mesurer')]
param(
    [Parameter(ParameterSetName = 'Mesurer')]
    [ValidateNotNullOrEmpty()]
    [ValidatePattern('^[1-9][0-9]{2,4}x[1-9][0-9]{2,4}$')]
    [string[]]$Resolution = @('2560x1440', '1920x1080'),
    [Parameter(ParameterSetName = 'Mesurer')]
    [switch]$Fenetre,
    [Parameter(ParameterSetName = 'Mesurer')]
    [ValidateRange(0, 31)]
    [int]$IndexCarte,
    [Parameter(Mandatory = $true, ParameterSetName = 'Republier')]
    [string]$DossierResultats,
    [switch]$Publier
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'commun.ps1')
$Niveaux = [ordered]@{ basse = 'Basse'; moyenne = 'Moyenne'; elevee = 'Élevée'; ultra = 'Ultra' }
$Pieces = @('mere', 'couloir', 'sdb', 'amis', 'bureau', 'gp')
$CarteAttendue = '\bRTX\s+3070\b(?!\s+Ti\b)'
$LimiteOctets = 50000000

function Ajouter-Erreur([string]$Taille, [string]$Etape, [string]$Message) {
    Write-Host "[$Etape $Taille] $Message" -ForegroundColor Yellow
    $contexte = if ($Taille) { $Taille } else { $null }
    [void]$Resume.erreurs.Add([ordered]@{ resolution = $contexte; etape = $Etape; message = $Message })
}

function Remplacer-DansCopie([string]$Chemin, [string]$Avant, [string]$Apres) {
    $texte = [IO.File]::ReadAllText($Chemin).Replace("`r`n", "`n")
    $premier = $texte.IndexOf($Avant, [StringComparison]::Ordinal)
    if ($premier -lt 0 -or $premier -ne $texte.LastIndexOf($Avant, [StringComparison]::Ordinal)) {
        throw "Le code de $([IO.Path]::GetFileName($Chemin)) a changé. Point de mesure introuvable ou ambigu : $Avant"
    }
    Ecrire-Texte $Chemin ($texte.Replace($Avant, $Apres))
}

function Preparer-Projet {
    $archive = Join-Path $Temporaire 'jeu.tar'
    Appeler-Git -C $PcDepot archive --format=tar "--output=$archive" $Resume.commit godot
    $tar = Join-Path $env:SystemRoot 'System32\tar.exe'
    & $tar -xf $archive -C $Temporaire
    if ($LASTEXITCODE -ne 0) { throw "Extraction du projet impossible (tar : $LASTEXITCODE)." }
    Remove-Item -LiteralPath $archive

    # Le banc a déjà toutes les durées triées. La dernière est le vrai maximum de la vue.
    $banc = Join-Path $Projet 'scripts\banc.gd'
    Remplacer-DansCopie $banc '"ms": mean_ms, "gpu_ms":' '"ms": mean_ms, "ms_max": sorted[-1] if not sorted.is_empty() else 0.0, "gpu_ms":'
    Remplacer-DansCopie $banc 'largeur;hauteur;rendu")' 'largeur;hauteur;rendu;ms_max")'
    Remplacer-DansCopie $banc '%d;%d;%s" % [r.niveau' '%d;%d;%s;%.3f" % [r.niveau'
    Remplacer-DansCopie $banc 'size.x, size.y, r.rendu])' 'size.x, size.y, r.rendu, r.ms_max])'

    # Le jeu fixe le mode du banc depuis settings.cfg. Partir en fenêtre et passer en
    # plein écran uniquement si ce mode donne exactement la définition demandée.
    $jeu = Join-Path $Projet 'scripts\game.gd'
    $verification = @'
	var mesure_pc := OS.has_environment("DONTPLAY_PC_RESOLUTION")
	if mesure_pc:
		var isolat := OS.get_environment("DONTPLAY_PC_USER")
		if isolat.is_empty() or not OS.get_user_data_dir().replace("\\", "/").ends_with("/" + isolat):
			push_error("PC : dossier user:// inattendu : " + OS.get_user_data_dir())
			get_tree().set_meta("dontplay_pc_annule", true)
			get_tree().quit(2)
			return
		var pilote := RenderingServer.get_current_rendering_driver_name()
		var methode := RenderingServer.get_current_rendering_method()
		var carte := RenderingServer.get_video_adapter_name()
		print("PC_GPU=%s;%s;%s" % [pilote, methode, carte])
		var modele := RegEx.create_from_string("(?i)" + OS.get_environment("DONTPLAY_PC_CARTE"))
		if pilote != "vulkan" or methode != "forward_plus" or modele.search(carte) == null:
			push_error("PC : RTX 3070 en Vulkan Forward+ requise pour les mesures.")
			get_tree().set_meta("dontplay_pc_annule", true)
			get_tree().quit(3)
			return
'@
    $lecture = "`t_load_settings()`n`tapply_bindings()"
    Remplacer-DansCopie $jeu $lecture ($verification + "`n" + $lecture)

    $avant = "if autotest:`n`t`tfullscreen = false`n`tapply_settings()"
    $apres = @'
if autotest:
		fullscreen = false
	if mesure_pc:
		var cible := OS.get_environment("DONTPLAY_PC_RESOLUTION")
		var ecran := DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
		fullscreen = OS.get_environment("DONTPLAY_PC_FENETRE") != "1" and cible == "%dx%d" % [ecran.x, ecran.y]
		if autotest and fullscreen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	apply_settings()
'@
    Remplacer-DansCopie $jeu $avant $apres

    $avant = 'func _ready() -> void:'
    $diagnostic = @'
	if get_tree().has_meta("dontplay_pc_annule"):
		return
	if OS.has_environment("DONTPLAY_PC_RESOLUTION"):
		var taille := DisplayServer.window_get_size()
		print("PC_AFFICHAGE=%dx%d;%s" % [taille.x, taille.y, "plein_ecran" if DisplayServer.window_get_mode() >= DisplayServer.WINDOW_MODE_FULLSCREEN else "fenetre"])
'@
    $apres = $avant + "`n" + $diagnostic
    Remplacer-DansCopie (Join-Path $Projet 'scripts\main.gd') $avant $apres

    [void](Set-UserGodot 'import')
    Write-Host "Import de la copie temporaire du jeu, commit $($Resume.commit)…"
    Importer-Godot $Projet (Join-Path $Dossier 'import')
}

function Set-UserGodot([string]$Nom) {
    $userRelatif = "DontPlay-mesures/$Identifiant/$Nom"
    $reglages = @"
[application]
config/use_custom_user_dir=true
config/custom_user_dir_name="$userRelatif"

[display]
window/size/borderless=true
"@
    Ecrire-Texte (Join-Path $Projet 'override.cfg') $reglages
    return $userRelatif
}

function Trouver-NvidiaSmi {
    $commande = Get-Command nvidia-smi.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($commande) { return $commande.Source }
    foreach ($candidat in @(
        (Join-Path $env:SystemRoot 'System32\nvidia-smi.exe'),
        (Join-Path $env:ProgramFiles 'NVIDIA Corporation\NVSMI\nvidia-smi.exe')
    )) {
        if ([IO.File]::Exists($candidat)) { return $candidat }
    }
}

function Nombre([string]$Valeur) {
    [double]::Parse($Valeur, [Globalization.NumberStyles]::Float, $PcInvariant)
}

function Mesurer-Memoire($JeuProcessus, [long]$Ms) {
    $JeuProcessus.Refresh()
    if ($JeuProcessus.HasExited) { return }
    $utc = [DateTime]::UtcNow.ToString('o', $PcInvariant)
    try {
        $ram = [Math]::Round($JeuProcessus.WorkingSet64 / 1MB, 1)
        $privee = [Math]::Round($JeuProcessus.PrivateMemorySize64 / 1MB, 1)
    } catch {
        if ($JeuProcessus.HasExited) { return }
        throw
    }
    $video = $null
    if ($NvidiaSmi) {
        try {
            $releve = Lancer-Processus -Exe $NvidiaSmi -Arguments @(
                '--query-gpu=index,name,memory.used,memory.total', '--format=csv,noheader,nounits'
            ) -DelaiSecondes 3
            if (-not $releve.DelaiDepasse -and $releve.Code -eq 0) {
                $video = $releve.Sortie -split '\r?\n' |
                    Where-Object { $_ -match "^\s*\d+,[^,]*$CarteAttendue[^,]*,\s*\d+\s*,\s*\d+\s*$" } |
                    Select-Object -First 1
            }
            if (-not $video -and -not [IO.File]::Exists($JournalNvidia)) {
                Ecrire-Texte $JournalNvidia ("Code : {0}, délai dépassé : {1}`n{2}`n{3}" -f $releve.Code, $releve.DelaiDepasse, $releve.Sortie, $releve.Erreurs)
            }
        } catch {
            if (-not [IO.File]::Exists($JournalNvidia)) { Ecrire-Texte $JournalNvidia $_.Exception.Message }
        }
    }
    $index = $null
    $utilisee = $null
    $totale = $null
    if ($video) {
        $champs = $video.Split(',')
        $index = $champs[0].Trim()
        $utilisee = $champs[2].Trim()
        $totale = $champs[3].Trim()
    }
    $ligne = [string]::Format($PcInvariant, "{0};{1};{2};{3:F1};{4:F1};{5};{6};{7}`n",
        @($utc, $Ms, $JeuProcessus.Id, $ram, $privee, $index, $utilisee, $totale))
    [IO.File]::AppendAllText($FichierMemoire, $ligne, $PcUtf8)
}

function Lire-Memoire($Etape) {
    $lignes = @(Import-Csv -LiteralPath $FichierMemoire -Delimiter ';' -Encoding UTF8)
    $Etape.mem_echantillons = $lignes.Count
    if ($lignes.Count) {
        $Etape.ram_residente_max_mio = ($lignes | ForEach-Object { Nombre $_.ram_residente_mio } | Measure-Object -Maximum).Maximum
        $Etape.ram_privee_max_mio = ($lignes | ForEach-Object { Nombre $_.ram_privee_mio } | Measure-Object -Maximum).Maximum
    }
    $vram = @($lignes | Where-Object { $_.vram_carte_mio } | ForEach-Object { Nombre $_.vram_carte_mio })
    if ($vram.Count) {
        $Etape.vram_carte_max_mio = ($vram | Measure-Object -Maximum).Maximum
        $Etape.vram_carte_total_mio = ($lignes | Where-Object { $_.vram_total_mio } |
            ForEach-Object { Nombre $_.vram_total_mio } | Measure-Object -Maximum).Maximum
    }
    $Etape.nvidia_smi = if (-not $NvidiaSmi) { 'absent' }
        elseif (-not $vram.Count) { 'indisponible' }
        elseif ($vram.Count -lt $lignes.Count) { 'partiel' }
        else { 'ok' }
}

function Convertir-Captures([string]$Source, [string]$Cible, [string]$Taille, [string]$Nom) {
    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    $encodeur = [System.Drawing.Imaging.EncoderParameters]::new(1)
    $encodeur.Param[0] = [System.Drawing.Imaging.EncoderParameter]::new([System.Drawing.Imaging.Encoder]::Quality, [long]90)
    $reussies = 0
    try {
        foreach ($png in Get-ChildItem -LiteralPath $Source -File -Filter '*.png') {
            $image = $null
            $jpg = Join-Path $Cible ($png.BaseName + '.jpg')
            try {
                $image = [System.Drawing.Image]::FromFile($png.FullName)
                $dimensions = "$($image.Width)x$($image.Height)"
                if ($Nom -eq 'apercus' -and $dimensions -ne $Taille) {
                    Ajouter-Erreur $Taille $Nom "Capture $($png.Name) en $dimensions, attendu $Taille."
                }
                $image.Save($jpg, $codec, $encodeur)
                $reussies++
            } catch {
                Remove-Item -LiteralPath $jpg -Force -ErrorAction SilentlyContinue
                Ajouter-Erreur $Taille $Nom "Conversion JPEG de $($png.Name) impossible. $($_.Exception.Message)"
            } finally {
                if ($image) { $image.Dispose() }
            }
        }
    } finally {
        $encodeur.Dispose()
    }
    return $reussies
}

function Lire-Banc([string]$UserDir, [string]$Cible, [string]$Taille, $Etape, [bool]$AffichageValide) {
    foreach ($nom in @('banc.txt', 'banc.csv')) {
        $original = Join-Path $UserDir $nom
        if ([IO.File]::Exists($original)) {
            Copy-Item -LiteralPath $original -Destination (Join-Path $Cible $nom)
        } else {
            Ajouter-Erreur $Taille 'banc' "Rapport manquant dans user:// : $nom."
        }
    }
    $csv = Join-Path $Cible 'banc.csv'
    if (-not [IO.File]::Exists($csv)) { return }
    $lignes = @(Import-Csv -LiteralPath $csv -Delimiter ';' -Encoding UTF8)
    if ($lignes.Count -ne 48) { throw "Le banc a produit $($lignes.Count) vues sur 48." }
    if (-not $AffichageValide) { return }
    $vues = foreach ($piece in $Pieces) { "${piece}_jour"; "${piece}_nuit" }
    foreach ($cle in $Niveaux.Keys) {
        $niveau = $Niveaux[$cle]
        $groupe = @($lignes | Where-Object { $_.niveau -ceq $niveau })
        $invalides = @($groupe | Where-Object {
            $_.effectif -cne $niveau -or "$($_.largeur)x$($_.hauteur)" -ne $Taille -or [int]$_.images -lt 30
        })
        if ($groupe.Count -ne 12 -or $invalides.Count -or (Compare-Object $vues @($groupe.vue))) {
            Ajouter-Erreur $Taille 'banc' "Vues, résolution, qualité effective ou nombre d'images invalides pour $niveau."
            continue
        }
        # banc.txt emploie la moyenne harmonique des vues. Le CSV arrondit chaque i/s à 0,1.
        $reciproques = $groupe | ForEach-Object { 1.0 / [Math]::Max((Nombre $_.ips_moy), 0.001) }
        $ips = 12.0 / ($reciproques | Measure-Object -Sum).Sum
        $Etape.niveaux[$cle] = [ordered]@{
            ips_moy = [Math]::Round($ips, 1)
            ips_1pc_bas = ($groupe | ForEach-Object { Nombre $_.ips_1pc_bas } | Measure-Object -Minimum).Minimum
            image_max_ms = ($groupe | ForEach-Object { Nombre $_.ms_max } | Measure-Object -Maximum).Maximum
            vram_godot_max_mio = ($groupe | ForEach-Object { Nombre $_.video_mo } | Measure-Object -Maximum).Maximum
            ram_godot_max_mio = ($groupe | ForEach-Object { Nombre $_.memoire_mo } | Measure-Object -Maximum).Maximum
        }
    }
}

function Etape-Neuve([string]$Nom) {
    $etape = [ordered]@{
        etat = 'non_lance'; code_sortie = $null; delai_depasse = $false; secondes = $null
        carte = $null; mode = $null; resolution_mesuree = $null
    }
    if ($Nom -eq 'banc') {
        $etape.niveaux = [ordered]@{ basse = $null; moyenne = $null; elevee = $null; ultra = $null }
    } else {
        $etape.jpeg = 0
    }
    if ($Nom -eq 'autotest') {
        $etape.mem_echantillons = 0
        $etape.ram_residente_max_mio = $null
        $etape.ram_privee_max_mio = $null
        $etape.nvidia_smi = 'non_lance'
        $etape.vram_carte_max_mio = $null
        $etape.vram_carte_total_mio = $null
    }
    return $etape
}

function Executer-Etape([string]$Nom, [string]$Taille, $Etape, [int]$Delai) {
    $initial = $Resume.erreurs.Count
    $Etape.etat = 'echec'
    $cible = Join-Path (Join-Path $Dossier $Taille) $Nom
    $captures = Join-Path $Temporaire "$Taille-$Nom-png"
    $FichierMemoire = Join-Path $cible 'memoire.csv'
    $JournalNvidia = Join-Path $cible 'nvidia-smi.log'
    $total = 0
    try {
        Nouveau-Dossier $cible
        $userRelatif = Set-UserGodot "$Taille-$Nom"
        $userDir = Join-Path $AppData $userRelatif
        $journal = Join-Path $cible 'console'
        $arguments = @('--path', $Projet, '--rendering-method', 'forward_plus', '--rendering-driver', 'vulkan',
            '--windowed', '--resolution', $Taille, '--log-file', "$journal.godot.log")
        $arguments += $ArgumentsCarte
        $arguments += '--'
        if ($Nom -eq 'banc') {
            $arguments += '--banc'
        } else {
            Nouveau-Dossier $captures
            $arguments += @('--autotest', '--qualite=ultra', "--shots=$($captures.Replace('\', '/'))")
            if ($Nom -eq 'apercus') { $arguments += '--preview=' + ($Pieces -join ',') }
        }
        $echantillon = $null
        if ($Nom -eq 'autotest') {
            Ecrire-Texte $FichierMemoire "utc;elapsed_ms;pid;ram_residente_mio;ram_privee_mio;gpu_index;vram_carte_mio;vram_total_mio`n"
            $echantillon = ${function:Mesurer-Memoire}
        }
        Write-Host "[$Taille] $Nom en cours…"
        $run = Lancer-Processus -Exe $PcGodot -Arguments $arguments -DelaiSecondes $Delai -Journal $journal -Echantillonner $echantillon -Environnement @{
            DONTPLAY_PC_USER = $userRelatif; DONTPLAY_PC_RESOLUTION = $Taille
            DONTPLAY_PC_FENETRE = [string][int]$Fenetre.IsPresent; DONTPLAY_PC_CARTE = $CarteAttendue
        }
        $Etape.code_sortie = $run.Code
        $Etape.delai_depasse = $run.DelaiDepasse
        $Etape.secondes = $run.Secondes
        if ($run.DelaiDepasse) { Ajouter-Erreur $Taille $Nom "Temps limite de $Delai s dépassé." }
        elseif ($run.Code -ne 0) { Ajouter-Erreur $Taille $Nom "Godot a quitté avec le code $($run.Code)." }

        $texte = $run.Sortie + "`n" + $run.Erreurs
        if ([IO.File]::Exists("$journal.godot.log")) { $texte += "`n" + [IO.File]::ReadAllText("$journal.godot.log") }
        $texte = Sans-Couleurs $texte
        $gpuValide = $false
        if ($texte -match '(?m)^PC_GPU=([^;\r\n]*);([^;\r\n]*);([^\r\n]+)') {
            $pilote = $Matches[1]
            $methode = $Matches[2]
            $Etape.carte = $Matches[3].Trim()
            $gpuValide = $pilote -eq 'vulkan' -and $methode -eq 'forward_plus' -and $Etape.carte -match $CarteAttendue
        } elseif ($texte -match '(?m)^[ \t]*[^\r\n]+? - Using Device #\d+:[ \t]*([^\r\n]+)') {
            $Etape.carte = $Matches[1].Trim()
        }
        if ($Etape.carte -and -not $Resume.carte) { $Resume.carte = $Etape.carte }
        if (-not $gpuValide) { Ajouter-Erreur $Taille $Nom 'RTX 3070 en Vulkan Forward+ non confirmée. Voir les journaux de cette étape.' }
        if ($texte -match '(?m)^PC_AFFICHAGE=(\d+x\d+);(plein_ecran|fenetre)\s*$') {
            $Etape.resolution_mesuree = $Matches[1]
            $Etape.mode = $Matches[2]
        }
        if ($Etape.resolution_mesuree -ne $Taille) {
            Ajouter-Erreur $Taille $Nom "Taille de fenêtre relevée : $($Etape.resolution_mesuree). Attendu : $Taille."
        }
        $messages = @($texte -split '\r?\n' | Where-Object {
            $_ -match '^\s*(?:(?:SCRIPT ERROR|ERROR|Parse Error):|VÉRIF .* ÉCHEC\b)'
        } | ForEach-Object { $_.Trim() } | Select-Object -Unique)
        foreach ($message in ($messages | Select-Object -First 25)) { Ajouter-Erreur $Taille $Nom $message }
        if ($messages.Count -gt 25) {
            Ajouter-Erreur $Taille $Nom "$($messages.Count - 25) autres messages d'erreur figurent dans les journaux."
        }
        if ($Nom -eq 'banc') {
            if ($texte -notmatch '(?m)^BANC FINI · 48 vues\b') { Ajouter-Erreur $Taille $Nom 'Fin normale du banc (48 vues) absente du journal.' }
            Lire-Banc $userDir $cible $Taille $Etape ($gpuValide -and $Etape.resolution_mesuree -eq $Taille)
        } else {
            if ($texte -notmatch '(?m)^QUALITÉ effective Ultra .*carte graphique · net\)\s*$') {
                Ajouter-Erreur $Taille $Nom 'Le préréglage Ultra en rendu net sur carte graphique est absent du journal.'
            }
            if ($texte -notmatch '(?m)^AUTOTEST OK\s*$') { Ajouter-Erreur $Taille $Nom 'Fin normale AUTOTEST OK absente du journal.' }
        }
    } catch {
        Ajouter-Erreur $Taille $Nom $_.Exception.Message
    } finally {
        if ($Nom -ne 'banc' -and [IO.Directory]::Exists($captures)) {
            try {
                $total = Convertir-Captures $captures $cible $Taille $Nom
                $Etape.jpeg = $total
                if (($Nom -eq 'apercus' -and $total -ne 36) -or $total -eq 0) {
                    Ajouter-Erreur $Taille $Nom "Nombre de JPEG incomplet : $total."
                }
            } catch { Ajouter-Erreur $Taille $Nom $_.Exception.Message }
        }
        if ($Nom -eq 'autotest' -and [IO.File]::Exists($FichierMemoire)) {
            try {
                Lire-Memoire $Etape
                if (-not $Etape.mem_echantillons) { Ajouter-Erreur $Taille $Nom 'Aucun relevé de mémoire du processus.' }
            } catch { Ajouter-Erreur $Taille $Nom $_.Exception.Message }
        }
    }
    if ($Resume.erreurs.Count -eq $initial) { $Etape.etat = 'ok' }
}

function Publier-Resultats([string]$Source, [string]$Id) {
    $branche = 'refs/heads/pc-resultats'
    $reference = & $Git -C $PcDepot ls-remote --exit-code --heads $PcDepotUrl $branche
    $code = $LASTEXITCODE
    if ($code -eq 2) {
        $branche = 'refs/heads/aaa'
        $reference = Appeler-Git -C $PcDepot ls-remote --exit-code --heads $PcDepotUrl $branche
    } elseif ($code -ne 0 -or -not $reference) {
        throw "Impossible de lire la branche pc-resultats sur GitHub (code $code)."
    }
    if ($reference -notmatch '^([a-f0-9]{40})\s+refs/heads/(pc-resultats|aaa)$') {
        throw "Référence inattendue pour $branche sur GitHub."
    }
    $base = $Matches[1]
    Appeler-Git -C $PcDepot fetch --no-tags --no-write-fetch-head --refmap= $PcDepotUrl $branche
    Appeler-Git -C $PcDepot cat-file -e "$base^{commit}"

    $tempPublication = Join-Path ([IO.Path]::GetTempPath()) ('DP-pub-' + [guid]::NewGuid().ToString('N').Substring(0, 12))
    $publication = Join-Path $tempPublication 'depot'
    $hooksVides = Join-Path $tempPublication 'hooks'
    Nouveau-Dossier $hooksVides
    try {
        Appeler-Git -C $PcDepot -c "core.hooksPath=$hooksVides" worktree add --detach '--' $publication $base
        $relatif = "pc_resultats/$Id"
        $destination = Join-Path $publication $relatif
        if (Test-Path -LiteralPath $destination) {
            throw "La série $Id figure déjà sur pc-resultats."
        }
        Nouveau-Dossier $destination
        $omis = New-Object 'System.Collections.Generic.List[string]'
        foreach ($fichier in Get-ChildItem -LiteralPath $Source -Recurse -File -Force) {
            $nom = $fichier.FullName.Substring($Source.Length + 1)
            if ($fichier.Length -gt $LimiteOctets) {
                $omis.Add("$nom ($($fichier.Length) octets)")
                continue
            }
            $cible = Join-Path $destination $nom
            Nouveau-Dossier ([IO.Path]::GetDirectoryName($cible))
            Copy-Item -LiteralPath $fichier.FullName -Destination $cible
            if ((Get-Item -LiteralPath $cible).Length -gt $LimiteOctets) {
                throw "Le fichier $nom a dépassé 50 Mo pendant sa copie."
            }
        }
        if (-not [IO.File]::Exists((Join-Path $destination 'resume.txt'))) {
            throw 'Le résumé est absent de la copie à publier.'
        }
        if ($omis.Count) {
            Ecrire-Texte (Join-Path $destination 'fichiers-omis.txt') (($omis -join "`n") + "`n")
            Write-Host "$($omis.Count) fichier(s) de plus de 50 Mo conservé(s) sur le PC."
        }
        # *.log est ignoré par .gitignore. L'ajout forcé porte sur ce seul dossier.
        Appeler-Git -C $publication add -f '--' $relatif
        Appeler-Git -C $publication -c "core.hooksPath=$hooksVides" -c commit.gpgSign=false `
            -c 'user.name=Dont Play - mesures PC' -c 'user.email=dontplay-pc@users.noreply.github.com' `
            commit -m "Mesures PC $Id" '--' $relatif
        $commit = Appeler-Git -C $publication rev-parse --verify HEAD
        Write-Host "Envoi de pc_resultats/$Id vers pc-resultats sur GitHub…"
        Appeler-Git -C $publication -c "core.hooksPath=$hooksVides" -c push.followTags=false -c push.recurseSubmodules=no `
            push '--' $PcDepotUrl "${commit}:refs/heads/pc-resultats"
        Write-Host "Résultats publiés sur pc-resultats, commit $commit."
    } finally {
        if (Test-Path -LiteralPath (Join-Path $publication '.git')) {
            try {
                Appeler-Git -C $PcDepot worktree remove --force '--' $publication
            } catch {
                Write-Warning "Copie de publication à conserver pour diagnostic : $publication. $($_.Exception.Message)"
            }
        }
        if (-not (Test-Path -LiteralPath $publication)) {
            Remove-Item -LiteralPath $tempPublication -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

$verrou = $null
$codeFinal = 0
try {
    $Git = Trouver-Git
    if (-not $Git) { throw 'Git est introuvable. Lancez installer.ps1.' }
    Verifier-Depot
    Nouveau-Dossier $PcOutils
    try {
        $verrou = [IO.File]::Open((Join-Path $PcOutils 'mesures.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
    } catch {
        throw "Impossible d'ouvrir le verrou du kit. Fermez l'autre série de mesures si elle est en cours. $($_.Exception.Message)"
    }

    if ($DossierResultats) {
        if (-not $Publier) { throw 'Utilisez -Publier avec -DossierResultats pour reprendre un envoi.' }
        $Dossier = (Resolve-Path -LiteralPath $DossierResultats).ProviderPath.TrimEnd('\')
        $Identifiant = [IO.Path]::GetFileName($Dossier)
        if ([IO.Path]::GetDirectoryName($Dossier) -ne $PcResultats -or $Identifiant -notmatch '^\d{4}-\d{2}-\d{2}_\d{2}-\d{2}-\d{2}-\d{3}Z$') {
            throw "Choisissez le dossier daté directement sous $PcResultats."
        }
        $lu = [IO.File]::ReadAllText((Join-Path $Dossier 'resume.txt')) | ConvertFrom-Json
        if ($lu.format -ne 'dontplay-pc/1' -or $lu.id -ne $Identifiant) { throw 'Le résumé ne correspond pas au dossier de résultats.' }
        Publier-Resultats $Dossier $Identifiant
    } else {
        if (-not [IO.File]::Exists($PcGodot)) { throw 'Godot est introuvable. Lancez installer.ps1.' }
        $Identifiant = [DateTime]::UtcNow.ToString("yyyy-MM-dd_HH-mm-ss-fff'Z'", $PcInvariant)
        $Dossier = Join-Path $PcResultats $Identifiant
        if (Test-Path -LiteralPath $Dossier) { throw "Le dossier de résultats existe déjà : $Dossier." }
        Nouveau-Dossier $Dossier
        $Temporaire = Join-Path ([IO.Path]::GetTempPath()) ('DP-' + [guid]::NewGuid().ToString('N').Substring(0, 12))
        $Projet = Join-Path $Temporaire 'godot'
        $AppData = [Environment]::GetFolderPath([Environment+SpecialFolder]::ApplicationData)
        $userRacine = Join-Path $AppData "DontPlay-mesures\$Identifiant"
        $Resume = [ordered]@{
            format = 'dontplay-pc/1'; id = $Identifiant; commit = $null; godot = $PcVersion
            carte = $null; etat = 'echec'; essais = @(); erreurs = (New-Object 'System.Collections.Generic.List[object]')
        }
        foreach ($taille in ($Resolution | ForEach-Object { $_.ToLowerInvariant() } | Select-Object -Unique)) {
            $Resume.essais += [ordered]@{
                resolution = $taille
                banc = (Etape-Neuve 'banc'); apercus = (Etape-Neuve 'apercus'); autotest = (Etape-Neuve 'autotest')
            }
        }

        Write-Host "Les résultats sont enregistrés dans $Dossier."
        try {
            $Resume.commit = Appeler-Git -C $PcDepot rev-parse --verify HEAD
            $NvidiaSmi = Trouver-NvidiaSmi
            if (-not $NvidiaSmi) { Write-Host 'nvidia-smi est absent. Le banc relèvera la mémoire vidéo annoncée par Godot.' }
            Add-Type -AssemblyName System.Drawing
            $ArgumentsCarte = @()
            if ($PSBoundParameters.ContainsKey('IndexCarte')) { $ArgumentsCarte = @('--gpu-index', [string]$IndexCarte) }

            Nouveau-Dossier $Temporaire
            Preparer-Projet
            Write-Host 'Les mesures commencent. Laissez le jeu au premier plan et ne touchez ni à la souris ni au clavier.'
            foreach ($essai in $Resume.essais) {
                Executer-Etape 'banc' $essai.resolution $essai.banc 900
                Executer-Etape 'apercus' $essai.resolution $essai.apercus 600
                Executer-Etape 'autotest' $essai.resolution $essai.autotest 1500
            }
        } catch {
            Ajouter-Erreur '' 'preparation' $_.Exception.Message
        } finally {
            $Resume.etat = if ($Resume.erreurs.Count -eq 0) { 'ok' } else { 'echec' }
            $json = ConvertTo-Json -InputObject $Resume -Depth 8
            Ecrire-Texte (Join-Path $Dossier 'resume.txt') (($json -replace "`r`n", "`n") + "`n")
            foreach ($temp in @($Temporaire, $userRacine)) {
                if (Test-Path -LiteralPath $temp) {
                    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
                }
            }
        }

        if ($Resume.etat -ne 'ok') {
            Write-Host "Mesures terminées avec $($Resume.erreurs.Count) erreur(s). Voir $Dossier\resume.txt." -ForegroundColor Yellow
            $codeFinal = 1
        } else {
            Write-Host "Mesures terminées. Voir $Dossier\resume.txt."
        }
        if ($Publier) { Publier-Resultats $Dossier $Identifiant }
    }
} catch {
    Write-Host "Opération interrompue. $($_.Exception.Message)" -ForegroundColor Red
    if ($Dossier) { Write-Host "Les fichiers locaux sont dans $Dossier." }
    $codeFinal = 1
} finally {
    if ($verrou) { $verrou.Dispose() }
}
exit $codeFinal
