import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/widgets/toolbar_icon.dart';
import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/widgets/animated_height.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/expandable.dart';
import 'package:PiliPlus/common/widgets/gesture/tap_gesture_recognizer.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/pendant_avatar.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart'
    show ReloadScrollPhysics;
import 'package:PiliPlus/common/widgets/selection_text.dart';
import 'package:PiliPlus/common/widgets/translucent_column.dart';
import 'package:PiliPlus/http/sponsor_block.dart';
import 'package:PiliPlus/models_new/video/video_ai_conclusion/model_result.dart';
import 'package:PiliPlus/models_new/video/video_detail/data.dart';
import 'package:PiliPlus/models_new/video/video_detail/desc_v2.dart';
import 'package:PiliPlus/models_new/video/video_detail/episode.dart';
import 'package:PiliPlus/models_new/video/video_detail/staff.dart';
import 'package:PiliPlus/models_new/video/video_detail/stat.dart';
import 'package:PiliPlus/models_new/video/video_tag/data.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/search/widgets/search_text.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/controller.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/action_item.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/page.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/season.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/bili_colors.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/string_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/request_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/common/widgets/bili_official_icon.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:PiliPlus/common/widgets/app_sheet.dart';

class UgcIntroPanel extends StatefulWidget {
  const UgcIntroPanel({
    super.key,
    required this.heroTag,
    required this.showAiBottomSheet,
    required this.showEpisodes,
    required this.onShowMemberPage,
    required this.isPortrait,
    required this.isHorizontal,
  });
  final String heroTag;
  final Function showAiBottomSheet;
  final ShowEpisodes showEpisodes;
  final ValueChanged<int?> onShowMemberPage;
  final bool isPortrait;
  final bool isHorizontal;

  @override
  State<UgcIntroPanel> createState() => _UgcIntroPanelState();
}

class _UgcIntroPanelState extends State<UgcIntroPanel> {
  late ColorScheme colorScheme;
  late final UgcIntroController introController;
  late final VideoDetailController videoDetailCtr =
      Get.find<VideoDetailController>(tag: widget.heroTag);

