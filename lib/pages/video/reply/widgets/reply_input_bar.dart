import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:material_ui/material_ui.dart';

class ReplyInputBar extends StatelessWidget {
  const ReplyInputBar({
    super.key,
    required this.onTap,
    this.hint = '发一条友善的评论',
    this.avatar,
    this.enabled = true,
  });

  final VoidCallback onTap;
  final String hint;
  final Widget? avatar;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = ColorScheme.of(context);
    final ink = enabled ? c.onSurfaceVariant : Theme.of(context).disabledColor;
    return Material(
      color: Style.cardColor(Theme.of(context)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              if (avatar != null) ...[
                SizedBox.square(dimension: 32, child: avatar),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Semantics(
                  button: true,
                  enabled: enabled,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppMetric.tagRadius),
                    onTap: enabled
                        ? () {
                            feedBack();
                            onTap();
                          }
                        : null,
                    child: Ink(
                      decoration: BoxDecoration(
                        color: c.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppMetric.tagRadius),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  enabled ? hint : '当前无法评论',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppTextSize.body,
                                    height: 1.4,
                                    color: ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                enabled ? AppIcons.edit : AppIcons.lock,
                                size: 20,
                                color: enabled ? c.primary : ink,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
