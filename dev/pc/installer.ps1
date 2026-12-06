#Requires -Version 5.1
[CmdletBinding()]
param([string]$Branche = 'aaa')

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'commun.ps1')

try {
    $Git = Trouver-Git
    if (-not $Git) {
        $winget = Get-Command winget.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $winget) { throw "winget est introuvable. Ouvrez le Microsoft Store et installez ou mettez à jour « Programme d'installation d'application »." }
        Write-Host 'Installation de Git pour Windows…'
        & $winget.Source install --id Git.Git --exact --source winget --accept-package-agreements --accept-source-agreements
        $codeWinget = $LASTEXITCODE
        $Git = Trouver-Git
        if (-not $Git) { throw "Git est introuvable après winget (code $codeWinget). Rouvrez le terminal et relancez le script." }
    }
    $versionGit = Appeler-Git --version
    Write-Host $versionGit
    if ($Branche.StartsWith('-') -or -not $Branche) { throw 'Nom de branche invalide.' }
    [void](Appeler-Git check-ref-format --branch $Branche)

    Nouveau-Dossier $PcDocuments
    if (-not (Test-Path -LiteralPath $PcDepot)) {
        Write-Host "Téléchargement du dépôt privé, branche $Branche. GitHub peut ouvrir une page de connexion."
        Appeler-Git clone --branch $Branche '--' $PcDepotUrl $PcDepot
    } else {
        Verifier-Depot
        if (Appeler-Git -C $PcDepot status --porcelain --untracked-files=no) {
            throw "Des fichiers suivis ont été modifiés dans $PcDepot. Mettez ces modifications de côté avant de relancer l'installation."
        }
        Write-Host "Mise à jour de la branche $Branche…"
        Appeler-Git -C $PcDepot fetch --no-tags origin "refs/heads/${Branche}:refs/remotes/origin/$Branche"
        $brancheDistante = "refs/remotes/origin/$Branche"
        & $Git -C $PcDepot show-ref --verify --quiet "refs/heads/$Branche"
        if ($LASTEXITCODE -eq 0) {
            Appeler-Git -C $PcDepot switch --no-guess '--' $Branche
            Appeler-Git -C $PcDepot merge --ff-only $brancheDistante
        } else {
            Appeler-Git -C $PcDepot switch --no-guess -c $Branche '--' $brancheDistante
        }
    }

    Nouveau-Dossier $PcGodotDossier
    if (-not ([IO.File]::Exists($PcGodot) -and [IO.File]::Exists($PcGodotConsole))) {
        Write-Host "Téléchargement de Godot $PcVersion pour Windows 64 bits…"
        $temp = Join-Path $PcGodotDossier ('.installation-' + [guid]::NewGuid().ToString('N'))
        Nouveau-Dossier $temp
        try {
            $zip = Join-Path $temp 'godot.zip'
            $url = "https://github.com/godotengine/godot/releases/download/$PcVersion-stable/$PcGodotNom.exe.zip"
            # Windows PowerShell 5.1 ralentit fortement les téléchargements avec la barre active.
            $ProgressPreference = 'SilentlyContinue'
            Invoke-WebRequest -Uri $url -UseBasicParsing -OutFile $zip -TimeoutSec 600
            $sha256 = '731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953'
            if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $sha256) {
                throw "L'archive téléchargée ne correspond pas à la somme SHA-256 publiée pour Godot $PcVersion."
            }
            $extrait = Join-Path $temp 'extrait'
            Expand-Archive -LiteralPath $zip -DestinationPath $extrait
            foreach ($exe in @($PcGodot, $PcGodotConsole)) {
                $nom = [IO.Path]::GetFileName($exe)
                $fichiers = @(Get-ChildItem -LiteralPath $extrait -Recurse -File -Filter $nom)
                if ($fichiers.Count -ne 1) { throw "Fichier absent ou ambigu dans l'archive Godot : $nom" }
                Copy-Item -LiteralPath $fichiers[0].FullName -Destination $exe -Force
            }
        } finally {
            Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    Write-Host 'Import du projet Godot. Patientez quelques minutes…'
    Importer-Godot (Join-Path $PcDepot 'godot') (Join-Path $PcOutils 'import-installation')
    Write-Host "Installation terminée dans $PcDepot."
    exit 0
} catch {
    Write-Host "Installation interrompue. $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
