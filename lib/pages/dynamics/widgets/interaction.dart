import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/widgets/gesture/tap_gesture_recognizer.dart';
import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/common/widgets/bili_official_icon.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:material_ui/material_ui.dart';

Widget dynInteraction({
  required ThemeData theme,
  required List<ModuleInteractionItem> items,
}) {
  try {
    Widget child;
    if (items.length > 1) {
      child = Column(
        spacing: 3,
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: items.map((e) => _item(theme, e)).toList(),
      );
    } else {
      child = _item(theme, items.single);
    }
    return Container(
      padding: const .symmetric(horizontal: 10, vertical: 8),
      margin: const .fromLTRB(14, 2, 14, 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppMetric.chipRadius),
      ),
      child: child,
    );
  } catch (e) {
    if (kDebugMode) {
      return Text(
        'interaction error: $e',
        style: TextStyle(color: theme.colorScheme.error),
      );
    }
    return const SizedBox.shrink();
  }
}

Widget _item(
  ThemeData theme,
  ModuleInteractionItem item,
) {
  return Text.rich(
    style: const TextStyle(fontSize: AppTextSize.bodySmall, height: 1.4),
    strutStyle: const StrutStyle(fontSize: AppTextSize.bodySmall, height: 1.4, leading: 0),
    TextSpan(
      children: [
        WidgetSpan(
          alignment: .middle,
          child: Padding(
            padding: const .only(right: 6),
            child: BiliOfficialIcon(
              size: 13,
              color: theme.colorScheme.onSurfaceVariant,
              switch (item.type) {
                1 => AppIcons.comment,
                _ => AppIcons.like,
              },
            ),
          ),
        ),
        ...item.desc!.richTextNodes!.map(
          (e) {
            final isAt = e.type == 'RICH_TEXT_NODE_TYPE_AT';
            return TextSpan(
              text: e.origText,
              style: isAt
                  ? TextStyle(color: theme.colorScheme.blue)
                  : TextStyle(color: theme.colorScheme.onSurfaceVariant),
              recognizer: isAt
                  ? (NoDeadlineTapGestureRecognizer()
                      ..onTap = () => Get.toNamed('/member?mid=${e.rid}'))
                  : null,
            );
          },
        ),
      ],
    ),
  );
}
