import 'package:PiliPlus/atlas/feed.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_h.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/home_tab_type.dart';
import 'package:PiliPlus/models/model_hot_video_item.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/hot/controller.dart';
import 'package:PiliPlus/pages/rank/view.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/pages/home/home_bar_overlay.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class HotPage extends StatefulWidget {
  const HotPage({super.key});

  @override
  State<HotPage> createState() => _HotPageState();
}

class _HotPageState extends State<HotPage>
    with AutomaticKeepAliveClientMixin, GridMixin {
  final HotController controller = Get.put(HotController());

  @override
  bool get wantKeepAlive => true;

  Widget _buildEntranceItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: AtlasDestination(icon: icon, title: title, onTap: onTap),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final overlayInset = HomeBarOverlayScope.topInsetOf(context);
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: refreshIndicator(
        key: controller.refreshKey,
        edgeOffset: overlayInset,
        onRefresh: controller.onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          controller: controller.scrollController,
          slivers: [
            if (overlayInset > 0)
              SliverToBoxAdapter(child: SizedBox(height: overlayInset)),
            if (Pref.showHotRcmd)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppMetric.pagePaddingCompact,
                    10,
                    12,
                    6,
                  ),
                  child: Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildEntranceItem(
                        icon: AppIcons.leaderboard,
                        title: '排行榜',
                        onTap: () {
                          try {
                            final homeController = Get.find<HomeController>();
                            final index = homeController.tabs.indexOf(
                              HomeTabType.rank,
                            );
                            if (index != -1) {
                              homeController.tabController.animateTo(index);
                            } else {
                              Get.to(
                                SimpleScaffold(
                                  appBar: AppBar(
                                    title: const Text(
                                      '排行榜',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  body: const ViewSafeArea(child: RankPage()),
                                ),
                              );
                            }
                          } catch (_) {}
                        },
                      ),
                      _buildEntranceItem(
                        icon: AppIcons.calendarToday,
                        title: '每周必看',
                        onTap: () => Get.toNamed('/popularSeries'),
                      ),
                      _buildEntranceItem(
                        icon: AppIcons.premium,
                        title: '入站必刷',
                        onTap: () => Get.toNamed('/popularPrecious'),
                      ),
                      _buildEntranceItem(
                        icon: AppIcons.watchLater,
                        title: '稍后再看',
                        onTap: () => Get.toNamed('/later'),
                      ),
                    ],
                  ),
                ),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppMetric.cardGap,
                2,
                AppMetric.cardGap,
                MediaQuery.viewPaddingOf(context).bottom + 100,
              ),
              sliver: Obx(() => _buildBody(controller.loadingState.value)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(LoadingState<List<HotVideoItemModel>?> loadingState) {
    return switch (loadingState) {
      Loading() => gridSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemBuilder: (context, index) {
                  if (index == response.length - 1) {
                    controller.onLoadMore();
                  }
                  return VideoCardH(
                    videoItem: response[index],
                    onRemove: () => controller.loadingState
                      ..value.data!.removeAt(index)
                      ..refresh(),
                  );
                },
                itemCount: response.length,
              )
            : AtlasFeedNotice(title: '暂无热门视频', reload: controller.onReload),
      Error(:final errMsg) => AtlasFeedNotice(
        title: '热门视频加载失败',
        error: errMsg?.toString() ?? '',
        reload: controller.onReload,
      ),
    };
  }
}
