import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart'
    show HardwareKeyboard, LogicalKeyboardKey, SingleActivator;
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/widgets/app_sheet.dart';

/// 单条快捷键说明，供帮助弹窗与无障碍提示复用。
class AppShortcutBinding {
  const AppShortcutBinding(this.keys, this.description);

  final String keys;
  final String description;
}

/// 全局与播放器快捷键的统一说明与判定入口，避免两处各写一套。
abstract final class AppShortcuts {
  static const mainBindings = <AppShortcutBinding>[
    AppShortcutBinding('Ctrl/⌘ + R', '刷新首页推荐'),
    AppShortcutBinding('Ctrl/⌘ + F', '打开搜索'),
    AppShortcutBinding('Ctrl/⌘ + ,', '打开设置'),
    AppShortcutBinding('Ctrl/⌘ + H', '回到首页'),
    AppShortcutBinding('Ctrl/⌘ + D', '打开动态'),
    AppShortcutBinding('Ctrl/⌘ + M', '打开我的'),
    AppShortcutBinding('Ctrl/⌘ + 1~9', '切换底部导航'),
    AppShortcutBinding('Ctrl/⌘ + B', '返回上一页'),
    AppShortcutBinding('F1', '查看快捷键帮助'),
  ];

  static const playerBindings = <AppShortcutBinding>[
    AppShortcutBinding('空格', '播放 / 暂停'),
    AppShortcutBinding('F', '切换全屏'),
    AppShortcutBinding('D', '切换弹幕'),
    AppShortcutBinding('M', '静音 / 取消静音'),
    AppShortcutBinding('P', '桌面画中画'),
    AppShortcutBinding('S', '截图（全屏）'),
    AppShortcutBinding('L', '锁定 / 解锁控制栏'),
    AppShortcutBinding('← / →', '快退 / 快进'),
    AppShortcutBinding('↑ / ↓', '音量 + / -'),
    AppShortcutBinding('Shift + 1 / 2', '1x / 2x 倍速'),
    AppShortcutBinding('W / E', '投币 / 收藏'),
    AppShortcutBinding('Enter', '发送弹幕 / 跳过片段'),
  ];

  static bool isCommandPressed([HardwareKeyboard? keyboard]) {
    final k = keyboard ?? HardwareKeyboard.instance;
    return k.isMetaPressed || k.isControlPressed;
  }

  /// 文本输入框聚焦时，全局单键/组合键不得抢占输入。
  static bool shouldIgnoreGlobalShortcut() {
    final focus = FocusManager.instance.primaryFocus;
    return focus?.context?.widget is EditableText;
  }

  static void showHelp(BuildContext context) {
    if (!context.mounted) return;
    showAppDialog<void>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        Widget section(String title, List<AppShortcutBinding> items) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.description,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      item.keys,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 460,
              maxHeight: 640,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 12, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '快捷键',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: '关闭',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                  ),
                  section('全局', mainBindings),
                  section('播放器', playerBindings),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 为页面树提供统一的焦点遍历顺序与全局快捷键入口。
class AppShortcutScope extends StatelessWidget {
  const AppShortcutScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(),
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          SingleActivator(LogicalKeyboardKey.f1): () =>
              AppShortcuts.showHelp(context),
          SingleActivator(LogicalKeyboardKey.slash, shift: true): () =>
              AppShortcuts.showHelp(context),
        },
        child: child,
      ),
    );
  }
}
