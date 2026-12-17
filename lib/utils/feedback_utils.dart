import 'package:PiliPlus/common/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// 全站统一的消息反馈条：圆角、悬浮、跟随主题，避免各处手写 SnackBar 样式。
void showAppSnackBar(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 2),
  SnackBarAction? action,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final scheme = Theme.of(context).colorScheme;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: duration,
        backgroundColor: scheme.inverseSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppMetric.controlRadius),
          ),
        ),
        content: Text(
          message,
          style: TextStyle(color: scheme.onInverseSurface),
        ),
        action: action,
      ),
    );
}

/// 破坏性操作统一的“撤销”反馈。优先在原生 Scaffold 上显示带操作按钮的
/// SnackBar；未处于 Scaffold 子树时静默降级，不抛异常。
void showUndoSnackBar(
  BuildContext context,
  String message, {
  required VoidCallback onUndo,
  String actionLabel = '撤销',
}) {
  showAppSnackBar(
    context,
    message,
    duration: const Duration(seconds: 4),
    action: SnackBarAction(label: actionLabel, onPressed: onUndo),
  );
}
