import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:material_ui/material_ui.dart';

class DanmakuInputBar extends StatelessWidget {
  const DanmakuInputBar({
    super.key,
    required this.onTap,
    this.hint = '发个友善的弹幕见证当下',
    this.enabled = true,
  });

  final VoidCallback onTap;
  final String hint;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled
          ? () {
              feedBack();
              onTap();
            }
          : null,
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxWidth < 96;
          return Container(
            height: 36,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 10),
            decoration: BoxDecoration(
              color: const Color(0xA6000000),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.white38, width: .7),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  flex: compact ? 1 : 0,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Icon(
                      enabled ? AppIcons.edit : AppIcons.lockOutline,
                      size: 18,
                      color: enabled ? Colors.white : Colors.white54,
                      semanticLabel: compact
                          ? (enabled ? hint : '当前无法发送弹幕')
                          : null,
                    ),
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      enabled ? hint : '当前无法发送弹幕',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: enabled ? Colors.white : Colors.white54,
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class DanmakuTextAction extends StatelessWidget {
  const DanmakuTextAction({
    super.key,
    required this.label,
    this.onTap,
  });

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppMetric.fsTextActionPadH,
        vertical: AppMetric.fsTextActionPadV,
      ),
      child: Text(
        label,
        maxLines: 1,
        style: const TextStyle(
          fontSize: AppMetric.fsTextActionFontSize,
          height: 1.1,
          color: Colors.white,
        ),
      ),
    );
    if (onTap == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        feedBack();
        onTap!();
      },
      child: child,
    );
  }
}
