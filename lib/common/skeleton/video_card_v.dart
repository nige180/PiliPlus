import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/skeleton/skeleton.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

class VideoCardVSkeleton extends StatelessWidget {
  const VideoCardVSkeleton({super.key, this.skeleton = true});

  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final color = ColorScheme.of(context).onInverseSurface;
    final child = Column(
      crossAxisAlignment: .start,
      children: [
        AspectRatio(
          aspectRatio: Style.aspectRatio,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: const .vertical(top: Style.imgRadius),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const .symmetric(
              horizontal: AppMetric.cardTextPadH,
              vertical: AppMetric.cardTextPadV,
            ),
            child: Column(
              crossAxisAlignment: .start,
              mainAxisAlignment: .spaceBetween,
              children: [
                Container(width: 200, height: 13, color: color),
                Container(
                  height: 13,
                  width: 140,
                  color: color,
                  margin: const .only(top: 5),
                ),
                const Spacer(),
                Row(
                  spacing: 6,
                  children: [
                    Container(
                      height: AppMetric.upBadgeHeight,
                      color: color,
                      width: 20,
                    ),
                    Flexible(
                      child: Container(height: 12, color: color, width: 75),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
    if (skeleton) return Skeleton(child: child);
    return child;
  }
}
