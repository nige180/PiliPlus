import 'package:PiliPlus/atlas/performance/display_mode_policy.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const active60 = DisplayMode(
    id: 1,
    width: 1080,
    height: 2400,
    refreshRate: 60,
  );
  const same60 = DisplayMode(id: 2, width: 1080, height: 2400, refreshRate: 60);
  const same90 = DisplayMode(id: 3, width: 1080, height: 2400, refreshRate: 90);
  const same120 = DisplayMode(
    id: 4,
    width: 1080,
    height: 2400,
    refreshRate: 120,
  );
  const qhd120 = DisplayMode(
    id: 5,
    width: 1440,
    height: 3200,
    refreshRate: 120,
  );
  const small144 = DisplayMode(
    id: 6,
    width: 720,
    height: 1600,
    refreshRate: 144,
  );

  test('default prefers highest refresh at the active resolution', () {
    final target = resolveDisplayMode(
      supported: const [DisplayMode.auto, same60, same90, same120, qhd120],
      active: active60,
    );
    expect(target, same120);
  });

  test('does not trade current resolution for another panel mode', () {
    final target = resolveDisplayMode(
      supported: const [DisplayMode.auto, same120, qhd120, small144],
      active: active60,
    );
    expect(target, same120);
  });

  test('falls back to highest refresh across modes', () {
    final target = resolveDisplayMode(
      supported: const [DisplayMode.auto, qhd120, small144],
      active: active60,
    );
    expect(target, small144);
  });

  test('legacy saved auto upgrades unless the user chose auto in settings', () {
    expect(
      resolveDisplayMode(
        supported: const [DisplayMode.auto, same60, same120],
        active: active60,
        saved: '${DisplayMode.auto}',
      ),
      same120,
    );
    expect(
      resolveDisplayMode(
        supported: const [DisplayMode.auto, same60, same120],
        active: active60,
        saved: '${DisplayMode.auto}',
        explicit: true,
      ),
      DisplayMode.auto,
    );
  });

  test('respects a saved physical mode and ignores stale IDs', () {
    expect(
      resolveDisplayMode(
        supported: const [DisplayMode.auto, same60, same120],
        active: active60,
        saved: '$same90',
      ),
      same120,
    );
    expect(
      resolveDisplayMode(
        supported: const [DisplayMode.auto, same60, same120],
        active: active60,
        saved: '$same90',
        explicit: true,
      ),
      same120,
    );
    expect(
      resolveDisplayMode(
        supported: const [DisplayMode.auto, same60, same90, same120],
        active: active60,
        saved: '$same60',
      ),
      same120,
    );
    expect(
      resolveDisplayMode(
        supported: const [DisplayMode.auto, same60, same90, same120],
        active: active60,
        saved: '$same60',
        explicit: true,
      ),
      same60,
    );
    expect(
      resolveDisplayMode(
        supported: const [DisplayMode.auto, same60, same90, same120],
        active: active60,
        saved: '$same90',
        explicit: true,
      ),
      same90,
    );
  });

  test('returns auto when the platform exposes only auto', () {
    expect(
      resolveDisplayMode(supported: const [DisplayMode.auto], active: active60),
      DisplayMode.auto,
    );
  });
}
