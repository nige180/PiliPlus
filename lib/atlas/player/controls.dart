import 'package:PiliPlus/common/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Keep a fixed art box; only the counter may scale down in a narrow cell.
class AtlasReaction extends StatelessWidget {
  const AtlasReaction({
    super.key,
    required this.art,
    required this.label,
    required this.active,
  });
  final Widget art, label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = ColorScheme.of(context);
    return Semantics(
      button: true,
      selected: active,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            height: 30,
            width: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: active ? c.primaryContainer : Colors.transparent,
            ),
            child: art,
          ),
          const SizedBox(height: 2),
          Flexible(
            child: SizedBox(
              height: 18,
              child: Center(
                child: FittedBox(fit: BoxFit.scaleDown, child: label),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reserve dedicated hit areas for chapter controls and the timeline.
class AtlasTimeline extends StatelessWidget {
  const AtlasTimeline({
    super.key,
    required this.track,
    required this.buttons,
    this.elapsed,
    this.total,
  });
  final Widget track, buttons;
  final Widget? elapsed, total;
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0x99000000)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppMetric.pagePadding, 8, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (elapsed != null && total != null)
              Row(
                children: [
                  Flexible(child: elapsed!),
                  const SizedBox(width: 12),
                  Expanded(flex: 5, child: track),
                  const SizedBox(width: 12),
                  Flexible(child: total!),
                ],
              )
            else
              track,
            const SizedBox(height: 6),
            buttons,
          ],
        ),
      ),
    );
  }
}
