import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:rising_star/main.dart';
import 'package:rising_star/state/app_state.dart';

void main() {
  testWidgets('Rising Star opens on the onboarding screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(RisingStarApp(appState: AppState()));

    expect(find.text("Tongasoa eto amin'ny Rising Star"), findsOneWidget);
  });
}
