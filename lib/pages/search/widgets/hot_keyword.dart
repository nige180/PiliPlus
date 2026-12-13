import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/models_new/search/search_trending/list.dart';
import 'package:PiliPlus/utils/extension/string_ext.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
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
    late final style = TextStyle(
      fontSize: 12,
      color: ColorScheme.of(context).outline,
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
            children: [
              for (final i in hotSearchList)
                SizedBox(
                  width: width,
                  height: 24 + scale * 1.6,
                  child: Material(
                    type: .transparency,
                    borderRadius: const .all(.circular(10)),
                    child: InkWell(
                      borderRadius: const .all(.circular(10)),
                      onTap: () => onClick?.call(i.keyword),
                      child: Padding(
                        padding: const .only(left: 2, right: 10),
                        child: Tooltip(
                          message: i.showName,
                          child: Row(
                            children: [
                              Flexible(
                                child: Padding(
                                  padding: const .fromLTRB(6, 12, 0, 12),
                                  child: Text(
                                    i.showName,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: const TextStyle(fontSize: 15),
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
            ],
          );
        },
      ),
    );
  }
}
