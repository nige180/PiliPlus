import 'dart:io' show Platform;

import 'package:PiliPlus/atlas/performance/display_mode_policy.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter/services.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';

/// Applies the selected display mode through both Flutter and the Android
/// window/surface APIs. Native code also persists the choice so a cold start
/// or activity resume does not briefly fall back to 60Hz.
abstract final class DisplayModeService {
  static const _channel = MethodChannel('atlas/display_mode');

  static Future<void> resolveAndApply() async {
    try {
      final modes = await FlutterDisplayMode.supported;
      final active = await FlutterDisplayMode.active;
      final saved = GStorage.setting.get(SettingBoxKey.displayMode) as String?;
      final explicit =
          GStorage.setting.get(SettingBoxKey.displayModeExplicit) == true;
      final target = resolveDisplayMode(
        supported: modes,
        active: active,
        saved: saved,
        explicit: explicit,
      );
      await apply(target);
    } on PlatformException catch (error) {
      if (kDebugMode) debugPrint('display mode unavailable: $error');
    } catch (error) {
      if (kDebugMode) debugPrint('display mode sync failed: $error');
    }
  }

  static Future<void> apply(DisplayMode target) async {
    final followSystem = target == DisplayMode.auto;
    if (Platform.isAndroid) {
      try {
        await _channel.invokeMethod<void>('applyDisplayMode', {
          'modeId': followSystem ? 0 : target.id,
          'refreshRate': followSystem ? 0.0 : target.refreshRate,
          'followSystem': followSystem,
        });
      } on MissingPluginException {
        // Unit tests do not register Android channels.
      } catch (error) {
        if (kDebugMode) debugPrint('native display mode failed: $error');
      }
      return;
    }
    try {
      await FlutterDisplayMode.setPreferredMode(target);
    } on PlatformException catch (error) {
      if (kDebugMode) debugPrint('display mode unavailable: $error');
    }
  }
}
