# Don't Play · Prologue du bus

Maquette grise jouable du trajet du 31 octobre 2040, de la ville d’Halloween jusqu’à 3 h 12. La scène
est autonome et se lance depuis la racine du dépôt avec Godot 4.7.2 en Forward+.

```sh
Godot --path godot res://scenes/prologue/prologue_bus.tscn
```

Choisis **Nouvelle partie**, puis **Alexandre** ou **Aurèlia**. Tu joues le cadet de 16 ans et l’autre
est l’aîné de 17 ans. Au titre, **Continuer** reprend directement le point de passage du jeu s’il
existe. Sans sauvegarde, le bouton clôt la maquette immédiatement. Les options utilisent le panneau
du jeu.

Regarde avec la souris. Les touches de déplacement du jeu sont actives à l’arrivée aux Tilleuls,
dans l’allée du bus puis à l’extérieur. Quand l’invite apparaît, utilise la touche d’interaction du jeu
pour descendre ou entrer. À la question de Manon, clique sur une réponse ou choisis-la au clavier.
**Tab** passe le plan. **Échap** ouvre la pause où tu peux reprendre, passer le plan ou terminer le
prologue d’un coup. Le saut conserve les réponses déjà données. Une promesse sautée est enregistrée
comme « non répondue ».

## Déroulé

Les plans minutés durent 7 min 22 s au total. Avec un choix rapide et la marche directe jusqu’à
la porte, compte environ huit minutes. Le menu, les choix et la progression à pied attendent le joueur.

| Plan | Durée | À l’écran |
| --- | ---: | --- |
| La flaque | 7 s | La pluie précède l’image. La destination apparaît renversée dans une flaque, près d’une citrouille. |
| La ville | 12 s | La caméra suit les façades et rattrape la navette. |
| Le pare-brise | 11 s | La caméra traverse la vitre, voit les deux capuches et se rapproche de l’objectif au plafond. |
| Le menu | Libre | Le bus roule. Une musique filtre des écouteurs. |
| Le choix | Libre, puis 5 s | Un lampadaire éclaire la veste choisie. La manche passe sur la buée, l’arrêt s’allume et la caméra entre dans la capuche. |
| Deux à bord | 50 s | Regard libre, masque « SALUT LE DINO » ou « SALUT LA DINO », puis brefs messages. Le compteur indique 2. |
| Place de la Halle | 42 s | Check du poing, descente de l’aîné et dernier message du masque. Le compteur passe à 1 et une main laisse une trace sur la vitre. |
| Maman | 47 s, plus attente si nécessaire | Le téléphone reçoit le message de Manon. Le chronomètre commence quand les réponses apparaissent. |
| L’assoupissement | 42 s | Le regard baisse. Le trajet continue dans le noir. |
| ZA du CERAF | 52 s | Portes ouvertes sur les ruines et borne en panne. Personne ne monte. |
| De nouveau en route | 33 s | Le bus reprend la route de campagne. |
| L’obstacle | 24 s | L’écran indique « PIÉTON (0,41) ». Le point glisse vers la porte. |
| La coupure | 1 s | Les écrans, l’éclairage, le moteur et les essuie-glaces s’arrêtent. La pluie continue. |
| Le retour de la lumière | 35 s | Les sièges restent vides. « 2 passagers à bord. Éclairage rétabli. » |
| Les Tilleuls | Libre | Descente 22 m avant la porte de la maison. |
| Le bus repart | 20 s | Les rangées s’éteignent successivement. Les fenêtres éclairées balaient la façade. À l’arrière, « 0 PASSAGER ». |
| La haie et le perron | Libre | La caméra de façade suit le joueur, puis les volets descendent. Clovis regarde la maison de dos. La lampe du perron s’éteint et la sonnette affiche le prénom. |
| Le seuil | 16 s | Les bruits et les textes font entendre la présence des grands-parents derrière la porte. La serrure se referme. |
| Le soir | 23 s | Les deux derniers messages apparaissent à 20 h 56. |
| Le panier | 12 s | À 21 h, le téléphone tombe dans le panier du vestibule. |
| L’ellipse | 10 s | Écran noir, « 3 h 12 », puis « FIN DE LA MAQUETTE ». |

## Test et raccord

```sh
Godot --headless --path godot res://scenes/prologue/prologue_bus.tscn -- --prologue-auto
```

Le test accélère l’horloge, valide Alexandre et la promesse, emprunte le chemin à pied,
contrôle les 24 états et vérifie le signal final. Un second passage vérifie Aurèlia, le refus
et la conservation des résultats quand on saute des plans. Le signal `prologue_fini(resultats)` livre une
copie du dictionnaire, avec les deux prénoms, la réponse (`promis`, `refus` ou `non_repondue`),
le délai en secondes, les lectures du compteur et les passages volontaires. La maquette garde
ce dictionnaire en mémoire. Le raccord vers la chambre et l’exploitation du délai dans l’acte I
viendront avec l’intégration.

## Captures

Le mode de capture parcourt le même trajet que le test et enregistre les plans clés en PNG.
Lance-le avec un affichage de 960 × 540. Sur la machine de rendu partagée, utilise l’enveloppe
`flock`, `nice`, `xvfb-run` et `timeout` avec le verrou commun.

```sh
Godot --path godot --audio-driver Dummy --resolution 960x540 res://scenes/prologue/prologue_bus.tscn -- --prologue-captures=/chemin/vers/captures
```

Le pilote `Dummy` évite l’ouverture du périphérique ALSA avant le chargement de la scène sur
les machines de rendu sans sortie audio. Pour jouer avec le son, utilise la commande de lancement
en début de document.

## Maquette et v2

Les volumes, les déplacements d’acteurs et les gestes sont sommaires. Les phares, les lampadaires
et les luminaires sont des lumières 3D. La chaussée intègre un reflet planaire ondulé dans la flaque
du premier plan. Les vitres reprennent le reflet des bandes lumineuses du bus. Le rendu logiciel
garde l’éclairage direct, limite la caméra de reflet aux sources du premier plan à 320 pixels de
large et désactive le halo et les ombres locales coûteuses. La pluie et les bruits ponctuels
réemploient les sons du projet. La clochette,
le moteur, les essuie-glaces et la fuite des écouteurs sont synthétisés en code.

La v2 développera le plan-séquence en ville, les enfants déguisés et les amis de la fête,
l’animation des silhouettes et des mains, la carrosserie et la façade. Elle reprendra le mixage,
le raccord à la chambre à 3 h 12 et le budget d’image sur RTX 3070 après validation du rythme.
