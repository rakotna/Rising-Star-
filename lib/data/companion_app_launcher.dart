import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class CompanionAppLauncher {
  static const packageName = 'mg.risignstar.app';
  static const _channel = MethodChannel('rising_star/companion_app');

  Future<void> open() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError('The companion APK is available on Android only.');
    }

    await _channel.invokeMethod<void>('openCompanion');
  }
}
