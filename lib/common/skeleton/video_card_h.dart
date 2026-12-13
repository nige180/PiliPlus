import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/skeleton/skeleton.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

class VideoCardHSkeleton extends StatelessWidget {
  const VideoCardHSkeleton({super.key, this.skeleton = true});

  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final color = ColorScheme.of(context).onInverseSurface;
    final child = Padding(
      padding: const .symmetric(horizontal: Style.safeSpace, vertical: 8),
      child: Row(
        crossAxisAlignment: .center,
        children: [
          SizedBox(
            width: AppMetric.hCardCoverWidth,
            height: AppMetric.hCardCoverHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: Style.mdRadius,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const .fromLTRB(12, 0, 0, 0),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Container(
                    color: color,
                    width: 200,
                    height: 13,
                    margin: const .only(bottom: 5),
                  ),
                  Container(color: color, width: 150, height: 13),
                  const Spacer(),
                  Container(
                    color: color,
                    width: 100,
                    height: 13,
                    margin: const .only(bottom: 5),
                  ),
                  Row(
                    spacing: 8,
                    children: [
                      Container(color: color, width: 32, height: 13),
                      Container(color: color, width: 32, height: 13),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (skeleton) return Skeleton(child: child);
    return child;
  }
}
