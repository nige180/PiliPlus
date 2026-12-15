import 'package:flutter_displaymode/flutter_displaymode.dart';

/// Picks the highest refresh rate at the display's active resolution.
///
/// A legacy saved `auto` selection is treated as "not explicitly chosen", so
/// existing installs get high refresh by default. Once the user chooses a mode
/// in settings, that exact choice is respected on future launches.
DisplayMode resolveDisplayMode({
  required List<DisplayMode> supported,
  required DisplayMode active,
  String? saved,
  bool explicit = false,
}) {
  final physical = supported
      .where((mode) => mode != DisplayMode.auto && mode.refreshRate > 0)
      .toList(growable: false);
  if (physical.isEmpty) return DisplayMode.auto;

  DisplayMode? manual;
  if (saved != null) {
    for (final mode in supported) {
      if (mode != DisplayMode.auto && mode.toString() == saved) {
        manual = mode;
        break;
      }
    }
  }
  final choseAuto = saved == DisplayMode.auto.toString();
  if (explicit) {
    if (choseAuto) return DisplayMode.auto;
    if (manual != null) return manual;
  } else if (manual != null) {
    // Older builds stored real modes without an explicit marker.
    return manual;
  }

  DisplayMode bestOf(Iterable<DisplayMode> modes) {
    var best = modes.first;
    for (final mode in modes.skip(1)) {
      final higherRate = mode.refreshRate > best.refreshRate;
      final sameRate = mode.refreshRate == best.refreshRate;
      final larger = mode.width * mode.height > best.width * best.height;
      if (higherRate || (sameRate && larger)) best = mode;
    }
    return best;
  }

  final currentResolution = physical.where(
    (mode) => mode.width == active.width && mode.height == active.height,
  );
  return bestOf(currentResolution.isNotEmpty ? currentResolution : physical);
}
