# Rising Star

Application Flutter/Dart de communication visuelle, de traduction en langue des
signes et de sous-titrage pour les personnes sourdes et malentendantes à
Madagascar. L'interface est disponible en malgache et en français.

## Prérequis

- Flutter SDK 3.44 ou ultérieur
- Dart SDK fourni avec Flutter
- Android Studio avec le SDK Android et Platform-Tools (ADB) pour compiler ou lancer l'application sur Android

## Installation et lancement

À la racine du dépôt :

```bash
flutter pub get
flutter run
```

## Linux desktop

Sur Ubuntu, installez les outils nécessaires à la compilation :

```bash
sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev
flutter run -d linux
```

Dans un environnement sans affichage graphique, comme un Codespace standard,
vous pouvez compiler avec `flutter build linux --debug`, mais pas afficher la
fenêtre de l'application.

## Téléphone Android

Sur un ordinateur local, activez le débogage USB sur le téléphone, branchez-le
à cet ordinateur et vérifiez sa détection :

```bash
adb devices -l
flutter devices
flutter run -d <identifiant_du_téléphone>
```

ADB doit être installé sur la même machine qui a accès au câble USB. Dans un
environnement distant comme Codespaces, un téléphone branché à l'ordinateur
local n'est pas automatiquement transmis au conteneur.

Pour compiler un APK depuis un environnement distant, installez-y aussi le SDK
Android, puis lancez :

```bash
flutter build apk --release
```

L'APK généré se trouve dans
`build/app/outputs/flutter-apk/app-release.apk`. Il peut ensuite être transféré
sur le téléphone et installé manuellement ; cela ne permet pas le prévisualiser
en direct depuis Codespaces.

## Reconnaissance vidéo des signes

Sur Android, l'écran « Signes → Texte » peut capturer un signe avec la caméra.
Le modèle ONNX renvoie un embedding, pas directement une classe ni un mot :
l'application compare donc cet embedding à ceux calculés depuis les vidéos
annotées et affiche le mot de l'exemple le plus proche. Cette correspondance
est expérimentale, et sa similarité n'est pas un score de confiance calibré ;
le texte reconnu peut être corrigé dans l'écran.

Pour reconstruire les prototypes à partir des vidéos et fichiers `.npz` du
dossier de données fourni :

```bash
python -m pip install -r tool/sign_recognizer/requirements.txt
python tool/sign_recognizer/build_prototypes.py
```

Le script écrit les fichiers chargés par l'application dans `assets/models/`.
La reconnaissance vidéo nécessite Android 9 (API 28) ou ultérieur et
l'autorisation caméra.

## Structure

- `lib/` — application Flutter, écrans, état et thème
- `assets/images/` — images intégrées, accessibles hors ligne
- `design/` et `Design/` — références visuelles