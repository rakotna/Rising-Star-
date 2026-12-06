import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rising_star/main.dart';
import 'package:rising_star/data/sign_repository.dart';
import 'package:rising_star/data/voice_to_sign_backend.dart';
import 'package:rising_star/models/models.dart';
import 'package:rising_star/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SignRepository.instance.load();
  });

  test('the sign repository includes entries from the .sgn index', () {
    expect(SignRepository.instance.byId('aiza'), isNotNull);
    expect(SignRepository.instance.byId('aiza').avatarFile, 'aiza.sgn');
  });

  test('the voice backend matches indexed words on token boundaries', () async {
    final matches = await DictionaryVoiceToSignBackend(
      SignRepository.instance,
    ).translate('aiza', AppLang.mg);

    expect(matches.map((sign) => sign.titleMg), contains('Aiza'));
    expect(matches.map((sign) => sign.titleMg), isNot(contains('Ala')));
  });

  testWidgets('Rising Star opens on the onboarding screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(RisingStarApp(appState: AppState()));

    expect(find.text('Mifampiresaha tsy misy'), findsOneWidget);
    expect(find.text('sakana'), findsOneWidget);
  });

  testWidgets('the redesigned home screen renders without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final state = AppState();
    await state.completeOnboarding();
    await tester.pumpWidget(RisingStarApp(appState: state));
    await tester.pumpAndSettle();

    expect(find.text('Salama !'), findsOneWidget);
    expect(find.text('Tongasoa'), findsOneWidget);
    expect(find.text('Hery'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the home screen opens the ZIP-style sign detail screen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final state = AppState();
    await state.completeOnboarding();
    await tester.pumpWidget(RisingStarApp(appState: state));

    final detailButton = find.text('JEREO REHETRA');
    await tester.ensureVisible(detailButton);
    await tester.tap(detailButton);
    await tester.pumpAndSettle();

    expect(find.text('Au secours'), findsOneWidget);
    expect(find.text('Ahoana no hanaovana azy'), findsOneWidget);
    expect(find.text('Hampihatra amin’ny fakantsary'), findsOneWidget);
  });

  testWidgets('the voice bridge matches known phrases and labels misses',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await state.completeOnboarding();
    state.navigate(AppScreen.voixSignes);
    await tester.pumpWidget(RisingStarApp(appState: state));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Adika ho famantarana'));
    await tester.pumpAndSettle();
    expect(find.text('Ampidiro aloha ny lahatsoratra azo.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Salama');
    await tester.tap(find.text('Adika ho famantarana'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Famantarana mifanaraka'), findsOneWidget);
    expect(find.text('Bonjour / Salama'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'phrase inconnue');
    await tester.tap(find.text('Adika ho famantarana'));
    await tester.pumpAndSettle();
    expect(
        find.textContaining('Hampidirina eto ny maodely IA'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the voice bridge offers avatar playback for Tsingy',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await state.completeOnboarding();
    state.navigate(AppScreen.voixSignes);
    await tester.pumpWidget(RisingStarApp(appState: state));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Tsingy');
    await tester.tap(find.text('Adika ho famantarana'));
    await tester.pumpAndSettle();

    expect(find.text('Tsingy').last, findsOneWidget);
    expect(find.byKey(const ValueKey('play-sign-avatar')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the voice bridge recognizes signs from the .sgn index',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await state.completeOnboarding();
    state.navigate(AppScreen.voixSignes);
    await tester.pumpWidget(RisingStarApp(appState: state));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'aiza');
    await tester.tap(find.text('Adika ho famantarana'));
    await tester.pumpAndSettle();

    expect(find.text('Aiza'), findsOneWidget);
    expect(find.byKey(const ValueKey('play-sign-avatar')), findsOneWidget);
    expect(find.text('Ala'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
