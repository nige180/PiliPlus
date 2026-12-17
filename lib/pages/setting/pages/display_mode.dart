import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/app_icons.dart';

import 'dart:async';

import 'package:PiliPlus/atlas/performance/display_mode_policy.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/services/display_mode_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

class SetDisplayMode extends StatefulWidget {
  const SetDisplayMode({super.key});

  @override
  State<SetDisplayMode> createState() => _SetDisplayModeState();
}

class _SetDisplayModeState extends State<SetDisplayMode> {
  List<DisplayMode> modes = <DisplayMode>[];
  DisplayMode active = DisplayMode.auto;
  DisplayMode preferred = DisplayMode.auto;

  final Box setting = GStorage.setting;

  @override
  void initState() {
    super.initState();
    unawaited(init());
  }

  Future<void> init() async {
    try {
      final available = await FlutterDisplayMode.supported;
      final current = await FlutterDisplayMode.active;
      final selected = resolveDisplayMode(
        supported: available,
        active: current,
        saved: setting.get(SettingBoxKey.displayMode) as String?,
        explicit: setting.get(SettingBoxKey.displayModeExplicit) == true,
      );
      await DisplayModeService.apply(selected);
      if (!mounted) return;
      setState(() {
        modes = available;
        active = current;
        preferred = selected;
      });
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint(e.toString());
    }
  }

  Future<void> _applyMode(DisplayMode mode) async {
    try {
      await DisplayModeService.apply(mode);
      await setting.put(SettingBoxKey.displayMode, mode.toString());
      await setting.put(SettingBoxKey.displayModeExplicit, true);
      preferred = mode;
      await Future<void>.delayed(const Duration(milliseconds: 180));
      final current = await FlutterDisplayMode.active;
      if (!mounted) return;
      setState(() => active = current);
    } on PlatformException catch (e) {
      if (kDebugMode) debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final textTheme = theme.textTheme;
    final canRequestMore =
        active != DisplayMode.auto &&
        preferred != DisplayMode.auto &&
        active.refreshRate < preferred.refreshRate;
    return SimpleScaffold(
      appBar: AppBar(
        title: const Text('屏幕帧率', maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        crossAxisAlignment: .start,
        children: [
          Container(
            margin: const .fromLTRB(AppMetric.pagePadding, 12, 16, 8),
            padding: const .all(14),
            decoration: BoxDecoration(
              color: c.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppMetric.cardRadius),
            ),
            child: Row(
              crossAxisAlignment: .start,
              children: [
                Icon(AppIcons.speed, size: 22, color: c.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    spacing: 4,
                    children: [
                      Text(
                        '优先高刷新率',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        active == DisplayMode.auto
                            ? '当前由系统自动决定刷新率。'
                            : '当前运行 ${active.width}×${active.height} · '
                                  '${active.refreshRate.toInt()}Hz；默认选择当前分辨率下的最高刷新率。',
                        style: textTheme.labelMedium?.copyWith(
                          fontSize: AppTextSize.bodySmall,
                          height: 1.45,
                          color: c.onSurfaceVariant,
                        ),
                      ),
                      if (canRequestMore)
                        Text(
                          '系统尚未切到 ${preferred.refreshRate.toInt()}Hz，请重启应用；仍无效时检查系统省电模式。',
                          style: textTheme.labelMedium?.copyWith(
                            fontSize: AppTextSize.bodySmall,
                            height: 1.45,
                            color: c.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RadioGroup<DisplayMode>(
              onChanged: (newMode) {
                if (newMode != null) unawaited(_applyMode(newMode));
              },
              groupValue: preferred,
              child: ListView.builder(
                itemCount: modes.length,
                padding: .only(
                  bottom: MediaQuery.viewPaddingOf(context).bottom,
                ),
                itemBuilder: (context, index) {
                  final mode = modes[index];
                  final isAuto = mode == DisplayMode.auto;
                  final isSelected =
                      !isAuto &&
                      mode.width == preferred.width &&
                      mode.height == preferred.height &&
                      mode.refreshRate == preferred.refreshRate;
                  final isActive =
                      !isAuto &&
                      mode.width == active.width &&
                      mode.height == active.height &&
                      mode.refreshRate == active.refreshRate;
                  final label = isAuto
                      ? '自动（跟随系统）'
                      : '${mode.width} × ${mode.height} · ${mode.refreshRate.toInt()}Hz';
                  final subtitle = isAuto
                      ? '由系统或省电模式决定刷新率'
                      : isSelected
                      ? '当前选择'
                      : isActive
                      ? '系统当前使用'
                      : null;
                  return RadioListTile<DisplayMode>(
                    value: mode,
                    title: Text(label),
                    subtitle: subtitle == null ? null : Text(subtitle),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
