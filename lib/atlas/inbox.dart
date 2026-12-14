import 'package:material_ui/material_ui.dart';

/// Constrain dynamic server actions without reducing the title to an ellipsis.
class AtlasInboxTools extends StatelessWidget {
  const AtlasInboxTools({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth:
            (MediaQuery.sizeOf(context).width -
                    56 -
                    24 -
                    48 -
                    12 -
                    2 * MediaQuery.textScalerOf(context).scale(20))
                .clamp(48.0, 288.0)
                .toDouble(),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: IconButtonTheme(
          data: IconButtonThemeData(
            style: IconButton.styleFrom(
              foregroundColor: c.onSurface,
              minimumSize: const Size.square(48),
              iconSize: 22,
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }
}

class AtlasInboxTitle extends StatelessWidget {
  const AtlasInboxTitle({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(width: 4, height: 20, color: c.primary),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            '消息',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: c.onSurface,
              fontSize: 20,
              height: 1.2,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }
}
