import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/models/common/badge_type.dart';
import 'package:PiliPlus/utils/extension/string_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:material_ui/material_ui.dart';

class PBadge extends StatelessWidget {
  final String? text;

  final bool isStack;
  final double? top;
  final double? right;
  final double? bottom;
  final double? left;
  final EdgeInsets? padding;

  final PBadgeType type;
  final PBadgeSize size;

  final double fontSize;
  final bool isBold;
  final double? textScaleFactor;

  const PBadge({
    super.key,
    required this.text,
    this.top,
    this.right,
    this.bottom,
    this.left,
    this.type = PBadgeType.primary,
    this.size = PBadgeSize.medium,
    this.isStack = true,
    this.fontSize = 11,
    this.isBold = true,
    this.textScaleFactor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    if (text.isNullOrEmpty) {
      return const SizedBox.shrink();
    }

    final colorScheme = ColorScheme.of(context);

    final Color bgColor;
    final Color color;
    Color borderColor = Colors.transparent;

    switch (type) {
      case PBadgeType.primary:
        bgColor = colorScheme.primary;
        color = colorScheme.onPrimary;
      case PBadgeType.secondary:
        bgColor = colorScheme.secondaryContainer.withValues(alpha: 0.5);
        color = colorScheme.onSecondaryContainer;
      case PBadgeType.gray:
        bgColor = const Color(0xA6000000);
        color = Colors.white;
      case PBadgeType.error:
        if (colorScheme.isDark) {
          bgColor = colorScheme.errorContainer;
          color = colorScheme.onErrorContainer;
        } else {
          bgColor = colorScheme.error;
          color = colorScheme.onError;
        }
      case PBadgeType.line_primary:
        color = colorScheme.primary;
        bgColor = Colors.transparent;
        borderColor = colorScheme.primary;
      case PBadgeType.line_secondary:
        color = colorScheme.secondary;
        bgColor = Colors.transparent;
        borderColor = colorScheme.secondary;
      case PBadgeType.free:
        bgColor = colorScheme.freeColor;
        color = Colors.white;
      case PBadgeType.shop:
        bgColor = colorScheme.secondaryContainer.withValues(alpha: 0.5);
        color = colorScheme.onSurfaceVariant;
      case PBadgeType.up:
        // 官方：灰色空心描边 + 灰字，框内透明
        color = colorScheme.isDark ? AppPalette.upTextDark : AppPalette.upTextLight;
        bgColor = Colors.transparent;
        borderColor = colorScheme.isDark
            ? AppPalette.upBorderDark
            : AppPalette.upBorderLight;
    }

    const defPaddingStyle = EdgeInsets.symmetric(vertical: 2, horizontal: 4);

    // 灰框身份标与作者名共用一条中心线。
    final bool isUp = type == PBadgeType.up;
    final BorderRadius br = isUp
        ? const .all(.circular(AppMetric.upBadgeRadius))
        : size == .small
        ? const .all(.circular(3))
        : const .all(.circular(4));

    Widget content = Container(
      height: isUp ? AppMetric.upBadgeHeight : null,
      alignment: isUp ? Alignment.center : null,
      padding: isUp
          ? const .symmetric(
              horizontal: AppMetric.upBadgePadH,
              vertical: 0,
            )
          : padding ?? defPaddingStyle,
      decoration: BoxDecoration(
        borderRadius: br,
        color: bgColor,
        border: .all(
          color: borderColor,
          width: isUp ? AppMetric.upBadgeBorderWidth : 1,
        ),
      ),
      child: Text(
        text!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textScaler: textScaleFactor != null ? .linear(textScaleFactor!) : isUp ? TextScaler.noScaling : null,
        style: TextStyle(
          height: 1,
          fontSize: isUp ? AppMetric.upBadgeFontSize : fontSize,
          color: color,
          fontWeight: isBold ? FontWeight.w600 : null,
        ),
        strutStyle: StrutStyle(
          leading: 0,
          height: 1,
          fontSize: isUp ? AppMetric.upBadgeFontSize : fontSize,
          fontWeight: isBold ? FontWeight.w600 : null,
        ),
      ),
    );
    if (isStack) {
      return Positioned(
        top: top,
        left: left,
        right: right,
        bottom: bottom,
        child: content,
      );
    } else {
      return content;
    }
  }
}
