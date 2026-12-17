import 'package:PiliPlus/jade/surfaces.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/custom_height_widget.dart';

import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/home/home_bar_overlay.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends CommonPageState<HomePage>
    with AutomaticKeepAliveClientMixin {
  late ColorScheme _colorScheme;
  final _homeController = Get.putOrFind(HomeController.new);
  final _mainController = Get.find<MainController>();

  @override
  bool get wantKeepAlive => true;

  int _lastTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _lastTabIndex = _homeController.tabController.index;
    _homeController.tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _homeController.tabController.removeListener(_onTabChanged);
    super.dispose();
  }

  void _onTabChanged() {
    final index = _homeController.tabController.index;
    if (index == _lastTabIndex) return;
    _lastTabIndex = index;
    // 新频道从顶部开始，悬浮顶栏也一并复位为展开状态。
    final offset = _mainController.barOffset;
    if (offset != null && offset.value != 0) {
      offset.value = 0;
    }
  }

  /// 仅 hideTopBar 的 sync 模式需要消费共享的 barOffset。
  @override
  bool get usesTopBarOffset =>
      _homeController.hideTopBar && _homeController.showTopBar == null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  Widget _buildHeader() {
    return Obx(
      () => JadeHeader(
        avatar: userAvatar(
          colorScheme: _colorScheme,
          mainController: _mainController,
        ),
        messages: msgBadge(_mainController),
        hint: _homeController.defaultSearch.value,
        onSearch: () => Get.toNamed(
          '/search',
          parameters: _homeController.enableSearchWord
              ? {'hintText': _homeController.defaultSearch.value}
              : null,
        ),
      ),
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    if (_homeController.tabs.length <= 1) {
      return const SizedBox(height: 6);
    }
    return Material(
      color: Style.cardColor(theme),
      child: SizedBox(
        height: 44,
        width: double.infinity,
        child: TabBar(
          controller: _homeController.tabController,
          tabs: _homeController.tabs.map((e) => Tab(text: e.label)).toList(),
          isScrollable: true,
          dividerColor: Colors.transparent,
          dividerHeight: 0,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          splashBorderRadius: BorderRadius.zero,
          overlayColor: WidgetStatePropertyAll(
            _colorScheme.primary.withValues(alpha: .06),
          ),
          tabAlignment: TabAlignment.start,
          labelColor: _colorScheme.onSurface,
          unselectedLabelColor: _colorScheme.onSurfaceVariant,
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(
              color: _colorScheme.primary,
              width: 3,
            ),
            insets: const EdgeInsets.symmetric(horizontal: 14),
          ),
          labelPadding: const EdgeInsets.symmetric(horizontal: 12),
          labelStyle: const TextStyle(
            fontSize: AppTextSize.bodyLarge,
            height: 1.3,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: AppTextSize.bodyWide,
            height: 1.3,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
          ),
          onTap: (_) {
            feedBack();
            if (!_homeController.tabController.indexIsChanging) {
              _homeController.animateToTop();
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final topBg = Style.cardColor(theme);
    final tabBar = _buildTabBar(theme);
    final showHeader =
        !_mainController.useSideBar && MediaQuery.isPortraitOf(context);
    final barOffset = _mainController.barOffset;
    // 悬浮顶栏模式：顶栏与频道 Tab 不参与 Column 高度计算，只做纯绘制位移，
    // 避免首页滚动时每一帧重排整个列表视口（这是首页掉帧的主因）。
    final overlayBars =
        showHeader &&
        _homeController.hideTopBar &&
        _homeController.showTopBar == null &&
        barOffset != null &&
        _mainController.useBottomNav;
    final tabs = tabBarView(
      controller: _homeController.tabController,
      children: _homeController.tabs.map((e) => e.page).toList(),
    );

    if (overlayBars) {
      final hasTabs = _homeController.tabs.length > 1;
      final tabHeight = hasTabs ? 44.0 : 6.0;
      final overlayContent = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: topBg,
            child: SizedBox(height: Style.topBarHeight, child: _buildHeader()),
          ),
          if (hasTabs)
            ColoredBox(color: topBg, child: tabBar)
          else
            const SizedBox(height: 6),
        ],
      );
      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: Column(
              children: [
                SizedBox(height: tabHeight),
                Expanded(
                  child: onBuild(
                    HomeBarOverlayScope(
                      topInset: Style.topBarHeight,
                      child: tabs,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: RepaintBoundary(
              child: Obx(() {
                final offset = barOffset.value;
                return Transform.translate(
                  offset: Offset(0, -offset),
                  child: overlayContent,
                );
              }),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        if (showHeader)
          ColoredBox(color: topBg, child: _buildCustomAppBar()),
        if (_homeController.tabs.length > 1)
          ColoredBox(color: topBg, child: tabBar)
        else
          tabBar,
        Expanded(child: RepaintBoundary(child: onBuild(tabs))),
      ],
    );
  }

  Widget _buildCustomAppBar() {
    const padding = EdgeInsets.zero;
    final child = _buildHeader();
    if (_homeController.hideTopBar) {
      if (_mainController.barOffset case final barOffset?) {
        return Obx(() {
          final offset = barOffset.value;
          return CustomHeightWidget(
            offset: Offset(0, -offset),
            height: Style.topBarHeight - offset,
            child: Padding(padding: padding, child: child),
          );
        });
      }
      if (_homeController.showTopBar case final showTopBar?) {
        return Obx(() {
          final showSearchBar = showTopBar.value;
          return AnimatedOpacity(
            opacity: showSearchBar ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: AnimatedContainer(
              curve: Curves.easeInOutCubicEmphasized,
              duration: const Duration(milliseconds: 500),
              height: showSearchBar ? Style.topBarHeight : 0,
              padding: padding,
              child: child,
            ),
          );
        });
      }
    }
    return Container(
      height: Style.topBarHeight,
      padding: padding,
      child: child,
    );
  }
}

Widget userAvatar({
  required ColorScheme colorScheme,
  required MainController mainController,
}) {
  return Semantics(
    label: "我的",
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: mainController.toMinePage,
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Obx(() {
            final anonymity = MineController.anonymity.value;
            if (mainController.accountService.isLogin.value) {
              return RepaintBoundary(
                child: Stack(
                  clipBehavior: .none,
                  children: [
                    NetworkImgLayer(
                      type: .avatar,
                      width: AppMetric.topAvatarSize,
                      height: AppMetric.topAvatarSize,
                      src: mainController.accountService.face.value,
                    ),
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: anonymity
                          ? IgnorePointer(
                              child: Container(
                                padding: const .all(2),
                                decoration: BoxDecoration(
                                  shape: .circle,
                                  color: colorScheme.secondaryContainer,
                                ),
                                child: Icon(
                                  size: 14,
                                  AppIcons.anonymous,
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              );
            }
            return Container(
              width: AppMetric.topAvatarSize,
              height: AppMetric.topAvatarSize,
              decoration: BoxDecoration(
                shape: .circle,
                color: colorScheme.primaryContainer,
              ),
              alignment: Alignment.center,
              child: Icon(
                AppIcons.mineActive,
                size: 20,
                color: colorScheme.primary,
              ),
            );
          }),
        ),
      ),
    ),
  );
}

Widget msgBadge(MainController mainController) {
  return Obx(() {
    if (mainController.accountService.isLogin.value) {
      final count = mainController.msgUnReadCount.value;
      final isNumBadge = mainController.msgBadgeMode == .number;
      final colors = Theme.of(Get.context!).colorScheme;
      return IconButton(
        style: IconButton.styleFrom(
          backgroundColor:
              Theme.of(Get.context!).cardTheme.color ?? colors.surface,
          foregroundColor: colors.onSurface,
          side: BorderSide(
            color: colors.outlineVariant,
            width: AppMetric.cardBorderWidth,
          ),
          minimumSize: const Size.square(44),
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
        ),
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        iconSize: 22,
        tooltip: '消息',
        onPressed: () {
          mainController
            ..clearUnreadMsg()
            ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
          Get.toNamed('/whisper');
        },
        icon: Badge(
          isLabelVisible:
              mainController.msgBadgeMode != .hidden && count != null,
          alignment: isNumBadge
              ? const Alignment(0.0, -0.85)
              : const Alignment(1.0, -0.85),
          label: isNumBadge && count != null ? Text(count) : null,
          child: const Icon(AppIcons.messages),
        ),
      );
    }
    return const SizedBox(width: 6);
  });
}
