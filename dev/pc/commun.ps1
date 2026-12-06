# Fonctions communes au kit Windows. À charger depuis l'un des deux scripts.
$PcDepotUrl = 'https://github.com/ScratchiDev/DontStart-.git'
$PcVersion = '4.7.2'
$PcDocuments = Join-Path $env:USERPROFILE 'Documents'
$PcDepot = Join-Path $PcDocuments 'DontPlay'
$PcOutils = Join-Path $PcDocuments 'DontPlay-outils'
$PcResultats = Join-Path $PcDocuments 'DontPlay-resultats'
$PcGodotDossier = Join-Path $PcOutils 'godot'
$PcGodotNom = "Godot_v$PcVersion-stable_win64"
$PcGodot = Join-Path $PcGodotDossier "$PcGodotNom.exe"
$PcGodotConsole = Join-Path $PcGodotDossier "${PcGodotNom}_console.exe"
$PcUtf8 = [System.Text.UTF8Encoding]::new($false)
$PcInvariant = [Globalization.CultureInfo]::InvariantCulture

function Nouveau-Dossier([string]$Chemin) {
    [void][IO.Directory]::CreateDirectory($Chemin)
}

function Ecrire-Texte([string]$Chemin, [string]$Contenu) {
    [IO.File]::WriteAllText($Chemin, $Contenu, $PcUtf8)
}

function Trouver-Git {
    $commande = Get-Command git.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($commande) { return $commande.Source }

    $candidats = @()
    foreach ($racine in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)) {
        if ($racine) {
            $candidats += Join-Path $racine 'Git\cmd\git.exe'
            $candidats += Join-Path $racine 'Programs\Git\cmd\git.exe'
        }
    }
    foreach ($cle in @('HKCU:\Software\GitForWindows', 'HKLM:\Software\GitForWindows')) {
        $installation = Get-ItemProperty -LiteralPath $cle -Name InstallPath -ErrorAction SilentlyContinue
        if ($installation) { $candidats += Join-Path $installation.InstallPath 'cmd\git.exe' }
    }
    foreach ($candidat in $candidats) {
        if ([IO.File]::Exists($candidat)) { return $candidat }
    }
}

function Appeler-Git {
    # L'appel direct conserve la console pour la connexion GitHub via le navigateur.
    $sortie = & $Git @args
    if ($LASTEXITCODE -ne 0) {
        throw "Git a échoué (code $LASTEXITCODE) pendant « $($args -join ' ') »."
    }
    $sortie
}

function Verifier-Depot {
    if (-not (Test-Path -LiteralPath (Join-Path $PcDepot '.git'))) {
        throw "Dépôt introuvable dans $PcDepot. Lancez installer.ps1."
    }
    $url = Appeler-Git -C $PcDepot remote get-url origin
    if ($url -notmatch '^https://github\.com/ScratchiDev/DontStart-(\.git)?/?$') {
        throw "Le dépôt dans $PcDepot doit avoir pour origine HTTPS ScratchiDev/DontStart- sur GitHub."
    }
}

function Argument-Windows([string]$Valeur) {
    # Les guillemets et les barres inverses suivent les règles du lanceur Windows.
    $echappe = ($Valeur -replace '(\\*)"', '$1$1\"') -replace '(\\+)$', '$1$1'
    '"' + $echappe + '"'
}

function Lancer-Processus {
    param(
        [string]$Exe,
        [string[]]$Arguments,
        [int]$DelaiSecondes,
        [string]$Journal,
        [scriptblock]$Echantillonner,
        [hashtable]$Environnement = @{}
    )
    $config = [System.Diagnostics.ProcessStartInfo]::new()
    $config.FileName = $Exe
    $config.Arguments = ($Arguments | ForEach-Object { Argument-Windows $_ }) -join ' '
    $config.UseShellExecute = $false
    $config.CreateNoWindow = $true
    $config.RedirectStandardOutput = $true
    $config.RedirectStandardError = $true
    $config.StandardOutputEncoding = $PcUtf8
    $config.StandardErrorEncoding = $PcUtf8
    foreach ($cle in $Environnement.Keys) { $config.EnvironmentVariables[$cle] = $Environnement[$cle] }
    $processus = [Diagnostics.Process]::Start($config)
    $chronometre = [Diagnostics.Stopwatch]::StartNew()
    $stdout = $processus.StandardOutput.ReadToEndAsync()
    $stderr = $processus.StandardError.ReadToEndAsync()
    $depasse = $false
    $prochain = 0
    try {
        while (-not $processus.HasExited) {
            $ms = $chronometre.ElapsedMilliseconds
            $restant = $DelaiSecondes * 1000 - $ms
            if ($restant -le 0) {
                $depasse = $true
                break
            }
            if ($Echantillonner -and $ms -ge $prochain) {
                $prochain = ($ms - ($ms % 10000)) + 10000
                & $Echantillonner $processus $ms
                continue
            }
            $attente = $restant
            if ($Echantillonner) { $attente = [Math]::Min($attente, $prochain - $ms) }
            [void]$processus.WaitForExit([int]$attente)
        }
    } finally {
        try {
            if (-not $processus.HasExited) {
                try { $processus.Kill() }
                catch { if (-not $processus.HasExited) { throw } }
                if (-not $processus.WaitForExit(5000)) {
                    throw "Le processus $($processus.Id) ne s'arrête pas."
                }
            }
            $duree = [Math]::Round($chronometre.Elapsed.TotalSeconds, 2)
            $code = $processus.ExitCode
            $sortie = if ($stdout.Wait(5000)) { $stdout.Result } else { '[stdout incomplet]' }
            $erreurs = if ($stderr.Wait(5000)) { $stderr.Result } else { '[stderr incomplet]' }
            if ($Journal) {
                Ecrire-Texte "$Journal.stdout.log" $sortie
                Ecrire-Texte "$Journal.stderr.log" $erreurs
            }
        } finally {
            $processus.Dispose()
        }
    }
    [pscustomobject]@{
        Code = $code
        DelaiDepasse = $depasse
        Secondes = $duree
        Sortie = $sortie
        Erreurs = $erreurs
    }
}

function Importer-Godot([string]$Projet, [string]$Journal) {
    $run = Lancer-Processus -Exe $PcGodot -Arguments @(
        '--headless', '--path', $Projet, '--import', '--log-file', "$Journal.godot.log"
    ) -DelaiSecondes 900 -Journal $Journal
    $texte = $run.Sortie + "`n" + $run.Erreurs
    if ([IO.File]::Exists("$Journal.godot.log")) {
        $texte += "`n" + [IO.File]::ReadAllText("$Journal.godot.log")
    }
    $texte = Sans-Couleurs $texte
    if ($run.DelaiDepasse -or $run.Code -ne 0 -or $texte -match '(?m)^\s*(?:SCRIPT ERROR|Parse Error):') {
        throw "Échec de l'import Godot (code $($run.Code), délai dépassé $($run.DelaiDepasse)). Journaux : $Journal.*.log"
    }
    if ($texte -notmatch ('(?m)^Godot Engine v' + [regex]::Escape($PcVersion) + '\.stable\b')) {
        throw "La version Godot $PcVersion n'a pas été confirmée par l'import. Journaux : $Journal.*.log"
    }
}

function Sans-Couleurs([string]$Texte) {
    $Texte -replace '\x1B\[[0-?]*[ -/]*[@-~]', ''
}
