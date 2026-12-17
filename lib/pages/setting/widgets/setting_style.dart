import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shared spacing and type scale for category and detail settings pages.
abstract final class SettingStyle {
  static const rowPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 6);
  static const leadingSize = 36.0;
  static const leadingIconSize = 20.0;

  static TextStyle title(
    ThemeData theme, {
    bool enabled = true,
    bool strong = false,
  }) => theme.textTheme.titleMedium!.copyWith(
    fontSize: AppTextSize.bodyLarge,
    height: 1.35,
    fontWeight: strong ? FontWeight.w600 : FontWeight.w500,
    letterSpacing: 0,
    color: enabled
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: .72),
  );

  static TextStyle subtitle(ThemeData theme, {bool enabled = true}) =>
      theme.textTheme.bodySmall!.copyWith(
        fontSize: AppTextSize.bodySmall,
        height: 1.4,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: theme.colorScheme.onSurfaceVariant.withValues(
          alpha: enabled ? 1 : .65,
        ),
      );

  /// Right-hand values use one smaller weight than the row title.
  static TextStyle value(ThemeData theme, {bool enabled = true}) =>
      theme.textTheme.bodyMedium!.copyWith(
        fontSize: AppTextSize.bodySmall,
        height: 1.35,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        color: theme.colorScheme.onSurfaceVariant.withValues(
          alpha: enabled ? 1 : .6,
        ),
      );

  static Widget iconTile(
    ThemeData theme,
    Widget child, {
    Color? backgroundColor,
    Color? foregroundColor,
  }) => Container(
    width: leadingSize,
    height: leadingSize,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: backgroundColor ?? theme.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(AppMetric.controlRadius),
    ),
    child: IconTheme(
      data: IconThemeData(
        size: leadingIconSize,
        color: foregroundColor ?? theme.colorScheme.onSurfaceVariant,
      ),
      child: child,
    ),
  );

  static Widget trailing(
    ThemeData theme,
    Widget child, {
    bool enabled = true,
  }) => DefaultTextStyle.merge(
    style: value(theme, enabled: enabled),
    child: IconTheme.merge(
      data: IconThemeData(
        size: 20,
        color: theme.colorScheme.onSurfaceVariant.withValues(
          alpha: enabled ? 1 : .6,
        ),
      ),
      child: child,
    ),
  );

  static Widget chevron(ThemeData theme) => Icon(
    AppIcons.chevron,
    size: 20,
    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: .55),
  );
}

/// 设置项统一图标渲染：尺寸交给 SettingStyle，颜色继承 IconTheme，
/// 保证 191 个设置入口使用同一视觉规格。
class SettingIcon extends StatelessWidget {
  const SettingIcon(this.icon, {super.key, this.color});

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => Icon(
    icon,
    size: SettingStyle.leadingIconSize,
    color: color ?? IconTheme.of(context).color,
  );
}
