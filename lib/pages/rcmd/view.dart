import 'package:PiliPlus/common/skeleton/video_card_v.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/typography.dart';
import 'package:PiliPlus/common/widgets/bili_icon.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_v.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/pages/rcmd/controller.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class RcmdPage extends StatefulWidget {
  const RcmdPage({super.key});

  @override
  State<RcmdPage> createState() => _RcmdPageState();
}

class _RcmdPageState extends State<RcmdPage>
    with AutomaticKeepAliveClientMixin {
  final controller = Get.put(RcmdController());

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = ColorScheme.of(context);
    final child = Container(
      clipBehavior: .hardEdge,
      margin: const .symmetric(horizontal: Style.safeSpace),
      decoration: const BoxDecoration(borderRadius: Style.mdRadius),
      child: refreshIndicator(
        key: controller.refreshKey,
        onRefresh: controller.onRefresh,
        child: CustomScrollView(
          controller: controller.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const .fromLTRB(
                Style.listPadding,
                Style.listPadding,
                Style.listPadding,
                100,
              ),
              sliver: Obx(
                () => _buildBody(
                  context,
                  colorScheme,
                  controller.loadingState.value,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (PlatformUtils.isDesktop && Pref.showRefreshFAB) {
      return ScaffoldLayout(
        body: child,
        fab: Padding(
          padding: const .only(
            right: kFloatingActionButtonMargin,
            bottom: 80 + kFloatingActionButtonMargin,
          ),
          child: FloatingActionButton(
            tooltip: '刷新',
            onPressed: controller.toTopAndRefresh,
            backgroundColor: colorScheme.secondaryContainer,
            foregroundColor: colorScheme.onSecondaryContainer,
            child: const Icon(Icons.refresh),
          ),
        ),
      );
    }
    return child;
  }

  late final gridDelegate = SliverGridDelegateWithExtentAndRatio(
    mainAxisSpacing: Style.gridGapY,
    crossAxisSpacing: Style.cardSpace,
    maxCrossAxisExtent: Pref.recommendCardWidth,
    childAspectRatio: Style.aspectRatio,
    mainAxisExtent: MediaQuery.textScalerOf(context).scale(90),
  );

  /// 栅格实际列数，算法与 [SliverGridDelegateWithExtentAndRatio] 保持一致。
  /// 390dp 屏 + 240dp 上限 = 2 列，卡宽约 173dp，需要压缩字号。
  bool _isCompactGrid(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = (width / (Pref.recommendCardWidth + Style.cardSpace))
        .ceil();
    return columns > 1;
  }

  Widget _buildBody(
    BuildContext context,
    ColorScheme colorScheme,
    LoadingState<List<dynamic>?> loadingState,
  ) {
    final compact = _isCompactGrid(context);
    return switch (loadingState) {
      Loading() => _buildSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? _buildGrid(context, response, compact)
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }

  /// 官方做法：上次看到的位置是一条通栏提示，横跨两列，而不是占一个格子
  Widget _buildGrid(
    BuildContext context,
    List<dynamic> response,
    bool compact,
  ) {
    Widget card(int realIndex) => VideoCardV(
      videoItem: response[realIndex],
      compact: compact,
      onRemove: () {
        if (controller.lastRefreshAt != null &&
            realIndex < controller.lastRefreshAt!) {
          controller.lastRefreshAt = controller.lastRefreshAt! - 1;
        }
        controller.loadingState
          ..value.data!.removeAt(realIndex)
          ..refresh();
      },
    );

    final tipIndex = controller.lastRefreshAt;
    if (tipIndex == null || tipIndex <= 0 || tipIndex > response.length) {
      return SliverGrid.builder(
        gridDelegate: gridDelegate,
        itemBuilder: (context, index) {
          if (index == response.length - 1) {
            controller.onLoadMore();
          }
          return card(index);
        },
        itemCount: response.length,
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverGrid.builder(
          gridDelegate: gridDelegate,
          itemBuilder: (context, index) => card(index),
          itemCount: tipIndex,
        ),
        SliverToBoxAdapter(child: _refreshTip(context)),
        SliverGrid.builder(
          gridDelegate: gridDelegate,
          itemBuilder: (context, index) {
            final realIndex = tipIndex + index;
            if (realIndex == response.length - 1) {
              controller.onLoadMore();
            }
            return card(realIndex);
          },
          itemCount: response.length - tipIndex,
        ),
      ],
    );
  }

  /// 通栏「上次看到这里 · 点击刷新」：图标 + 灰字 + 主色动作，上下留白与卡片行间距一致
  Widget _refreshTip(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => controller
        ..animateToTop()
        ..onRefresh(),
      child: Container(
        height: 36,
        margin: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BiliIconWidget(
              BiliIcon.replay,
              size: 14,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              '上次看到这里',
              style: AppTypography.caption.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '点击刷新',
              style: AppTypography.caption.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 1),
            Icon(
              Icons.arrow_upward_rounded,
              size: 14,
              color: colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget get _buildSkeleton => SliverGrid(
    gridDelegate: gridDelegate,
    delegate: const SliverSingleChildDelegate(
      count: 10,
      child: VideoCardVSkeleton(),
    ),
  );
}
