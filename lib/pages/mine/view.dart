import 'dart:async';

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/player_bar.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/jade/surfaces.dart';
import 'package:PiliPlus/models/common/mine_tab_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/mine/widgets/fav_item.dart';
import 'package:PiliPlus/pages/mine/widgets/history_item.dart';
import 'package:PiliPlus/pages/mine/widgets/later_item.dart';
import 'package:PiliPlus/pages/mine/widgets/sub_item.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/common/widgets/bili_official_icon.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class MinePage extends StatefulWidget {
  const MinePage({super.key, this.showBackBtn = false});

  final bool showBackBtn;

  @override
  State<MinePage> createState() => _MediaPageState();
}

class _MediaPageState extends CommonPageState<MinePage>
    with AutomaticKeepAliveClientMixin {
  final MineController controller = Get.putOrFind(MineController.new);
  late final MainController _mainController = Get.find<MainController>();
  late ThemeData theme;

  @override
  bool get wantKeepAlive => true;

  bool get checkPage =>
      _mainController.navigationBars[0] != NavigationBarType.mine &&
      _mainController.selectedIndex.value == 0;

  @override
  bool onNotificationType1(UserScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType1(notification);
  }

  @override
  bool onNotificationType2(ScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType2(notification);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final secondary = theme.colorScheme.primary;
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          Padding(
            padding: const .symmetric(vertical: 10),
            child: _buildHeaderActions,
          ),
          Expanded(
            child: Material(
              type: .transparency,
              child: refreshIndicator(
                onRefresh: controller.onRefresh,
                child: onBuild(
                  ListView(
                    padding: .only(
                      bottom: 150 + MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppMetric.pagePaddingCompact,
                          10,
                          12,
                          6,
                        ),
                        child: _buildProfileCard(secondary),
                      ),
                      _buildActions(),
                      for (final tab in controller.mineTabs)
                        switch (tab) {
                          .favorite => Obx(_buildFav),
                          .history => Obx(_buildHistory),
                          .later => Obx(_buildLater),
                          .sub => Obx(_buildSub),
                        },
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(Color secondary) {
    final c = theme.colorScheme;
    final dark = c.brightness == Brightness.dark;
    final cardColor = theme.cardTheme.color ?? c.surface;
    final tint = Color.alphaBlend(
      c.primaryContainer.withValues(alpha: dark ? .42 : .58),
      cardColor,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: Style.sectionRadius,
        border: Border.all(
          color: c.outlineVariant,
          width: AppMetric.cardBorderWidth,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint, cardColor, cardColor],
          stops: const [0, .58, 1],
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ClipRRect(
          borderRadius: Style.sectionRadius,
          child: Padding(
            padding: const .fromLTRB(AppMetric.pagePadding, 18, 16, 12),
            child: _buildUserInfo(theme, secondary),
          ),
        ),
      ),
    );
  }

  Widget _buildActions() {
    final label = theme.textTheme.labelMedium!;
    final fontSize = MediaQuery.textScalerOf(context).scale(label.fontSize!);
    return LayoutBuilder(
      builder: (context, box) {
        final entries = controller.list;
        // 四字标签放不下时保留纵向入口，避免压缩系统字号。
        if ((box.maxWidth - 24) / entries.length < fontSize * 4 + 8) {
          return JadeLibrary(
            entries: [
              for (final entry in entries)
                (icon: entry.icon, title: entry.title, tap: entry.onTap),
            ],
          );
        }
        final c = theme.colorScheme;
        final cardColor = theme.cardTheme.color ?? c.surface;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppMetric.pagePaddingCompact,
            0,
            12,
            8,
          ),
          child: Material(
            color: cardColor,
            shape: Style.cardShape(c, radius: Style.sectionRadius),
            clipBehavior: .antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  for (final entry in entries)
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: entry.title,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppMetric.bubbleRadius),
                          onTap: () {
                            feedBack();
                            entry.onTap();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 4,
                            ),
                            child: Column(
                              spacing: 6,
                              children: [
                                Container(
                                  width: 42,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: c.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(AppMetric.cardRadius),
                                  ),
                                  child: BiliOfficialIcon(
                                    entry.icon,
                                    size: 22,
                                    color: c.primary,
                                  ),
                                ),
                                Text(
                                  entry.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: label.copyWith(
                                    color: c.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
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
      },
    );
  }

  Widget get _buildHeaderActions {
    const iconSize = 24.0;
    const padding = EdgeInsets.all(8);
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size.square(48)),
    );
    return PlayerBar(
      left: widget.showBackBtn
          ? const Padding(
              padding: EdgeInsets.only(left: 8),
              child: BackButton(),
            )
          : const SizedBox.shrink(),
      right: Row(
        mainAxisSize: .min,
        children: [
          if (!_mainController.hasHome) ...[
            IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: '搜索',
              onPressed: () => Get.toNamed('/search'),
              icon: const Icon(AppIcons.search),
            ),
            msgBadge(_mainController),
          ],
          if (GStorage.reply != null)
            IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: '评论记录',
              onPressed: () => Get.toNamed('/myReply'),
              icon: const Icon(AppIcons.messageRecord),
            ),
          Obx(() {
            final anonymity = MineController.anonymity.value;
            return IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: "${anonymity ? '退出' : '进入'}无痕模式",
              onPressed: MineController.onChangeAnonymity,
              icon: anonymity
                  ? const Icon(AppIcons.anonymous)
                  : const Icon(AppIcons.anonymousOff),
            );
          }),
          IconButton(
            iconSize: iconSize,
            padding: padding,
            style: style,
            tooltip: '切换账号',
            onPressed: () => LoginPageController.switchAccountDialog(context),
            icon: const Icon(AppIcons.accountSwitch),
          ),
          Obx(
            () => IconButton(
              iconSize: iconSize,
              padding: padding,
              style: style,
              tooltip: '切换至${controller.nextThemeType.label}主题',
              onPressed: controller.onChangeTheme,
              icon: controller.themeType.value.icon,
            ),
          ),
          IconButton(
            iconSize: iconSize,
            padding: padding,
            style: style,
            tooltip: '设置',
            onPressed: () => Get.toNamed('/setting', preventDuplicates: false),
            icon: const Icon(AppIcons.settings),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

  Widget _buildUserInfo(ThemeData theme, Color secondary) {
    final style = TextStyle(
      fontSize: theme.textTheme.titleMedium!.fontSize,
      fontWeight: FontWeight.bold,
    );
    final labelStyle = theme.textTheme.labelMedium!;
    final coinValStyle = labelStyle.copyWith(
      fontWeight: FontWeight.bold,
      color: secondary,
    );
    return Obx(() {
      final userInfo = controller.userInfo.value;
      final levelInfo = userInfo.levelInfo;
      final currentExp = levelInfo?.currentExp;
      final nextExp = levelInfo?.nextExp;
      final progress = currentExp != null && nextExp != null && nextExp > 0
          ? (currentExp / nextExp).clamp(0.0, 1.0).toDouble()
          : null;
      final isVip = userInfo.vipStatus != null && userInfo.vipStatus! > 0;
      final userStat = controller.userStat.value;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: .opaque,
            onTap: controller.onLogin,
            onLongPress: () {
              Feedback.forLongPress(context);
              controller.onLogin(true);
            },
            onSecondaryTap: PlatformUtils.isMobile
                ? null
                : () => controller.onLogin(true),
            child: Row(
              mainAxisSize: .min,
              children: [
                const SizedBox(width: 16),
                userInfo.face != null
                    ? Stack(
                        clipBehavior: .none,
                        children: [
                          NetworkImgLayer(
                            src: userInfo.face,
                            type: .avatar,
                            width: 55,
                            height: 55,
                          ),
                          if (isVip)
                            Positioned(
                              right: -1,
                              bottom: -2,
                              child: SvgPicture.asset(
                                Assets.vipIcon,
                                height: 19,
                                semanticsLabel: "大会员",
                              ),
                            ),
                        ],
                      )
                    : Container(
                        width: 55,
                        height: 55,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          AppIcons.mineActive,
                          size: 30,
                          color: theme.colorScheme.onSurfaceVariant,
                          semanticLabel: "默认头像",
                        ),
                      ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: .min,
                    mainAxisAlignment: .center,
                    crossAxisAlignment: .start,
                    children: [
                      Row(
                        spacing: 6,
                        children: [
                          Flexible(
                            child: Text(
                              userInfo.uname ?? '点击登录',
                              style: theme.textTheme.titleMedium!.copyWith(
                                height: 1,
                                color: isVip && userInfo.vipType == 2
                                    ? theme.colorScheme.vipColor
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: .ellipsis,
                            ),
                          ),
                          if (levelInfo != null)
                            BiliUtils.levelPicture(
                              levelInfo.currentLevel ?? 0,
                              isSeniorMember: userInfo.isSeniorMember == 1,
                              height: 10,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (userInfo.uname == null)
                        Text('登录后查看收藏和观看记录', style: labelStyle)
                      else
                        Wrap(
                          spacing: 16,
                          runSpacing: 4,
                          children: [
                            Text.rich(
                              TextSpan(
                                text: '硬币 ',
                                style: labelStyle,
                                children: [
                                  TextSpan(
                                    text: userInfo.money?.toString() ?? '-',
                                    style: coinValStyle,
                                  ),
                                ],
                              ),
                            ),
                            if (currentExp != null)
                              Text.rich(
                                TextSpan(
                                  text: '经验 ',
                                  style: labelStyle,
                                  children: [
                                    TextSpan(
                                      text: '$currentExp',
                                      style: coinValStyle,
                                    ),
                                    if (nextExp != null && nextExp > 0)
                                      TextSpan(text: '/$nextExp'),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      if (progress != null) ...[
                        const SizedBox(height: 4),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 225),
                          child: LinearProgressIndicator(
                            semanticsLabel: '等级经验',
                            minHeight: 2.25,
                            value: progress,
                            backgroundColor: theme.colorScheme.outlineVariant,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              secondary,
                            ),
                            stopIndicatorColor: Colors.transparent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (controller.isLogin)
            Row(
              mainAxisAlignment: .spaceEvenly,
              children: [
                _btn(
                  count: userStat.dynamicCount,
                  countStyle: style,
                  name: '动态',
                  labelStyle: labelStyle,
                  onTap: () => controller.push('memberDynamics'),
                ),
                _btn(
                  count: userStat.following,
                  countStyle: style,
                  name: '关注',
                  labelStyle: labelStyle,
                  onTap: () => controller.push('follow'),
                ),
                _btn(
                  count: userStat.follower,
                  countStyle: style,
                  name: '粉丝',
                  labelStyle: labelStyle,
                  onTap: () => controller.push('fan'),
                ),
              ],
            ),
        ],
      );
    });
  }

  Widget _btn({
    required int? count,
    required TextStyle countStyle,
    required String name,
    required TextStyle? labelStyle,
    required VoidCallback onTap,
  }) {
    return Flexible(
      child: Semantics(
        button: true,
        label: '$name $count',
        child: InkWell(
          onTap: () {
            feedBack();
            onTap();
          },
          borderRadius: Style.mdRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 64, minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                spacing: 4,
                mainAxisSize: .min,
                mainAxisAlignment: .center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(count?.toString() ?? '-', style: countStyle),
                  ),
                  Text(name, style: labelStyle),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _autoRefresh(MineRefreshMixin tabCtr) => Timer(
    const Duration(milliseconds: 150),
    () => tabCtr.onRefresh(isManual: false),
  );

  Widget _buildFav() {
    return _buildTab(
      .favorite,
      controller.favCtr!,
      itemBuilder: (element) => FavFolderItem(
        item: element,
        onPop: () => _autoRefresh(controller.favCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/fav',
      )?.whenComplete(() => _autoRefresh(controller.favCtr!)),
    );
  }

  Widget _buildHistory() {
    return _buildTab(
      .history,
      controller.historyCtr!,
      itemBuilder: (element) => MineHistoryItem(
        item: element,
        onPop: () => _autoRefresh(controller.historyCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/history',
      )?.whenComplete(() => _autoRefresh(controller.historyCtr!)),
    );
  }

  Widget _buildLater() {
    return _buildTab(
      .later,
      controller.laterCtr!,
      itemBuilder: (element) => MineLaterItem(
        item: element,
        onPop: () => _autoRefresh(controller.laterCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/later',
      )?.whenComplete(() => _autoRefresh(controller.laterCtr!)),
    );
  }

  Widget _buildSub() {
    return _buildTab(
      .sub,
      controller.subCtr!,
      itemBuilder: (element) => MineSubItem(
        item: element,
        onPop: () => _autoRefresh(controller.subCtr!),
      ),
      onPushDetail: () => Get.toNamed(
        '/subscription',
      )?.whenComplete(() => _autoRefresh(controller.subCtr!)),
    );
  }

  Widget _buildTab<R, T>(
    MineTabType tab,
    MineRefreshMixin<R, T> tabCtr, {
    required Widget Function(T element) itemBuilder,
    required VoidCallback onPushDetail,
  }) {
    final Widget child;
    switch (tabCtr.loadingState.value) {
      case Loading():
        return const SizedBox.shrink();
      case Success(:final response):
        if (response == null || response.isEmpty) {
          return const SizedBox.shrink();
        }
        // 预览包含 110dp 封面、上下间距和两行标题。
        final fontSize = theme.textTheme.bodyMedium!.fontSize!;
        final lineHeight =
            MediaQuery.textScalerOf(context).scale(fontSize) * 1.42;
        child = SizedBox(
          height: 136 + lineHeight.ceilToDouble() * 2,
          child: ListView.separated(
            itemCount: response.length,
            controller: tabCtr.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const .fromLTRB(AppMetric.pagePaddingCompact, 8, 12, 4),
            itemBuilder: (context, index) {
              if (index == response.length - 1) {
                tabCtr.onLoadMore();
              }
              return SizedBox(width: 180, child: itemBuilder(response[index]));
            },
            scrollDirection: .horizontal,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
          ),
        );
      case Error(:final errMsg):
        if (errMsg == null) return const SizedBox.shrink();
        child = SizedBox(
          height: 160,
          child: Center(child: Text(errMsg, textAlign: .center)),
        );
    }
    final secondary = theme.colorScheme.primary;
    return Column(
      children: [
        Divider(height: 20, color: theme.colorScheme.outlineVariant),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppMetric.pagePadding,
          ),
          onTap: onPushDetail,
          title: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${tab.label}  ',
                  style: const TextStyle(
                    fontSize: AppTextSize.bodyLarge,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (tabCtr.count != null)
                  TextSpan(
                    text: '${tabCtr.count}  ',
                    style: TextStyle(color: secondary),
                  ),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Icon(AppIcons.chevron, size: 18, color: secondary),
                ),
              ],
            ),
          ),
          trailing: IconButton(
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            tooltip: '刷新${tab.label}',
            onPressed: tabCtr.onRefresh,
            icon: const Icon(AppIcons.refresh, size: 24),
          ),
        ),
        child,
      ],
    );
  }
}
