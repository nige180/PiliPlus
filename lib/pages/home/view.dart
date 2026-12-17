import 'package:PiliPlus/jade/surfaces.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/custom_height_widget.dart';

import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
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
  bool get needsCorrection => _homeController.hideTopBar;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    Widget tabBar;
    if (_homeController.tabs.length > 1) {
      tabBar = Material(
        color: Colors.transparent,
        child: SizedBox(
          height: 46,
          width: double.infinity,
          child: TabBar(
            controller: _homeController.tabController,
            tabs: _homeController.tabs.map((e) => Tab(text: e.label)).toList(),
            isScrollable: true,
            dividerColor: Colors.transparent,
            dividerHeight: 0,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            splashBorderRadius: Style.pillRadius,
            overlayColor: WidgetStatePropertyAll(
              _colorScheme.primary.withValues(alpha: .06),
            ),
            tabAlignment: TabAlignment.start,
            labelColor: _colorScheme.onPrimaryContainer,
            unselectedLabelColor: _colorScheme.onSurfaceVariant,
            indicator: BoxDecoration(
              color: _colorScheme.primaryContainer,
              borderRadius: Style.pillRadius,
            ),
            indicatorPadding: const EdgeInsets.symmetric(vertical: 5),
            indicatorSize: TabBarIndicatorSize.tab,
            labelPadding: const EdgeInsets.symmetric(
              horizontal: AppMetric.pagePaddingCompact,
            ),
            labelStyle: TextStyle(
              fontSize: 14,
              height: 1.3,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
              color: _colorScheme.onPrimaryContainer,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: 14,
              height: 1.3,
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
              color: _colorScheme.onSurfaceVariant,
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
      if (_homeController.hideTopBar &&
          _mainController.barHideType == .instant) {
        tabBar = Material(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: tabBar,
        );
      }
    } else {
      tabBar = const SizedBox(height: 6);
    }
    return Column(
      children: [
        if (!_mainController.useSideBar && MediaQuery.isPortraitOf(context))
          customAppBar(),
        tabBar,
        Expanded(
          child: onBuild(
            tabBarView(
              controller: _homeController.tabController,
              children: _homeController.tabs.map((e) => e.page).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget customAppBar() {
    const padding = EdgeInsets.zero;
    final child = Obx(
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
            if (mainController.accountService.isLogin.value) {
              return Stack(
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
                    child: Obx(
                      () => MineController.anonymity.value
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
                  ),
                ],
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
