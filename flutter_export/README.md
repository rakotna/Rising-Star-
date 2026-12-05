# Rising Star — Export Flutter / Dart

Ce dossier contient l'application complète **Rising Star** (12 écrans bilingues Malagasy / Français, thèmes clair et sombre, accessibilité visuelle et haptique) convertie en Flutter / Dart.

## Installation rapide

1. Assurez-vous d'avoir Flutter SDK (>= 3.3.0) installé.
2. Depuis ce dossier (`flutter_export/`), générez les plateformes Android / iOS si nécessaire :
   ```bash
   flutter create .
   ```
3. Installez les dépendances :
   ```bash
   flutter pub get
   ```
4. Lancez l'application :
   ```bash
   flutter run
   ```

## Écrans inclus (`lib/screens/`)

1. `onboarding_screen.dart` — Onboarding en 3 étapes (Bienvenue, Langue MG/FR, Autorisations)
2. `accueil_screen.dart` — Accueil & navigation principale
3. `signes_texte_screen.dart` — Signes → Texte / Voix avec `CustomPainter` de repères mains/épaules
4. `voix_texte_screen.dart` — Voix → Texte en direct et historique de transcription
5. `conversation_screen.dart` — Conversation mixte (voix transcrite, signes, texte, phrases rapides)
6. `appel_screen.dart` — Appel vidéo en temps réel avec sous-titres en direct et mode texte seul
7. `dictionnaire_screen.dart` — Dictionnaire de signes MG/FR avec recherche, filtres, vitesse 0,5x/1x et favoris
8. `urgence_screen.dart` — Alerte d'urgence plein écran (Incendie / Médical)
9. `reunion_screen.dart` — Mode Réunion / Événement avec demande de parole visuelle
10. `entretien_screen.dart` — Mode Entretien avec affichage géant et réponses rapides
11. `contribuer_screen.dart` — Contribution communautaire avec compte à rebours 3-2-1 et consentement
12. `parametres_screen.dart` — Paramètres & Accessibilité (grand texte, contraste élevé, haptique, flash, mode sombre)
