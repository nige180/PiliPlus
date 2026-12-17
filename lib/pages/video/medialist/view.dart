import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/app_icons.dart';

import 'dart:math';

import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/button/icon_button.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/models/common/badge_type.dart';
import 'package:PiliPlus/models/common/stat_type.dart';
import 'package:PiliPlus/models_new/media_list/media_list.dart';
import 'package:PiliPlus/models_new/video/video_detail/episode.dart';
import 'package:PiliPlus/pages/common/slide/common_slide_page.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/feedback_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/scroll_offset_helper.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MediaListPanel extends CommonSlidePage {
  const MediaListPanel({
    super.key,
    required this.mediaList,
    required this.onChangeEpisode,
    this.panelTitle,
    required this.bvid,
    required this.loadMoreMedia,
    required this.count,
    required this.desc,
    required this.onReverse,
    required this.loadPrevious,
    this.onDelete,
  });

  final RxList<MediaListItemModel> mediaList;
  final ValueChanged<BaseEpisodeItem> onChangeEpisode;
  final String? panelTitle;
  final String bvid;
  final VoidCallback loadMoreMedia;
  final int? count;
  final bool desc;
  final VoidCallback onReverse;
  final RefreshCallback? loadPrevious;
  final void Function(MediaListItemModel item, int index)? onDelete;

  @override
  State<MediaListPanel> createState() => _MediaListPanelState();
}