  @override
  void initState() {
    super.initState();
    introController = Get.putOrFind(
      UgcIntroController.new,
      tag: widget.heroTag,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    colorScheme = ColorScheme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    final isPortrait = widget.isPortrait;
    final isHorizontal = !isPortrait && widget.isHorizontal;
    return SliverPadding(
      padding: const .only(left: 16, right: 16, top: 16),
      sliver: Obx(() {
        final videoDetail = introController.videoDetail.value;
        final isLoading = videoDetail.bvid == null;
        return SliverToBoxAdapter(
          child: GestureDetector(
            onTap: () {
              if (isLoading) return;
              feedBack();
              introController.expand.toggle();
            },
            child: TranslucentColumn(
              crossAxisAlignment: .start,
              children: [
                _buildTitle(isLoading, isHorizontal, videoDetail),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfo(videoDetail.stat, videoDetail.pubdate),
                    ),
                    if (introController.enableAi) _aiBtn,
                  ],
                ),
                if (introController.showArgueMsg)
                  if (videoDetail.argueInfo?.argueMsg case final argueMsg?
                      when argueMsg.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    _buildArgueInfo(argueMsg),
                  ],
                if (isHorizontal && PlatformUtils.isDesktop)
                  ..._infos(videoDetail)
                else
                  Obx(
                    () => AnimatedHeightWidgetExt(
                      expand: introController.expand.value,
                      duration: const Duration(milliseconds: 300),
                      child: TranslucentColumn(
                        mainAxisSize: .min,
                        crossAxisAlignment: .start,
                        children: _infos(videoDetail),
                      ),
                    ),
                  ),
                Obx(
                  () => introController.status.value
                      ? const SizedBox.shrink()
                      : Center(
                          child: TextButton.icon(
                            icon: const Icon(AppIcons.refresh),
                            onPressed: () {
                              introController
                                ..status.value = true
                                ..queryVideoIntro();
                              if (videoDetailCtr.videoUrl.isNullOrEmpty &&
                                  !videoDetailCtr.isQuerying) {
                                videoDetailCtr.queryVideoUrl();
                              }
                            },
                            label: const Text("点此重新加载"),
                          ),
                        ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                NoTranslucentArea(
                  child: _buildOwnerInfo(
                    isLoading,
                    isPortrait,
                    isHorizontal,
                    videoDetail,
                  ),
                ),

                if (!isHorizontal) ...[
                  const SizedBox(height: 8),
                  actionGrid(
                    context,
                    isLoading,
                    introController,
                    videoDetail.stat,
                  ),
                ],
                // 合集
                if (!isLoading &&
                    (isPortrait ||
                        !videoDetailCtr
                            .plPlayerController
                            .horizontalSeasonPanel)) ...[
                  if (videoDetail.hasSeason)
                    NoTranslucentArea(
                      child: SeasonPanel(
                        showEpisodes: widget.showEpisodes,
                        ugcIntroController: introController,
                      ),
                    ),
                  if (videoDetail.hasParts)
                    NoTranslucentArea(
                      child: PagePanel(
                        ugcIntroController: introController,
                        bvid: introController.bvid,
                        showEpisodes: widget.showEpisodes,
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildArgueInfo(String argueMsg) {
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: .middle,
            child: Padding(
              padding: const .only(right: 2),
              child: Icon(
                size: 13,
                AppIcons.errorOutline,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextSpan(text: argueMsg),
        ],
      ),
      style: TextStyle(fontSize: AppTextSize.bodySmall, color: colorScheme.onSurfaceVariant),
    );
  }

  Widget _buildTitle(
    bool isLoading,
    bool isHorizontal,
    VideoDetailData videoDetail,
  ) {
    if (isLoading) {
      return _buildVideoTitle(videoDetail);
    } else if (isHorizontal && PlatformUtils.isDesktop) {
      return _buildVideoTitle(videoDetail, isSelectable: true);
    }
    return Obx(
      () => ExpandablePanel(
        collapsed: _gestureVideoTitle(videoDetail),
        expanded: _gestureVideoTitle(videoDetail, isExpand: true),
        expand: introController.expand.value,
      ),
    );
  }

  Widget _gestureVideoTitle(
    VideoDetailData videoDetail, {
    bool isExpand = false,
  }) {
    return GestureDetector(
      onLongPress: () {
        Feedback.forLongPress(context);
        Utils.copyText(videoDetail.title ?? '');
      },
      child: _buildVideoTitle(videoDetail, isExpand: isExpand),
    );
  }

  List<Widget> _infos(VideoDetailData videoDetail) => [
    const SizedBox(height: 8, width: .infinity),
    Row(
      spacing: 12,
      mainAxisSize: .min,
      children: [
        Semantics(
          button: true,
          label: '复制 BV 号',
          child: InkWell(
            borderRadius: BorderRadius.circular(AppMetric.tagRadius),
            onTap: () {
              feedBackSelection();
              Utils.copyText(introController.bvid);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: Text(
                introController.bvid,
                style: TextStyle(fontSize: AppTextSize.bodyLarge, color: colorScheme.secondary),
              ),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: '复制 av 号',
          child: InkWell(
            borderRadius: BorderRadius.circular(AppMetric.tagRadius),
            onTap: () {
              feedBackSelection();
              Utils.copyText('av${introController.aid}');
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: Text(
                'av${introController.aid}',
                style: TextStyle(fontSize: AppTextSize.bodyLarge, color: colorScheme.secondary),
              ),
            ),
          ),
        ),
      ],
    ),
    if (videoDetail.descV2 case final descV2? when descV2.isNotEmpty) ...[
      const SizedBox(height: 8),
      SelectionText.rich(
        buildDesc(descV2),
        style: const TextStyle(height: 1.4),
      ),
    ],
    NoTranslucentArea(
      child: Obx(() {
        final videoTags = introController.videoTags.value;
        if (videoTags == null || videoTags.isEmpty) {
          return const SizedBox.shrink();
        }
        return _buildTags(videoTags);
      }),
    ),
  ];

  WidgetSpan _labelWidget(String text, Color bgColor, Color textColor) {
    return WidgetSpan(
      alignment: .middle,
      child: Container(
        padding: const .symmetric(horizontal: 4, vertical: 3),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
        child: Text(
          text,
          textScaler: TextScaler.noScaling,
          strutStyle: const StrutStyle(leading: 0, height: 1, fontSize: AppTextSize.bodySmall),
          style: TextStyle(
            height: 1,
            fontSize: AppTextSize.bodySmall,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildVideoTitle(
    VideoDetailData videoDetail, {
    bool isExpand = false,
    bool isSelectable = false,
  }) {
    Widget child() {
      final videoLabel = videoDetailCtr.videoLabel.value;
      final textSpan = TextSpan(
        children: [
          if (videoLabel.isNotEmpty) ...[
            WidgetSpan(
              alignment: .middle,
              child: Container(
                padding: const .symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                ),
                child: Row(
                  mainAxisSize: .min,
                  children: [
                    Stack(
                      clipBehavior: .none,
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          AppIcons.shieldOutlined,
                          size: 16,
                          color: colorScheme.onSecondaryContainer,
                        ),
                        Icon(
                          AppIcons.playArrow,
                          size: 12,
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ],
                    ),
                    Text(
                      videoLabel,
                      textScaler: TextScaler.noScaling,
                      strutStyle: const StrutStyle(
                        leading: 0,
                        height: 1,
                        fontSize: AppTextSize.body,
                      ),
                      style: TextStyle(
                        height: 1,
                        fontSize: AppTextSize.body,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const TextSpan(text: ' '),
          ],
          if (videoDetail.isUpowerExclusive == true) ...[
            _labelWidget(
              '充电专属',
              colorScheme.isDark
                  ? colorScheme.error
                  : colorScheme.errorContainer,
              colorScheme.isDark
                  ? colorScheme.onError
                  : colorScheme.onErrorContainer,
            ),
            const TextSpan(text: ' '),
          ] else if (videoDetail.rights?.isSteinGate == 1) ...[
            _labelWidget(
              '互动视频',
              colorScheme.secondaryContainer,
              colorScheme.onSecondaryContainer,
            ),
            const TextSpan(text: ' '),
          ],
          TextSpan(text: videoDetail.title),
        ],
      );
      final titleStyle = TextStyle(
        color: colorScheme.onSurface,
        fontSize: AppTextSize.headline,
        height: 1.4,
        letterSpacing: 0,
        fontWeight: FontWeight.w600,
      );
      if (isSelectable) {
        return SelectionText.rich(textSpan, style: titleStyle);
      }
      return Text.rich(
        textSpan,
        maxLines: isExpand ? null : 2,
        overflow: isExpand ? null : .ellipsis,
        style: titleStyle,
      );
    }

    if (videoDetailCtr.plPlayerController.enableSponsorBlock) {
      return Obx(child);
    }
    return child();
  }

  Widget followButton(BuildContext context) {
    return Obx(() {
      int attr = introController.followStatus.value.attribute ?? 0;
      return TextButton(
        onPressed: () => introController.actionRelationMod(context),
        style: TextButton.styleFrom(
          tapTargetSize: .shrinkWrap,
          minimumSize: const Size(64, 34),
          fixedSize: const Size.fromHeight(34),
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetric.pagePadding,
          ),
          shape: const StadiumBorder(),
          foregroundColor: attr != 0
              ? colorScheme.onSurfaceVariant
              : colorScheme.onPrimary,
          backgroundColor: attr != 0
              ? colorScheme.surfaceContainerHigh
              : colorScheme.primary,
        ),
        child: Text(switch (attr) {
          1 => '悄悄关注',
          2 => '已关注',
          4 || 6 => '已互关',
          128 => '已拉黑',
          -10 => '特别关注',
          _ => '关注',
        }, style: const TextStyle(fontSize: AppTextSize.bodyTight, fontWeight: FontWeight.w600)),
      );
    });
  }

  Widget actionGrid(
    BuildContext context,
    bool isLoading,
    UgcIntroController introController,
    VideoStat? stat,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 64,
      child: Row(
        crossAxisAlignment: .stretch,
        children: [
          Obx(
            () => ActionItem(
              animation: introController.tripleAnimation,
              icon: const BiliOfficialIcon(AppIcons.like),
              selectIcon: const BiliOfficialIcon(AppIcons.likeActive),
              toolbarIcon: ToolbarIconType.like,
              selectStatus: introController.hasLike.value,
              semanticsLabel: '点赞',
              text: !isLoading ? NumUtils.numFormat(stat!.like) : null,
              onStartTriple: introController.onStartTriple,
              onCancelTriple: introController.onCancelTriple,
            ),
          ),
          Obx(
            () => ActionItem(
              animation: introController.tripleAnimation,
              icon: const BiliOfficialIcon(AppIcons.coin),
              selectIcon: const BiliOfficialIcon(AppIcons.coin),
              toolbarIcon: ToolbarIconType.coin,
              onTap: introController.actionCoinVideo,
              selectStatus: introController.hasCoin,
              semanticsLabel: '投币',
              text: !isLoading ? NumUtils.numFormat(stat!.coin) : null,
            ),
          ),
          Obx(
            () => ActionItem(
              animation: introController.tripleAnimation,
              icon: const BiliOfficialIcon(AppIcons.favorite),
              selectIcon: const BiliOfficialIcon(AppIcons.favoriteActive),
              toolbarIcon: ToolbarIconType.fav,
              onTap: () => introController.showFavBottomSheet(context),
              onLongPress: () => introController.showFavBottomSheet(
                context,
                isLongPress: true,
              ),
              selectStatus: introController.hasFav.value,
              semanticsLabel: '收藏',
              text: !isLoading ? NumUtils.numFormat(stat!.favorite) : null,
            ),
          ),
          // 官方详情页按钮行是「点赞 / 不喜欢 / 投币 / 收藏 / 分享」五个。
          // 不喜欢原先藏在「⋯」里，这里提到正位（功能本身早就有，
          // 走后端 x/v2/view/dislike，不需要新写任何网络代码）。
          Obx(
            () => ActionItem(
              icon: const BiliOfficialIcon(AppIcons.like),
              selectIcon: const BiliOfficialIcon(AppIcons.likeActive),
              toolbarIcon: ToolbarIconType.like,
              iconQuarterTurns: 2,
              selectStatus: introController.hasDislike.value,
              semanticsLabel: introController.hasDislike.value
                  ? '取消不喜欢'
                  : '不喜欢',
              text: '不喜欢',
              onTap: introController.actionDislikeVideo,
            ),
          ),
          ActionItem(
            icon: const BiliOfficialIcon(AppIcons.share),
            toolbarIcon: ToolbarIconType.share,
            onTap: () => introController.actionShareVideo(context),
            selectStatus: false,
            semanticsLabel: '分享',
            text: !isLoading ? NumUtils.numFormat(stat!.share!) : null,
          ),
          // 剩下的低频操作继续收在「⋯」：缓存 / 再看
          SizedBox(
            width: 44,
            height: 48,
            child: PopupMenuButton<int>(
              tooltip: '更多操作',
              padding: EdgeInsets.zero,
              icon: BiliOfficialIcon(
                AppIcons.more,
                size: 22,
                color: colorScheme.onSurfaceVariant,
              ),
              onSelected: (idx) async {
                switch (idx) {
                  case 0:
                    videoDetailCtr.onDownload(context);
                  case 1:
                    introController.handleAction(introController.viewLater);
                }
              },
              itemBuilder: (context) => <PopupMenuEntry<int>>[
                const PopupMenuItem<int>(
                  value: 0,
                  height: 48,
                  child: Text('缓存', style: TextStyle(fontSize: AppTextSize.body)),
                ),
                PopupMenuItem<int>(
                  value: 1,
                  height: 48,
                  child: Text(
                    introController.hasLater.value ? '取消稍后再看' : '稍后再看',
                    style: const TextStyle(fontSize: AppTextSize.body),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static final RegExp urlRegExp = RegExp(
    Constants.urlRegex.pattern + r'|av\d+|bv[a-z\d]{10}|(?:\d+[:：])?\d+[:：]\d+',
    caseSensitive: false,
  );

  static final youtubeRegExp = RegExp(
    r'(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-z0-9_\-]{11})',
    caseSensitive: false,
  );

  TextSpan buildDesc(List<DescV2> descV2) {
    // type
    // 1 普通文本
    // 2 @用户
    final List<TextSpan> spanChildren = descV2.map((currentDesc) {
      switch (currentDesc.type) {
        case 1:
          final List<InlineSpan> spanChildren = <InlineSpan>[];
          currentDesc.rawText?.splitMapJoin(
            urlRegExp,
            onMatch: (Match match) {
              final matchStr = match[0]!;
              final matchStrLowerCase = matchStr.toLowerCase();
              if (matchStrLowerCase.startsWith('http')) {
                spanChildren.add(
                  TextSpan(
                    text: matchStr,
                    style: TextStyle(color: colorScheme.primary),
                    recognizer: NoDeadlineTapGestureRecognizer()
                      ..onTap = () async {
                        if (videoDetailCtr
                            .plPlayerController
                            .enableSponsorBlock) {
                          final duration =
                              videoDetailCtr.data.timeLength ??
                              videoDetailCtr
                                  .plPlayerController
                                  .durationInMilliseconds;
                          if (duration > 0) {
                            final ytbId = youtubeRegExp
                                .firstMatch(matchStr)
                                ?.group(1);
                            if (ytbId != null) {
                              final bvid = videoDetailCtr.bvid;
                              final cid = videoDetailCtr.cid.value;

                              SmartDialog.showLoading();
                              final portRes = await SponsorBlock.getPortVideo(
                                bvid: bvid,
                                cid: cid,
                              );
                              SmartDialog.dismiss();

                              if (!mounted) return;
                              final portData = portRes.dataOrNull;
                              final boundYtbId =
                                  portData?['ytbID']?.toString();
                              final hasPortVideo = boundYtbId == ytbId;
                              final votes = portData?['votes'];
                              final locked = portData?['locked'] == 1;
                              final uuid = portData?['UUID']?.toString();
                              final action = await showAppDialog<String>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('空降助手：搬运视频同步'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (hasPortVideo) ...[
                                        const Text('当前视频已与此 YouTube 视频绑定：'),
                                        const SizedBox(height: 8),
                                        SelectableText('YouTube ID: $ytbId'),
                                        if (votes != null)
                                          Text('绑定票数：$votes'),
                                        Text('状态：${locked ? '已锁定' : '公开'}'),
                                        if (uuid != null && uuid.isNotEmpty)
                                          SelectableText('记录 UUID：$uuid'),
                                        const SizedBox(height: 8),
                                        const Text('可在 YouTube 打开原视频同步观看。'),
                                      ] else ...[
                                        const Text('当前视频尚未绑定搬运的 YouTube 视频：'),
                                        const SizedBox(height: 8),
                                        SelectableText('YouTube ID: $ytbId'),
                                        if (boundYtbId != null &&
                                            boundYtbId.isNotEmpty)
                                          Text('现有绑定：$boundYtbId'),
                                        const SizedBox(height: 8),
                                        const Text('绑定后空降助手可自动同步两边的跳过片段。'),
                                      ],
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: const Text('关闭'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(ctx).pop('open'),
                                      child: const Text('打开 YouTube'),
                                    ),
                                    if (!hasPortVideo)
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop('bind'),
                                        child: const Text('绑定并同步'),
                                      ),
                                  ],
                                ),
                              );
                              if (action == 'bind' && mounted) {
                                SmartDialog.showLoading(msg: '正在提交绑定...');
                                final res = await SponsorBlock.postPortVideo(
                                  bvid: bvid,
                                  cid: cid,
                                  ytbId: ytbId,
                                  videoDuration: (duration / 1000).round(),
                                );
                                SmartDialog.dismiss();
                                SmartDialog.showToast(
                                  '提交搬运视频${res.isSuccess ? "成功" : "失败: $res"}',
                                );
                                return;
                              }
                              if (action != 'open') return;
                            }
                          }
                        }
                        PageUtils.handleWebview(matchStr);
                      },
                  ),
                );
              } else if (matchStrLowerCase.startsWith('av')) {
                try {
                  int aid = int.parse(matchStr.substring(2));
                  IdUtils.av2bv(aid);
                  spanChildren.add(
                    TextSpan(
                      text: matchStr,
                      style: TextStyle(color: colorScheme.primary),
                      recognizer: NoDeadlineTapGestureRecognizer()
                        ..onTap = () => PiliScheme.videoPush(aid, null),
                    ),
                  );
                } catch (e) {
                  spanChildren.add(TextSpan(text: matchStr));
                }
              } else if (matchStrLowerCase.startsWith('bv')) {
                try {
                  IdUtils.bv2av(matchStr);
                  spanChildren.add(
                    TextSpan(
                      text: matchStr,
                      style: TextStyle(color: colorScheme.primary),
                      recognizer: NoDeadlineTapGestureRecognizer()
                        ..onTap = () => PiliScheme.videoPush(null, matchStr),
                    ),
                  );
                } catch (e) {
                  spanChildren.add(TextSpan(text: matchStr));
                }
              } else {
                spanChildren.add(
                  TextSpan(
                    text: matchStr,
                    style: TextStyle(color: colorScheme.primary),
                    recognizer: NoDeadlineTapGestureRecognizer()
                      ..onTap = () {
                        try {
                          Get.find<VideoDetailController>(
                            tag: widget.heroTag,
                          ).plPlayerController.seekTo(
                            Duration(
                              seconds: DurationUtils.parseDuration(matchStr),
                            ),
                          );
                        } catch (_) {}
                      },
                  ),
                );
              }
              return '';
            },
            onNonMatch: (String nonMatchStr) {
              spanChildren.add(TextSpan(text: nonMatchStr));
              return '';
            },
          );
          return TextSpan(children: spanChildren);
        case 2:
          final Color colorSchemePrimary = colorScheme.primary;
          return TextSpan(
            text: '@${currentDesc.rawText}',
            style: TextStyle(color: colorSchemePrimary),
            recognizer: NoDeadlineTapGestureRecognizer()
              ..onTap = () => Get.toNamed('/member?mid=${currentDesc.bizId}'),
          );
        default:
          return const TextSpan();
      }
    }).toList();
    return TextSpan(children: spanChildren);
  }

  Widget _buildOwnerInfo(
    bool isLoading,
    bool isPortrait,
    bool isHorizontal,
    VideoDetailData videoDetail,
  ) {
    final mid = videoDetail.owner?.mid;
    return Row(
      children: [
        if (videoDetail.staff case final staff? when staff.isNotEmpty)
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: .horizontal,
              hitTestBehavior: .translucent,
              physics: ReloadScrollPhysics(controller: introController),
              child: Row(
                spacing: 25,
                children: staff
                    .map((e) => _buildStaff(isPortrait, mid, e))
                    .toList(),
              ),
            ),
          )
        else ...[
          Expanded(
            child: Align(
              alignment: .centerLeft,
              child: _buildAvatar(() {
                if (mid != null) {
                  feedBack();
                  if (!isPortrait && introController.horizontalMemberPage) {
                    widget.onShowMemberPage(mid);
                  } else {
                    Get.toNamed(
                      '/member?mid=$mid&from_view_aid=${videoDetailCtr.aid}',
                    );
                  }
                }
              }),
            ),
          ),
          followButton(context),
        ],
        if (isHorizontal) ...[
          const SizedBox(width: 10),
          Expanded(
            child: actionGrid(
              context,
              isLoading,
              introController,
              videoDetail.stat,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStaff(bool isPortrait, int? ownerMid, Staff item) {
    void onTap() => Get.toNamed(
      '/member?mid=${item.mid}&from_view_aid=${videoDetailCtr.aid}',
    );
    return GestureDetector(
      behavior: .opaque,
      onTap: () {
        if (item.mid == ownerMid &&
            !isPortrait &&
            introController.horizontalMemberPage) {
          widget.onShowMemberPage(ownerMid);
        } else {
          onTap();
        }
      },
      onSecondaryTap:
          PlatformUtils.isDesktop && introController.horizontalMemberPage
          ? onTap
          : null,
      child: Row(
        children: [
          Stack(
            clipBehavior: .none,
            children: [
              NetworkImgLayer(
                type: .avatar,
                src: item.face,
                width: 35,
                height: 35,
                fadeInDuration: Duration.zero,
                fadeOutDuration: Duration.zero,
              ),
              if (item.official?.type case final type? when type != -1)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: .circle,
                      color: Style.cardColor(Theme.of(context)),
                    ),
                    child: item.official?.type == 0
                        ? const Icon(
                            AppIcons.offlineBolt,
                            color: BiliColors.yellow,
                            size: 14,
                          )
                        : const Icon(
                            AppIcons.offlineBolt,
                            color: Colors.lightBlueAccent,
                            size: 14,
                          ),
                  ),
                ),
              Positioned(
                top: 0,
                right: -6,
                child: Obx(() {
                  if (introController.staffRelations['status'] == true &&
                      introController.staffRelations['${item.mid}'] == null) {
                    return Material(
                      type: .circle,
                      color: colorScheme.secondaryContainer,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => RequestUtils.actionRelationMod(
                          context: context,
                          mid: item.mid,
                          isFollow: false,
                          afterMod: (val) =>
                              introController.staffRelations['${item.mid}'] =
                                  true,
                        ),
                        child: Padding(
                          padding: const .all(2),
                          child: Icon(
                            AppIcons.add,
                            size: 16,
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              Text(
                item.name!,
                maxLines: 1,
                overflow: .ellipsis,
                style: TextStyle(
                  fontSize: AppTextSize.body,
                  color: (item.vip?.status ?? 0) > 0 && item.vip?.type == 2
                      ? colorScheme.vipColor
                      : null,
                ),
              ),
              Text(
                item.title!,
                style: TextStyle(
                  fontSize: AppTextSize.bodySmall,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(VoidCallback onPushMember) => GestureDetector(
    onTap: onPushMember,
    behavior: .opaque,
    onSecondaryTap:
        PlatformUtils.isDesktop && introController.horizontalMemberPage
        ? () => Get.toNamed(
            '/member?mid=${introController.userStat.value.card?.mid}&from_view_aid=${videoDetailCtr.aid}',
          )
        : null,
    child: Obx(() {
      final userStat = introController.userStat.value;
      final isVip = (userStat.card?.vip?.status ?? 0) > 0;
      return Row(
        spacing: 10,
        mainAxisSize: .min,
        children: [
          PendantAvatar(
            userStat.card?.face,
            size: 35,
            badgeSize: 14,
            vipStatus: userStat.card?.vip?.status,
            officialType: userStat.card?.official?.type,
          ),
          Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                userStat.card?.name ?? "",
                maxLines: 1,
                overflow: .ellipsis,
                style: TextStyle(
                  fontSize: AppTextSize.body,
                  fontWeight: FontWeight.w600,
                  color: isVip && userStat.card?.vip?.type == 2
                      ? colorScheme.vipColor
                      : null,
                ),
              ),
              Text(
                '${NumUtils.numFormat(userStat.follower)}粉丝 · ${'${NumUtils.numFormat(userStat.archiveCount)}视频'}',
                style: TextStyle(
                  fontSize: AppTextSize.caption,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      );
    }),
  );

  Widget _buildInfo(VideoStat? stat, int? pubdate) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = colorScheme.onSurfaceVariant;
    final style = TextStyle(color: color, fontSize: AppTextSize.label, height: 1.4);
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('${NumUtils.numFormat(stat?.view)}播放', style: style),
        Text('${NumUtils.numFormat(stat?.danmaku)}弹幕', style: style),
        Text(DateFormatUtils.format(pubdate), style: style),
        if (MineController.anonymity.value) ...[
          Icon(AppIcons.anonymous, size: 13, color: color, semanticLabel: '无痕'),
        ],
        if (introController.isShowOnlineTotal) ...[
          Obx(() => Text('${introController.total.value}人在看', style: style)),
        ],
      ],
    );
  }

  Widget get _aiBtn => SizedBox.square(
    dimension: 44,
    child: Center(
      child: GestureDetector(
        behavior: .opaque,
        onTap: () async {
          if (introController.aiConclusionResult == null) {
            await introController.aiConclusion();
          }
          if (introController.aiConclusionResult case AiConclusionResult(
            :final summary,
            :final outline,
          )) {
            if (summary?.isNotEmpty == true || outline?.isNotEmpty == true) {
              widget.showAiBottomSheet();
            } else {
              SmartDialog.showToast("当前视频不支持AI视频总结");
            }
          }
        },
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: Image.asset(
              Assets.ai,
              semanticLabel: 'AI总结',
              height: 22,
              width: 22,
              cacheHeight: 22.cacheSize(context),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildTags(List<VideoTagItem> tags) {
    return Padding(
      padding: const .only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: tags
            .map(
              (item) => SearchText(
                fontSize: AppTextSize.body,
                text: switch (item.tagType) {
                  'bgm' => item.tagName!.replaceFirst('发现', '♫ BGM：'),
                  'topic' => '#${item.tagName}',
                  _ => item.tagName!,
                },
                onTap: switch (item.tagType) {
                  'bgm' => (_) => Get.toNamed(
                    '/musicDetail',
                    parameters: {'musicId': item.musicId!},
                  ),
                  'topic' => (_) => Get.toNamed(
                    '/dynTopic',
                    parameters: {'id': item.tagId!.toString()},
                  ),
                  _ => (tagName) => Get.toNamed(
                    '/searchResult',
                    parameters: {'keyword': tagName},
                  ),
                },
                onLongPress: Utils.copyText,
              ),
            )
            .toList(),
      ),
    );
  }
}
