# SignMada — kit avatar 3D (option A : dictionnaire de signes)

Ce kit contient :

| Fichier | Rôle |
|---|---|
| `compress_npz.py` | Convertit vos `.npz` (MediaPipe Holistic) en fichiers `.sgn` ~5x plus légers |
| `avatar.html` | Avatar 3D : charge des `.sgn`, enchaîne des mots, joue les deux mains |
| `samples/` | Vos 6 signes déjà convertis + `index.json` + `report.csv` (pour tester tout de suite) |

## 1. Convertir les `.npz`

Prérequis : Python 3.9+ et `pip install numpy`.

```bash
python compress_npz.py dossier_des_npz -o sortie/
```

Chaque `manao.npz` devient `sortie/manao.sgn`. Le nom du fichier est le mot : `samy_hafa.npz` donne le mot « samy hafa ».
Le script affiche, pour chaque signe, le poids avant/après et la qualité de détection des mains, puis écrit `index.json` et `report.csv`.

Sur vos 6 exemples : 1,00 Mo devient 0,19 Mo (x5,1). Pour 177 Mo, comptez environ 35 Mo (le script affiche le chiffre exact).

Options utiles :

| Option | Par défaut | Quand la changer |
|---|---|---|
| `--aspect` | `0.75` (vidéo 4:3) | `0.5625` pour du 16:9. Si l'avatar paraît étiré, c'est ce réglage |
| `--raised` | `0.80` | Hauteur du poignet (0 = haut, 1 = bas) sous laquelle la main est « levée » |
| `--max-gap` | `10` | Plus long trou (en images) comblé par interpolation |
| `--shoulder` | `0.40` | Largeur d'épaules de l'avatar, en mètres |

Un fichier cassé est ignoré (message d'erreur) sans arrêter les autres.

### Ce que fait le script
1. Garde 19 points du corps, 129 du visage (bouche, yeux, sourcils, contour) et les 2 mains. Le reste (la grande majorité des 478 points du visage) est supprimé.
2. Recentre et met à l'échelle chaque signe sur les épaules : des enregistrements différents ont la même taille et la même position.
3. Comble les images où une main levée n'est pas détectée : interpolation si le trou est court, sinon la dernière forme connue est conservée. Ces images sont marquées pour que l'avatar les affiche en doré.
4. Stocke les différences entre images en entiers 16 bits, puis compresse en gzip.

## 2. Utiliser l'avatar

Ouvrez `avatar.html` dans un navigateur, cliquez sur **Charger des signes (.sgn)** (sélection multiple), écrivez une phrase et appuyez sur **Jouer la phrase**.

- Les mots sont repérés dans votre phrase, y compris les signes de plusieurs mots (« samy hafa »). Les mots absents sont listés : « Pas dans le dictionnaire : … ».
- Entre deux signes, 8 images de transition évitent le saut.
- Boutons : pause, vitesses 0,5x / 1x, curseur, rotation en glissant.
- Pour chaque signe joué, l'écran indique la qualité des mains (ex. `Main D 30/33` = 30 images détectées sur 33 où la main est levée ; `repos` = main jamais levée).

## 3. Brancher dans Flutter

Dépendances : `webview_flutter` et son implémentation Web `webview_flutter_web`. Rising Star inclut l’index et le dossier `signs/` comme assets afin que les `.sgn` puissent être chargés à la demande.

Dans l’application Rising Star, la traduction locale recherche les mots dans `signs/index.json`. Un mot trouvé peut être joué sur l’avatar 3D depuis la traduction texte ou la transcription vocale. Le navigateur charge l’avatar comme une page Web et récupère uniquement les signes demandés. La correspondance reste littérale : l’analyse de phrases par OpenRouter et la vidéo-vers-texte restent à ajouter séparément.

```dart
final c = WebViewController()
  ..setJavaScriptMode(JavaScriptMode.unrestricted)
  ..loadFlutterAsset('signmada_avatar_kit/avatar.html');

Future<void> jouer(List<String> mots) async {
  for (final m in mots) {
    final bytes = await rootBundle.load('signmada_avatar_kit/signs/${m.replaceAll(' ', '_')}.sgn');
    await c.runJavaScript("SignMada.addB64('${base64Encode(bytes.buffer.asUint8List())}')");
  }
  await c.runJavaScript("SignMada.play(${jsonEncode(mots)})");
}
```

L'avatar expose : `SignMada.addB64(base64)`, `SignMada.play(['manao','fototra'])`, `SignMada.words()`.
En production, téléchargez seulement les `.sgn` nécessaires à la phrase plutôt que de tous les embarquer.

Avec un LLM : donnez-lui la phrase et la liste des mots de `index.json`, demandez-lui une liste ordonnée de mots de cette liste (JSON), puis passez-la à `jouer`.

## 4. Limites à connaître

- **Rendu** : l'avatar est fait de formes géométriques. Un personnage 3D réaliste demande un modèle rigué (VRM/GLB) et un calcul d'angles d'os, c'est l'étape suivante.
- **Mains non détectées** : le remplissage devine la forme des doigts. Consultez `report.csv` : un signe dont la colonne `%` est basse (par exemple sous 60 %) est à refilmer. Une main jamais détectée alors qu'elle est levée ne peut pas être réparée.
- **Cadence** : la lecture suppose 30 images/s pour tous les signes.
- **Miroir** : si votre caméra enregistrait en miroir, les mains droite et gauche sont inversées. Il faudra ajouter une option d'inversion.
- **Profondeur** : la profondeur (axe z) de MediaPipe est approximative ; l'avatar la réduit de moitié pour éviter les bras trop avancés.
- **Validation** : faites valider chaque signe par la communauté sourde avant publication.

## 5. Format `.sgn` (version 1)

`gzip( uint32 LE = taille de l'en-tête | en-tête JSON | données )`

- En-tête : `v`, `word`, `n` (images), `Q` (=8192), `lh`/`rh` (main présente), `mL`/`mR` (état par image : 0 caché, 1 détectée, 2 interpolée, 3 figée), `q` (images levées/détectées).
- Données : tableaux `int16` little-endian dans l'ordre pose (n×19×3), visage (n×129×3), main gauche (n×21×3) si `lh`, main droite si `rh`. Chaque image est codée en différence avec la précédente ; valeur en mètres = cumul / Q.
- Les index de points (corps : 0 à 16, 23, 24 ; visage : listes dans `compress_npz.py`) sont identiques dans `avatar.html`.