class _MediaListPanelState extends State<MediaListPanel>
    with SingleTickerProviderStateMixin, CommonSlideMixin, ScrollOffsetMixin {
  @override
  final scrollController = ScrollController();
  @override
  late final int itemIndex;
  @override
  int get itemCount => widget.mediaList.length;

  @override
  void initState() {
    super.initState();
    final bvid = widget.bvid;
    itemIndex = max(
      0,
      widget.mediaList.indexWhere((item) => item.bvid == bvid),
    );
    if (itemIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback(jumpToCurrent);
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget buildPage() {
    return Material(
      color: Style.contentColor(theme),
      child: Column(
        children: [
          Container(
            height: 45,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.1,
                  ),
                ),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.panelTitle ?? '稍后再看',
                    style: const TextStyle(fontSize: AppTextSize.titleLarge),
                  ),
                ),
                iconButton(
                  iconSize: 20,
                  tooltip: widget.desc ? '顺序播放' : '倒序播放',
                  icon: widget.desc
                      ? const Icon(AppIcons.sortAscending)
                      : const Icon(AppIcons.sortDescending),
                  onPressed: () {
                    Get.back();
                    widget.onReverse();
                  },
                ),
                iconButton(
                  iconSize: 20,
                  tooltip: '清空队列',
                  icon: const Icon(AppIcons.deleteForeverOutlined),
                  onPressed: _clearQueue,
                ),
                iconButton(
                  iconSize: 20,
                  tooltip: '关闭',
                  icon: const Icon(AppIcons.close),
                  onPressed: Get.back,
                ),
                const SizedBox(width: 14),
              ],
            ),
          ),
          Expanded(child: enableSlide ? slideList() : buildList()),
        ],
      ),
    );
  }

  @override
  Widget buildList() {
    return widget.loadPrevious != null
        ? refreshIndicator(
            onRefresh: widget.loadPrevious!,
            child: _buildList(),
          )
        : _buildList();
  }

  Future<void> _clearQueue() async {
    if (widget.mediaList.isEmpty) {
      SmartDialog.showToast('播放队列已经是空的');
      return;
    }
    final confirmed = await showConfirmDialog(
      context: context,
      title: const Text('清空播放队列？'),
      content: Text('将移除队列中的 ${widget.mediaList.length} 个视频，可在提示条中撤销。'),
    );
    if (!confirmed) return;
    final backup = widget.mediaList.toList();
    widget.mediaList.clear();
    if (!mounted) return;
    showUndoSnackBar(
      context,
      '已清空播放队列（${backup.length} 项）',
      onUndo: () {
        if (widget.mediaList.isEmpty) {
          widget.mediaList.addAll(backup);
        }
      },
    );
  }

  void _removeItem(int index) {
    if (index < 0 || index >= widget.mediaList.length) return;
    if (widget.onDelete != null) {
      widget.onDelete!(widget.mediaList[index], index);
      final removed = widget.mediaList[index];
      widget.mediaList.removeAt(index);
      showUndoSnackBar(
        context,
        '已移除《${removed.title}》',
        onUndo: () {
          if (index <= widget.mediaList.length) {
            widget.mediaList.insert(index, removed);
          } else {
            widget.mediaList.add(removed);
          }
        },
      );
    } else {
      final removed = widget.mediaList.removeAt(index);
      showUndoSnackBar(
        context,
        '已移除《${removed.title}》',
        onUndo: () {
          if (index <= widget.mediaList.length) {
            widget.mediaList.insert(index, removed);
          } else {
            widget.mediaList.add(removed);
          }
        },
      );
    }
  }

  void _onReorder(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    if (oldIndex < 0 || oldIndex >= widget.mediaList.length) return;
    final item = widget.mediaList.removeAt(oldIndex);
    widget.mediaList.insert(newIndex.clamp(0, widget.mediaList.length), item);
    showAppSnackBar(context, '已调整播放顺序');
  }

  Widget _buildList() {
    return Obx(
      () => ReorderableListView.builder(
        scrollController: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        padding: EdgeInsets.only(
          top: 8,
          bottom: MediaQuery.viewPaddingOf(context).bottom + 100,
        ),
        itemCount: widget.mediaList.length,
        onReorderItem: _onReorder,
        itemBuilder: (context, index) {
          if (index == widget.mediaList.length - 1 &&
              (widget.count == null ||
                  widget.mediaList.length < widget.count!)) {
            widget.loadMoreMedia();
          }
          final item = widget.mediaList[index];
          final isCurr = item.bvid == widget.bvid;
          return KeyedSubtree(
            key: ValueKey('${item.aid ?? ''}_${item.bvid ?? index}'),
            child: _buildItem(
              index,
              item,
              isCurr,
              widget.mediaList.length > 1,
            ),
          );
        },
      ),
    );
  }

  Widget _buildItem(
    int index,
    MediaListItemModel item,
    bool isCurr,
    bool showDelBtn,
  ) {
    void onLongPress() => imageSaveDialog(
      title: item.title,
      cover: item.cover,
      aid: item.aid,
      bvid: item.bvid,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: SizedBox(
        height: 110,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () {
              if (item.type != 2) {
                SmartDialog.showToast('不支持播放该类型视频');
                return;
              }
              Get.back();
              widget.onChangeEpisode(item);
            },
            onLongPress: onLongPress,
            onSecondaryTap: PlatformUtils.isMobile ? null : onLongPress,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          NetworkImgLayer(
                            src: item.cover,
                            width: 160,
                            height: 100,
                          ),
                          if (item.badge?.isNotEmpty == true)
                            PBadge(
                              text: item.badge,
                              right: 6.0,
                              top: 6.0,
                              type: switch (item.badge) {
                                '充电专属' => PBadgeType.error,
                                _ => PBadgeType.primary,
                              },
                            ),
                          PBadge(
                            text: DurationUtils.formatDuration(
                              item.duration,
                            ),
                            right: 6.0,
                            bottom: 6.0,
                            type: PBadgeType.gray,
                          ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: isCurr ? FontWeight.bold : null,
                                color: isCurr
                                    ? theme.colorScheme.primary
                                    : null,
                              ),
                            ),
                            if (item.type == 24 &&
                                item.intro?.isNotEmpty == true) ...[
                              const SizedBox(height: 3),
                              Text(
                                item.intro!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: AppTextSize.body,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const Spacer(),
                            Text(
                              item.upper!.name!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppTextSize.bodySmall,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (item.type == 2) ...[
                              const SizedBox(height: 3),
                              Row(
                                spacing: 8,
                                children: [
                                  StatWidget(
                                    type: StatType.play,
                                    value: item.cntInfo!.play,
                                  ),
                                  StatWidget(
                                    type: StatType.danmaku,
                                    value: item.cntInfo!.danmaku,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (showDelBtn && !isCurr)
                  Positioned(
                    right: 4,
                    top: 18,
                    child: ReorderableDragStartListener(
                      index: index,
                      child: Tooltip(
                        message: '拖动排序',
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            AppIcons.dragHandle,
                            size: 20,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (showDelBtn && !isCurr)
                  Positioned(
                    right: 12,
                    bottom: -6,
                    child: Tooltip(
                      message: '从队列移除',
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => showConfirmDialog(
                          context: context,
                          title: const Text('确定移除该视频？'),
                          onConfirm: () => _removeItem(index),
                        ),
                        onLongPress: () => _removeItem(index),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            AppIcons.clear,
                            size: 18,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
