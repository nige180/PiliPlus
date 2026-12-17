import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/models_new/search/search_trending/list.dart';
import 'package:PiliPlus/utils/extension/string_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/feedback_utils.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

class SliverHotKeyword extends StatelessWidget {
  final List<SearchTrendingItemModel> hotSearchList;
  final Function? onClick;
  const SliverHotKeyword({
    super.key,
    required this.hotSearchList,
    this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.of(context);
    final cardColor = Theme.of(context).cardTheme.color ?? colors.surface;
    final style = TextStyle(
      fontSize: AppTextSize.label,
      color: colors.onSurfaceVariant,
    );

    late final cacheHeight = (MediaQuery.devicePixelRatioOf(context) * 15.0)
        .round();

    return SliverToBoxAdapter(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(15);
          final columns = scale > 20 || constraints.maxWidth < 300 ? 1 : 2;
          final width = (constraints.maxWidth - 8 * (columns - 1)) / columns;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in hotSearchList)
                SizedBox(
                  width: width,
                  height: 24 + scale * 1.6,
                  child: Material(
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppMetric.cardRadius),
                      side: BorderSide(
                        color: colors.outlineVariant,
                        width: AppMetric.cardBorderWidth,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Semantics(
                      button: true,
                      label: '搜索热词 ${i.showName}',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppMetric.cardRadius),
                        onTap: () {
                          feedBack();
                          onClick?.call(i.keyword);
                        },
                        onLongPress: () async {
                          feedBack();
                          await Clipboard.setData(
                            ClipboardData(text: i.keyword),
                          );
                          if (context.mounted) {
                            showAppSnackBar(
                              context,
                              '已复制热词「${i.showName}」',
                              duration: const Duration(seconds: 1),
                            );
                          }
                        },
                        child: Padding(
                          padding: const .only(left: 4, right: 10),
                          child: Tooltip(
                            message: i.showName,
                            child: Row(
                              children: [
                                Flexible(
                                  child: Padding(
                                    padding: const .only(left: 6, right: 2),
                                    child: Text(
                                      i.showName,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: AppTextSize.body,
                                        height: 1.35,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                                if (!i.icon.isNullOrEmpty)
                                  Padding(
                                    padding: const .only(left: 4),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 48,
                                      ),
                                      child: CachedNetworkImage(
                                        fit: BoxFit.contain,
                                        height: 15,
                                        memCacheHeight: cacheHeight,
                                        imageUrl: ImageUtils.thumbnailUrl(
                                          i.icon!,
                                        ),
                                        placeholder: (_, _) =>
                                            const SizedBox.shrink(),
                                      ),
                                    ),
                                  )
                                else if (i.showLiveIcon == true)
                                  Padding(
                                    padding: const .only(left: 4),
                                    child: Image.asset(
                                      Assets.livingRect,
                                      width: 48,
                                      height: 15,
                                      cacheHeight: cacheHeight,
                                    ),
                                  )
                                else if (i.recommendReason?.isNotEmpty == true)
                                  Flexible(
                                    child: Text(
                                      i.recommendReason!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: style,
                                    ),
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
          );
        },
      ),
    );
  }
}
