# Rising Star

Application Flutter/Dart de communication visuelle, de traduction en langue des
signes et de sous-titrage pour les personnes sourdes et malentendantes à
Madagascar. L'interface est disponible en malgache et en français.

## Prérequis

- Flutter SDK 3.3 ou ultérieur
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

## Structure

- `lib/` — application Flutter, écrans, état et thème
- `assets/images/` — images intégrées, accessibles hors ligne
- `design/` et `Design/` — références visuelles