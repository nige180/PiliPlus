import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/skeleton/video_reply.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/style.dart';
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
                                  style: const TextStyle(fontSize: 14),
                                ),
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
                                      fontSize: 14,
                                      color: colorScheme.primary,
                                    ),
                                  ),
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
          var count = response.length + 1;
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
              if (index == response.length) {
                return buildFooter();
              } else {
                final item = response[index];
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
