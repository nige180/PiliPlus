import 'package:PiliPlus/utils/feed_back.dart';
import 'package:material_ui/material_ui.dart';

class ComBtn extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;
  final double width;
  final double height;
  final String? tooltip;
  final bool? toggled;

  const ComBtn({
    super.key,
    required this.icon,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.width = 34,
    this.height = 34,
    this.tooltip,
    this.toggled,
  });

  @override
  Widget build(BuildContext context) {
    final child = SizedBox(
      width: width,
      height: height,
      child: GestureDetector(
        onTap: onTap == null
            ? null
            : () {
                feedBackSelection();
                onTap!();
              },
        onLongPress: onLongPress == null
            ? null
            : () {
                feedBackLongPress(context);
                onLongPress!();
              },
        onSecondaryTap: onSecondaryTap,
        behavior: HitTestBehavior.opaque,
        child: icon,
      ),
    );
    Widget result = child;
    if (tooltip != null) {
      result = Tooltip(message: tooltip, child: result);
    }
    return Semantics(
      button: true,
      enabled: onTap != null,
      toggled: toggled,
      label: tooltip,
      child: result,
    );
  }
}
