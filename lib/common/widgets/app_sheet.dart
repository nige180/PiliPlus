import 'package:PiliPlus/common/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// 全 App 统一弹窗入口：
/// - 统一安全区与最大宽度，避免横屏/挖孔屏被裁切或弹窗过宽
/// - 继承全局 DialogTheme 的圆角和配色
/// - 保持与原生 `showDialog` 相同的参数语义，便于逐页迁移
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useSafeArea = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  TraversalEdgeBehavior? traversalEdgeBehavior,
  bool fullscreenDialog = false,
  bool? requestFocus,
  AnimationStyle? animationStyle,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useSafeArea: false,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
    traversalEdgeBehavior: traversalEdgeBehavior,
    fullscreenDialog: fullscreenDialog,
    requestFocus: requestFocus,
    animationStyle: animationStyle,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final dialogTheme = theme.dialogTheme;
      final constrainedTheme = theme.copyWith(
        dialogTheme: dialogTheme.copyWith(
          constraints:
              dialogTheme.constraints ??
              const BoxConstraints(maxWidth: 420, maxHeight: 720),
          insetPadding:
              dialogTheme.insetPadding ??
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        ),
      );
      return Theme(
        data: constrainedTheme,
        child: useSafeArea
            ? SafeArea(child: Builder(builder: builder))
            : Builder(builder: builder),
      );
    },
  );
}

/// 统一的底部面板入口：统一顶部圆角、安全区、键盘避让与拖拽把手。
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  double scrollControlDisabledMaxHeightRatio = 0.5,
  double? elevation,
  String? barrierLabel,
  bool useSafeArea = true,
  bool showDragHandle = true,
  bool isDismissible = true,
  bool enableDrag = true,
  Color? backgroundColor,
  Color? barrierColor,
  ShapeBorder? shape,
  Clip? clipBehavior,
  bool useRootNavigator = false,
  RouteSettings? routeSettings,
  BoxConstraints? constraints,
  AnimationController? transitionAnimationController,
  Offset? anchorPoint,
  AnimationStyle? sheetAnimationStyle,
  bool? requestFocus,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    scrollControlDisabledMaxHeightRatio: scrollControlDisabledMaxHeightRatio,
    elevation: elevation,
    barrierLabel: barrierLabel,
    useSafeArea: useSafeArea,
    showDragHandle: showDragHandle,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    backgroundColor: backgroundColor,
    barrierColor: barrierColor,
    shape:
        shape ??
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppMetric.sheetRadius),
          ),
        ),
    clipBehavior: clipBehavior ?? Clip.antiAlias,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    constraints: constraints,
    transitionAnimationController: transitionAnimationController,
    anchorPoint: anchorPoint,
    sheetAnimationStyle: sheetAnimationStyle,
    requestFocus: requestFocus,
    builder: builder,
  );
}
