import 'package:PiliPlus/common/widgets/app_sheet.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/pages/dynamics_repost/view.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/request_utils.dart';
import 'package:PiliPlus/common/widgets/bili_official_icon.dart';
import 'package:material_ui/material_ui.dart';

class ActionPanel extends StatelessWidget {
  const ActionPanel({super.key, required this.item});
  final DynamicItemModel item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final outline = theme.colorScheme.onSurfaceVariant;
    final moduleStat = item.modules.moduleStat!;
    final forward = moduleStat.forward!;
    final comment = moduleStat.comment!;
    final like = moduleStat.like!;
    final labelStyle = TextStyle(
      fontSize: AppTextSize.bodySmall,
      height: 1.2,
      letterSpacing: 0,
      color: outline,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: theme.dividerColor,
            width: AppMetric.cardBorderWidth,
          ),
        ),
      ),
      child: SizedBox(
        height: AppMetric.dynamicActionHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: Builder(
                  builder: (context) {
                    return _DynAction(
                      icon: AppIcons.share,
                      label: forward.count != null
                          ? NumUtils.numFormat(forward.count)
                          : '转发',
                      color: outline,
                      labelStyle: labelStyle,
                      semanticLabel: '转发',
                      onTap: () => showAppBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (_) => RepostPanel(
                          item: item,
                          onSuccess: () {
                            int count = forward.count ?? 0;
                            forward.count = count + 1;
                            if (context.mounted) {
                              (context as Element?)?.markNeedsBuild();
                            }
                          },
                          replyInfo: item.basic?.replyInfo,
                          mentionItem: item.modules.moduleAuthor?.mentionItem,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: _DynAction(
                  icon: AppIcons.comment,
                  label: comment.count != null
                      ? NumUtils.numFormat(comment.count)
                      : '评论',
                  color: outline,
                  labelStyle: labelStyle,
                  semanticLabel: '评论',
                  onTap: () => PageUtils.pushDynDetail(
                    item,
                    isPush: true,
                    viewComment: true,
                  ),
                ),
              ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    final liked = like.status ?? false;
                    final color = liked ? primary : outline;
                    return _DynAction(
                      icon: liked ? AppIcons.likeActive : AppIcons.like,
                      color: color,
                      semanticLabel: liked ? '已赞' : '点赞',
                      labelStyle: labelStyle.copyWith(color: color),
                      label: like.count != null
                          ? NumUtils.numFormat(like.count)
                          : '点赞',
                      onTap: () => RequestUtils.onLikeDynamic(item, liked, () {
                        if (context.mounted) {
                          (context as Element?)?.markNeedsBuild();
                        }
                      }),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DynAction extends StatelessWidget {
  const _DynAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.labelStyle,
    required this.semanticLabel,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final TextStyle labelStyle;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetric.chipRadius),
        onTap: onTap,
        child: SizedBox(
          height: AppMetric.dynamicActionHeight,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BiliOfficialIcon(icon, size: 21, color: color),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: labelStyle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
