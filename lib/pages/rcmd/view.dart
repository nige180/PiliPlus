import 'package:PiliPlus/common/app_icons.dart';

import 'dart:math' as math;

import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_v.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/jade/home_grid.dart';
import 'package:PiliPlus/pages/rcmd/controller.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/pages/home/home_bar_overlay.dart';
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
  double? _feedWidth;
  double _feedInset = 0;
  Widget? _feed;
  late final _layoutChanges = GStorage.setting.watch().where(
    (event) => const {
      SettingBoxKey.homeGridMode,
      SettingBoxKey.homeCompact,
      SettingBoxKey.homeShowStats,
      SettingBoxKey.homeSingleTitle,
      SettingBoxKey.recommendCardWidth,
      SettingBoxKey.savedRcmdTip,
      SettingBoxKey.enableSaveLastData,
    }.contains(event.key),
  );

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = ColorScheme.of(context);
    final overlayInset = HomeBarOverlayScope.topInsetOf(context);
    final child = ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = math.max(
            0.0,
            constraints.maxWidth - AppMetric.gridPadding * 2,
          );
          if (_feed == null || _feedWidth != width || _feedInset != overlayInset) {
            _feedWidth = width;
            _feedInset = overlayInset;
            _feed = Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppMetric.gridPadding,
              ),
              child: refreshIndicator(
                key: controller.refreshKey,
                edgeOffset: overlayInset,
                onRefresh: controller.onRefresh,
                child: CustomScrollView(
                  controller: controller.scrollController,
                  // Keep fewer off-screen cards alive: each extra cached card
                  // adds build, layout and layer cost during high-refresh scrolling.
                  cacheExtent: 250,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (overlayInset > 0)
                      SliverToBoxAdapter(
                        child: SizedBox(height: overlayInset),
                      ),
                    SliverPadding(
                      padding: .only(
                        top: Style.homeGridSpace,
                        bottom: MediaQuery.viewPaddingOf(context).bottom + 100,
                      ),
                      sliver: StreamBuilder(
                        stream: _layoutChanges,
                        builder: (context, snapshot) => Obx(
                          () =>
                              _buildBody(controller.loadingState.value, width),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return _feed!;
        },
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
            child: const Icon(AppIcons.refresh),
          ),
        ),
      );
    }
    return child;
  }

  Widget _buildBody(
    LoadingState<List<dynamic>?> loadingState,
    double viewportWidth,
  ) {
    if (loadingState case Error(:final errMsg)) {
      return HttpError(errMsg: errMsg, onReload: controller.onReload);
    }
    final items = loadingState.dataOrNull;
    if (loadingState is Success && (items == null || items.isEmpty)) {
      return HttpError(onReload: controller.onReload);
    }
    final compact = Pref.homeCompact;
    final lines = Pref.homeSingleTitle ? 1 : 2;
    final stats = Pref.homeShowStats;
    final colors = Theme.of(context).colorScheme;
    return HomeGrid(
      mode: Pref.homeGridMode,
      maxWidth: Pref.recommendCardWidth,
      viewportWidth: math.max(0.0, viewportWidth),
      itemCount: items?.length ?? 10,
      compact: compact,
      titleLines: lines,
      marker: items == null ? null : controller.lastRefreshAt,
      refresh: controller.toTopAndRefresh,
      loadMore: items == null ? null : controller.onLoadMore,
      itemBuilder: (context, index) {
        if (items == null) {
          final scaler = MediaQuery.textScalerOf(context);
          final titleHeight =
              (scaler.scale(AppMetric.cardTitleFontSize) *
                      AppMetric.cardTitleHeight)
                  .ceilToDouble() *
              lines;
          final authorHeight = math.max(
            AppMetric.homeAuthorMinHeight,
            (scaler.scale(AppMetric.authorSize) * AppMetric.authorHeight)
                .ceilToDouble(),
          );
          final placeholder = colors.surfaceContainerHighest;
          return Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Style.cardColor(Theme.of(context)),
              borderRadius: Style.cardRadius,
              border: Border.all(
                color: colors.outlineVariant,
                width: AppMetric.cardBorderWidth,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ColoredBox(color: placeholder),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppMetric.homeCardSidePad,
                    compact
                        ? AppMetric.homeCardTopGapCompact
                        : AppMetric.homeCardTopGap,
                    AppMetric.homeCardSidePad,
                    AppMetric.homeCardBottomPad,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: titleHeight,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            height: math.min(12, titleHeight),
                            decoration: BoxDecoration(
                              color: placeholder,
                              borderRadius: BorderRadius.circular(AppMetric.tagRadius),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: authorHeight,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 96,
                            height: 10,
                            decoration: BoxDecoration(
                              color: placeholder,
                              borderRadius: BorderRadius.circular(AppMetric.miniRadius),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        final item = items[index];
        return VideoCardV(
          key: ObjectKey(item),
          videoItem: item,
          compact: compact,
          titleLines: lines,
          showStats: stats,
          onRemove: () {
            final current = controller.loadingState.value.dataOrNull;
            if (current == null) return;
            final position = current.indexOf(item);
            if (position < 0) return;
            final split = controller.lastRefreshAt;
            if (split != null && position < split) {
              controller.lastRefreshAt = split - 1;
            }
            current.removeAt(position);
            controller.loadingState.refresh();
          },
        );
      },
    );
  }
}
