# Don't Play · mesures sur le PC de l’auteur

## Le jour des mesures

- Mets les cinq fichiers de ce kit dans le même dossier. Ouvre Claude Code dans ce dossier sur ton PC Windows 11 et colle le message ci-dessous.
- Prévois environ **20 à 45 minutes** pour les deux résolutions, plus le premier téléchargement et la première connexion à GitHub. Laisse quelques gigaoctets libres sur le disque. Si GitHub demande une connexion dans ton navigateur, utilise ton compte qui a accès en écriture au dépôt privé.
- Ferme les jeux, les vidéos et les autres applications gourmandes. Fais le test sur ton écran habituel, avec Windows déverrouillé et la session ouverte. Quand le jeu apparaît, **ne touche ni à la souris ni au clavier**, ne change pas de fenêtre et ne ferme pas le jeu. Attends que le terminal annonce la fin.

## Message à coller dans Claude Code

Copie le bloc entier dans Claude Code.

```text
Je veux installer Don't Play, faire tourner les mesures sur mon PC Windows 11 et envoyer les résultats au dépôt privé ScratchiDev/DontStart-. Les fichiers installer.ps1, mesures.ps1 et commun.ps1 sont dans le dossier du kit que j’ai ouvert. Depuis ce dossier, lance la commande ci-dessous dans Windows PowerShell, dans ma session de bureau. Lance-la une seule fois et attends la fin, même si le jeu passe au premier plan. Si GitHub ouvre une page de connexion, dis-moi de me connecter dans le navigateur. La seule branche autorisée pour l’envoi est pc-resultats. À la fin, donne-moi le chemin du dossier de résultats, la carte détectée, les éventuelles erreurs et la confirmation de l’envoi. Si la commande retourne une erreur, lis le résumé local et vérifie si les résultats ont quand même été envoyés.

& {
    $kit = (Get-Location).Path
    if (-not (Test-Path -LiteralPath (Join-Path $kit 'installer.ps1'))) {
        $kit = Join-Path $kit 'dev\pc'
    }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $kit 'installer.ps1') -Branche aaa
    if ($LASTEXITCODE -ne 0) { throw "L'installation a échoué. Voir les messages ci-dessus." }
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $kit 'mesures.ps1') -Publier
}
```

Fournis le kit à l’auteur avec ce message. Le jeu est récupéré sur `aaa` et le kit peut lui être remis séparément, par exemple en ZIP. L’option `-ExecutionPolicy Bypass` s’applique à ces deux processus PowerShell.

## Les scripts

**`installer.ps1`** installe Git avec winget au besoin, récupère le jeu dans `%USERPROFILE%\Documents\DontPlay` sur `aaa` par défaut et installe les deux exécutables Godot 4.7.2 dans `%USERPROFILE%\Documents\DontPlay-outils\godot`. Il importe le projet sans ouvrir de fenêtre. On peut le relancer pour mettre le jeu à jour. Il s’arrête si des fichiers suivis ont été modifiés ou si la branche doit être fusionnée autrement que par avance rapide. Les journaux d’import se trouvent dans `DontPlay-outils`.

**`mesures.ps1`** teste d’abord **2560×1440**, puis **1920×1080**. Pour chaque définition, il fait tourner le banc de Basse à Ultra, prend 36 aperçus des six pièces en Ultra et joue le parcours principal avec captures en Ultra. Il utilise Vulkan Forward+ et vérifie dans les journaux que Godot a choisi la GeForce RTX 3070. Le plein écran est utilisé quand l’écran est déjà à la définition demandée. Le jeu passe en fenêtre sans bordure dans les autres cas. Les paramètres facultatifs sont `-Resolution 1920x1080` pour une seule taille, `-Fenetre` pour toujours lancer en fenêtre et `-IndexCarte 1` pour imposer l’index Vulkan 1 si le PC a plusieurs cartes.

La mesure utilise une copie temporaire et fraîchement importée du commit présent sur le PC. Le kit y ajoute la lecture du temps d’image maximal à partir des durées déjà relevées par le banc et le choix de la taille de la fenêtre. Il donne à chaque lancement un dossier de sauvegarde distinct dans AppData. Un lancement du banc est limité à 15 min, les aperçus à 10 min et le parcours à 25 min. Si un lancement échoue, le kit garde ses résultats disponibles et poursuit les suivants.

**`commun.ps1`** fournit les fonctions partagées par les deux scripts. **`FORMAT-resume.md`** décrit le résumé destiné à la lecture automatique.

## Où trouver les résultats

Ouvre `%USERPROFILE%\Documents\DontPlay-resultats` et choisis le dossier daté le plus récent. Il contient `resume.txt` et un sous-dossier par résolution. Les sous-dossiers `banc`, `apercus` et `autotest` contiennent chacun leurs journaux. `banc` contient aussi `banc.txt` et `banc.csv`. Les captures converties sont des JPEG qualité 90. Les vues principales de l’autotest suivent la taille de la fenêtre. Le jeu produit aussi des vues à part et des textures d’écrans de taille propre.

Le fichier `autotest\memoire.csv` contient le relevé de la mémoire du processus Godot toutes les 10 secondes environ. Si `nvidia-smi` fournit des chiffres, il indique la mémoire vidéo utilisée sur la carte entière, y compris les autres applications. Les colonnes vidéo restent vides quand le chiffre est indisponible. Le banc enregistre aussi sa propre mesure de mémoire vidéo, fournie par Godot.

Avec `-Publier`, le kit envoie ce dossier dans `pc_resultats/<date-heure>/` sur la branche **pc-resultats**. Si cette branche n’existe pas, il part de `aaa`. Il publie aussi les séries qui ont rencontré des erreurs afin que leurs journaux puissent être vérifiés. Tout fichier de plus de 50 Mo reste sur le PC et apparaît dans `fichiers-omis.txt` sur GitHub. Le commit de résultats utilise l’identité Git `Dont Play - mesures PC`.

Si l’envoi échoue, les résultats restent sur le PC. Pour reprendre uniquement l’envoi, remplace le texte entre chevrons par le nom du dossier daté et exécute depuis le dossier du kit.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\mesures.ps1 -Publier -DossierResultats "$env:USERPROFILE\Documents\DontPlay-resultats\<date-heure>"
```
