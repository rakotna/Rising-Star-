import 'package:material_ui/material_ui.dart';
import 'models/models.dart';
import 'screens/accueil_screen.dart';
import 'screens/appel_screen.dart';
import 'screens/contribuer_screen.dart';
import 'screens/conversation_screen.dart';
import 'screens/dictionnaire_screen.dart';
import 'screens/entretien_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/parametres_screen.dart';
import 'screens/reunion_screen.dart';
import 'screens/signes_texte_screen.dart';
import 'screens/urgence_screen.dart';
import 'screens/voice_to_sign_screen.dart';
import 'screens/voix_texte_screen.dart';
import 'data/sign_repository.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/app_background.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SignRepository.instance.load();
  final appState = AppState();
  await appState.init();
  runApp(RisingStarApp(appState: appState));
}

class RisingStarApp extends StatelessWidget {
  final AppState appState;

  const RisingStarApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: appState,
      child: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'SignMada',
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: appState.darkMode ? ThemeMode.dark : ThemeMode.light,
            builder: (context, child) {
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler:
                      TextScaler.linear(appState.largeText ? 1.12 : 1.0),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppBackground(isDark: appState.darkMode),
                    child ?? const SizedBox.shrink(),
                  ],
                ),
              );
            },
            home: _buildCurrentScreen(appState.screen, appState),
          );
        },
      ),
    );
  }

  Widget _buildCurrentScreen(AppScreen screen, AppState appState) {
    switch (screen) {
      case AppScreen.onboarding:
        return const OnboardingScreen();
      case AppScreen.accueil:
        return const AccueilScreen();
      case AppScreen.signesTexte:
        return const SignesTexteScreen();
      case AppScreen.voixSignes:
        return VoiceToSignScreen(
          initialTranscript: appState.voiceTranscript,
          inputError: appState.voiceInputError,
        );
      case AppScreen.voixTexte:
        return const VoixTexteScreen();
      case AppScreen.conversation:
        return const ConversationScreen();
      case AppScreen.appel:
        return const AppelScreen();
      case AppScreen.dictionnaire:
        return const DictionnaireScreen();
      case AppScreen.urgence:
        return const UrgenceScreen();
      case AppScreen.reunion:
        return const ReunionScreen();
      case AppScreen.entretien:
        return const EntretienScreen();
      case AppScreen.contribuer:
        return const ContribuerScreen();
      case AppScreen.parametres:
        return const ParametresScreen();
    }
  }
}
