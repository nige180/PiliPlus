import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

Widget selectMask(
  ColorScheme colorScheme,
  bool checked, {
  BorderRadiusGeometry borderRadius = Style.mdRadius,
}) {
  return IgnorePointer(
    ignoring: !checked,
    child: ExcludeSemantics(
      excluding: !checked,
      child: AnimatedOpacity(
        opacity: checked ? 1 : 0,
        duration: AppMotion.normal,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            color: AppOverlayPalette.scrimSoft,
          ),
          child: AnimatedScale(
            scale: checked ? 1 : 0,
            duration: AppMotion.slow,
            curve: Curves.easeInOut,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainer.withValues(alpha: 0.85),
                shape: BoxShape.circle,
              ),
              child: Icon(
                AppIcons.doneAll,
                color: colorScheme.primary,
                semanticLabel: '取消选择',
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
