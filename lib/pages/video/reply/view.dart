import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/skeleton/video_reply.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/app_sheet.dart';
import 'package:PiliPlus/common/widgets/app_empty_state.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/sliver/sliver_floating_header.dart';
import 'package:PiliPlus/grpc/bilibili/main/community/reply/v1.pb.dart'
    show ReplyInfo, MainListReply;
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/pages/common/fab_mixin.dart';
import 'package:PiliPlus/pages/common/reply/reply_footer_mixin.dart';
import 'package:PiliPlus/pages/common/reply/vote/reply_vote_item.dart';
import 'package:PiliPlus/pages/video/reply/controller.dart';
import 'package:PiliPlus/pages/video/reply/widgets/reply_input_bar.dart';
import 'package:PiliPlus/pages/video/reply/widgets/reply_item_grpc.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class VideoReplyPanel extends StatefulWidget {
  const VideoReplyPanel({
    super.key,
    this.replyLevel = 1,
    required this.heroTag,
    required this.isNested,
  });

  final int replyLevel;
  final String heroTag;
  final bool isNested;

  @override
  State<VideoReplyPanel> createState() => _VideoReplyPanelState();
}

class _VideoReplyPanelState extends State<VideoReplyPanel>
    with
        AutomaticKeepAliveClientMixin,
        SingleTickerProviderStateMixin,
        BaseFabMixin,
        FabMixin,
        ReplyFooterMixin<VideoReplyPanel, MainListReply> {
  @override
  late ColorScheme colorScheme;
  @override
  late VideoReplyController controller;

  String get heroTag => widget.heroTag;

  bool _onlyUp = false;
  bool _onlyPic = false;
  String _keyword = '';

  bool get _hasActiveFilter =>
      _onlyUp || _onlyPic || _keyword.trim().isNotEmpty;

  void _resetFilter() {
    setState(() {
      _onlyUp = false;
      _onlyPic = false;
      _keyword = '';
    });
  }

  Future<void> _showFilterSheet() async {
    var onlyUp = _onlyUp;
    var onlyPic = _onlyPic;
    final keywordController = TextEditingController(text: _keyword);
    await showAppBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) => Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.viewInsetsOf(ctx).bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '评论筛选',
                        style: TextStyle(
                          fontSize: AppTextSize.titleLarge,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setSheetState(() {
                          onlyUp = false;
                          onlyPic = false;
                          keywordController.clear();
                        });
                      },
                      child: const Text('重置'),
                    ),
                    IconButton(
                      tooltip: '关闭',
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(AppIcons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: keywordController,
                  decoration: InputDecoration(
                    hintText: '按关键词筛选评论',
                    prefixIcon: const Icon(AppIcons.search),
                    suffixIcon: keywordController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: '清空关键词',
                            icon: const Icon(AppIcons.clear),
                            onPressed: () {
                              setSheetState(keywordController.clear);
                            },
                          ),
                    isDense: true,
                  ),
                  onChanged: (_) => setSheetState(() {}),
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('仅看 UP 主'),
                  value: onlyUp,
                  onChanged: (v) => setSheetState(() => onlyUp = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('仅看带图评论'),
                  value: onlyPic,
                  onChanged: (v) => setSheetState(() => onlyPic = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      setState(() {
                        _onlyUp = onlyUp;
                        _onlyPic = onlyPic;
                        _keyword = keywordController.text.trim();
                      });
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('应用筛选'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    keywordController.dispose();
  }

  List<ReplyInfo> _applyFilter(List<ReplyInfo> list) {
    if (!_hasActiveFilter) return list;
    final keyword = _keyword.trim().toLowerCase();
    return list.where((item) {
      if (_onlyUp && item.mid != controller.upMid) return false;
      if (_onlyPic && item.content.pictures.isEmpty) return false;
      if (keyword.isNotEmpty &&
          !item.content.message.toLowerCase().contains(keyword)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    controller = Get.find<VideoReplyController>(tag: heroTag);
    if (controller.loadingState.value is Loading) {
      controller.queryData();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller.didChangeDependencies(context);
    colorScheme = ColorScheme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return fabAnimWrapper(
      child: ColoredBox(
        color: Style.contentColor(Theme.of(context)),
        child: refreshIndicator(
          onRefresh: controller.onRefresh,
          isClampingScrollPhysics: widget.isNested,
          child: ScaffoldLayout(
            body: Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    controller: widget.isNested
                        ? null
                        : controller.scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    key: const PageStorageKey(_VideoReplyPanelState),
                    slivers: [
                      SliverFloatingHeaderWidget(
                        backgroundColor: Style.contentColor(
                          Theme.of(context),
                        ),
                        child: Padding(
                          padding: const .fromLTRB(
                            AppMetric.pagePaddingCompact,
                            2.5,
                            6,
                            2.5,
                          ),
                          child: Obx(() {
                            final sortType = controller.sortType.value;
                            return Row(
                              mainAxisAlignment: .spaceBetween,
                              children: [
                                Text(
                                  sortType.desc,
                                  style: const TextStyle(fontSize: AppTextSize.body),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextButton.icon(
                                      style: Style.buttonStyle,
                                      onPressed: controller.queryBySort,
                                      icon: Icon(
                                        AppIcons.sort,
                                        size: 16,
                                        color: colorScheme.primary,
                                      ),
                                      label: Text(
                                        sortType.descShort,
                                        style: TextStyle(
                                          fontSize: AppTextSize.body,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: _hasActiveFilter
                                          ? '评论筛选（已启用）'
                                          : '评论筛选',
                                      onPressed: _showFilterSheet,
                                      icon: Icon(
                                        _hasActiveFilter
                                            ? AppIcons.filterAlt
                                            : AppIcons.filterAlt,
                                        size: 20,
                                        color: _hasActiveFilter
                                            ? colorScheme.primary
                                            : colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                      Obx(() => _buildBody(controller.loadingState.value)),
                    ],
                  ),
                ),
                // 官方评论区样式：底部常驻输入条，取代悬浮按钮。
                // 注意：replyHint 内部会在 inputDisable 时调用 showToast，
                // 不能放进 Obx 的 build 阶段，否则触发副作用导致整块渲染失败。
                // subjectControl 也不是 Rx，无需响应式包裹。
                _buildInputBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    // 只读 subjectControl，不调用 replyHint——
    // replyHint 在 inputDisable 时会执行 showToast，放在 build 里会引发副作用。
    bool inputDisable = false;
    String? hint;
    try {
      final subjectControl = controller.subjectControl;
      if (subjectControl != null) {
        inputDisable = subjectControl.inputDisable;
        if (subjectControl.hasRootText()) {
          final rootText = subjectControl.rootText;
          if (rootText.contains('可发') || rootText.contains('可见')) {
            hint = rootText;
          }
        }
      }
    } catch (_) {}
    return ReplyInputBar(
      enabled: !inputDisable,
      hint: hint ?? '发一条友善的评论',
      onTap: () {
        controller.onReply(
          null,
          oid: controller.videoCtr.aid,
          replyType: controller.replyType,
          mentionItem: controller.mentionItem,
        );
      },
    );
  }

  Widget _buildBody(LoadingState<List<ReplyInfo>?> loadingState) {
    switch (loadingState) {
      case Loading():
        return const SliverPrototypeExtentList(
          prototypeItem: VideoReplySkeleton(),
          delegate: SliverSingleChildDelegate(
            count: 5,
            child: VideoReplySkeleton(),
          ),
        );
      case Success(:final response):
        if (response != null && response.isNotEmpty) {
          final filtered = _applyFilter(response);
          if (filtered.isEmpty) {
            return SliverToBoxAdapter(
              child: AppEmptyState(
                message: '没有符合筛选条件的评论',
                description: '试试减少筛选条件或清空关键词',
                icon: AppIcons.filterAlt,
                actionLabel: '清除筛选',
                onAction: _resetFilter,
              ),
            );
          }
          var count = filtered.length + 1;
          final voteCard = controller.voteCard;
          final hasVote = voteCard != null;
          if (hasVote) {
            count++;
          }
          return SliverList.builder(
            itemBuilder: (context, index) {
              if (hasVote) {
                if (index == 0) {
                  return buildVoteCard(context, colorScheme, voteCard);
                } else {
                  index--;
                }
              }
              if (index == filtered.length) {
                return buildFooter();
              } else {
                final item = filtered[index];
                final child = ReplyItemGrpc(
                  replyItem: item,
                  replyLevel: widget.replyLevel,
                  replyReply: controller.replyReply,
                  onReply: controller.onReply,
                  onDelete: (item, subIndex) =>
                      controller.onRemove(index, item, subIndex),
                  upMid: controller.upMid,
                  getTag: () => heroTag,
                  onCheckReply: controller.onCheckReply,
                  onToggleTop: (item) => controller.onToggleTop(
                    item,
                    index,
                    controller.videoCtr.aid,
                    controller.replyType,
                  ),
                );
                if (item.id == controller.targetRootRpId) {
                  return controller.colorAnimWrapper(colorScheme, child);
                }
                return child;
              }
            },
            itemCount: count,
          );
        }

        final child = emptyWidget();
        if (controller.voteCard case final voteCard?) {
          return SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: buildVoteCard(context, colorScheme, voteCard),
              ),
              child,
            ],
          );
        }
        return child;
      case Error(:final errMsg):
        return HttpError(errMsg: errMsg, onReload: controller.onReload);
    }
  }
}
