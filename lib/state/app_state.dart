import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  static const _voiceInputChannel = MethodChannel('rising_star/voice_input');
  static const _voiceTranscriptEvents =
      EventChannel('rising_star/voice_transcripts');

  AppLang _lang = AppLang.mg;
  AppScreen _screen = AppScreen.onboarding;
  bool _largeText = true;
  bool _highContrast = true;
  bool _haptics = true;
  bool _flashAlert = true;
  bool _darkMode = true;
  int _contributionsCount = 12;
  final Set<String> _favorites = {'salama'};
  StreamSubscription<Object?>? _voiceTranscriptSubscription;
  String? _voiceTranscript;
  String? _voiceInputError;

  AppLang get lang => _lang;
  bool get isMg => _lang == AppLang.mg;
  AppScreen get screen => _screen;
  bool get largeText => _largeText;
  bool get highContrast => _highContrast;
  bool get haptics => _haptics;
  bool get flashAlert => _flashAlert;
  bool get darkMode => _darkMode;
  int get contributionsCount => _contributionsCount;
  Set<String> get favorites => _favorites;
  String? get voiceTranscript => _voiceTranscript;
  String? get voiceInputError => _voiceInputError;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('rs_lang');
    if (savedLang == 'fr') _lang = AppLang.fr;
    final onboarded = prefs.getBool('rs_onboarded') ?? false;
    _screen = onboarded ? AppScreen.accueil : AppScreen.onboarding;
    _largeText = prefs.getBool('rs_large_text') ?? true;
    _highContrast = prefs.getBool('rs_high_contrast') ?? true;
    _haptics = prefs.getBool('rs_haptics') ?? true;
    _flashAlert = prefs.getBool('rs_flash_alert') ?? true;
    _darkMode = prefs.getBool('rs_dark_mode') ?? true;
    _contributionsCount = prefs.getInt('rs_contributions') ?? 12;
    notifyListeners();

    if (defaultTargetPlatform != TargetPlatform.android) return;

    _voiceTranscriptSubscription = _voiceTranscriptEvents
        .receiveBroadcastStream()
        .listen(
          _acceptVoiceTranscript,
          onError: (Object error, StackTrace stackTrace) =>
              _handleVoiceInputError(error, stackTrace),
        );
    final initialTranscript =
        await _voiceInputChannel.invokeMethod<String>('getInitialVoiceTranscript');
    if (initialTranscript != null) {
      _acceptVoiceTranscript(initialTranscript);
    }
  }

  void _acceptVoiceTranscript(Object? event) {
    if (event is! String || event.trim().isEmpty) {
      _voiceInputError = 'The companion app sent an empty transcript.';
      _screen = AppScreen.voixSignes;
      notifyListeners();
      return;
    }

    _voiceTranscript = event.trim();
    _voiceInputError = null;
    _screen = AppScreen.voixSignes;
    notifyListeners();
  }

  void _handleVoiceInputError(Object error, StackTrace stackTrace) {
    _voiceInputError = error.toString();
    _screen = AppScreen.voixSignes;
    notifyListeners();
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        context: ErrorDescription('while receiving a companion call transcript'),
      ),
    );
  }

  @override
  void dispose() {
    _voiceTranscriptSubscription?.cancel();
    super.dispose();
  }

  void triggerHaptic() {
    if (_haptics) {
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> setLang(AppLang next) async {
    triggerHaptic();
    _lang = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('rs_lang', next.name);
  }

  Future<void> toggleLang() async {
    await setLang(_lang == AppLang.mg ? AppLang.fr : AppLang.mg);
  }

  void navigate(AppScreen next) {
    triggerHaptic();
    _screen = next;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    triggerHaptic();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('rs_onboarded', true);
    _screen = AppScreen.accueil;
    notifyListeners();
  }

  Future<void> setLargeText(bool v) async {
    triggerHaptic();
    _largeText = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('rs_large_text', v);
  }

  Future<void> setHighContrast(bool v) async {
    triggerHaptic();
    _highContrast = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('rs_high_contrast', v);
  }

  Future<void> setHaptics(bool v) async {
    _haptics = v;
    triggerHaptic();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('rs_haptics', v);
  }

  Future<void> setFlashAlert(bool v) async {
    triggerHaptic();
    _flashAlert = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('rs_flash_alert', v);
  }

  Future<void> toggleTheme() async {
    triggerHaptic();
    _darkMode = !_darkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('rs_dark_mode', _darkMode);
  }

  void toggleFavorite(String id) {
    triggerHaptic();
    if (_favorites.contains(id)) {
      _favorites.remove(id);
    } else {
      _favorites.add(id);
    }
    notifyListeners();
  }

  Future<void> incrementContributions() async {
    triggerHaptic();
    if (_contributionsCount < 200) {
      _contributionsCount++;
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('rs_contributions', _contributionsCount);
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
