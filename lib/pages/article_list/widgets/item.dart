import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/models/common/stat_type.dart';
import 'package:PiliPlus/models_new/article/article_list/article.dart';
import 'package:PiliPlus/pages/article/view.dart';
import 'package:material_ui/material_ui.dart';

class ArticleListItem extends StatelessWidget {
  const ArticleListItem({
    super.key,
    required this.item,
  });

  final ArticleListItemModel item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          final dynIdStr = item.dynIdStr;
          ArticlePage.toArticlePage(
            id: dynIdStr ?? item.id!.toString(),
            type: dynIdStr != null ? .opus : .read,
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Style.safeSpace,
            vertical: 4,
          ),
          child: Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.imageUrls?.isNotEmpty == true)
                AspectRatio(
                  aspectRatio: Style.aspectRatio,
                  child: LayoutBuilder(
                    builder: (context, boxConstraints) {
                      final src = item.imageUrls?.firstOrNull;
                      if (src == null) return const SizedBox.shrink();
                      return NetworkImgLayer(
                        src: src,
                        width: boxConstraints.maxWidth,
                        height: boxConstraints.maxHeight,
                      );
                    },
                  ),
                ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title!,
                      style: const TextStyle(
                        fontSize: AppTextSize.bodyLarge,
                        height: 1.42,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    if (item.summary != null)
                      Text(
                        item.summary!,
                        style: TextStyle(
                          fontSize: AppTextSize.bodySmall,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const Spacer(),
                    Row(
                      spacing: 16,
                      children: [
                        StatWidget(
                          value: item.stats?.view,
                          color: theme.colorScheme.onSurfaceVariant,
                          type: StatType.view,
                        ),
                        StatWidget(
                          type: StatType.like,
                          value: item.stats?.like,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        StatWidget(
                          type: StatType.reply,
                          value: item.stats?.reply,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
