import 'package:PiliPlus/common/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// 长按/二级菜单统一入口：统一的圆角、表面层级与阴影，避免各页面各自传样式。
Future<T?> showAppMenu<T>({
  required BuildContext context,
  required RelativeRect position,
  required List<PopupMenuEntry<T>> items,
  T? initialValue,
}) {
  final scheme = Theme.of(context).colorScheme;
  return showMenu<T>(
    context: context,
    position: position,
    items: items,
    initialValue: initialValue,
    elevation: 4,
    color: scheme.surfaceContainerHigh,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppMetric.cardRadius),
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
    ),
  );
}
