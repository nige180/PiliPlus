import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/common/widgets/video_popup_menu.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/models/model_rec_video_item.dart';
import 'package:PiliPlus/models_new/video/video_detail/dimension.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/dimension_ext.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

// 视频卡片 - 垂直布局
class VideoCardV extends StatelessWidget {
  final BaseRcmdVideoItemModel videoItem;
  final VoidCallback? onRemove;

  const VideoCardV({
    super.key,
    required this.videoItem,
    this.onRemove,
  });

  Future<void> onPushDetail() async {
    switch (videoItem.goto) {
      case 'bangumi':
        PageUtils.viewPgc(epId: videoItem.param!);
        break;
      case 'av':
        var bvid = videoItem.bvid ?? IdUtils.av2bv(videoItem.aid!);
        var cid = videoItem.cid;
        bool isVertical = false;
        Dimension? dimension;
        if (videoItem is RcmdVideoItemAppModel) {
          if (videoItem.uri case final uri?) {
            isVertical = uri.isVerticalFromUri;
          }
        }
        if (cid == null) {
          if (await SearchHttp.ab2cWithDimension(aid: videoItem.aid, bvid: bvid)
              case final res?) {
            cid = res.cid;
            dimension = res.dimension;
          }
        }
        if (cid != null) {
          PageUtils.toVideoPage(
            aid: videoItem.aid,
            bvid: bvid,
            cid: cid,
            cover: videoItem.cover,
            title: videoItem.title,
            isVertical: isVertical,
            dimension: dimension,
          );
        }
        break;
      // 动态
      case 'picture':
        try {
          PiliScheme.routePushFromUrl(videoItem.uri!);
        } catch (err) {
          SmartDialog.showToast(err.toString());
        }
        break;
      default:
        if (videoItem.uri?.isNotEmpty == true) {
          PiliScheme.routePushFromUrl(videoItem.uri!);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    void onLongPress() => imageSaveDialog(
      title: videoItem.title,
      cover: videoItem.cover,
      bvid: videoItem.bvid,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Card(
          child: InkWell(
            onTap: onPushDetail,
            onLongPress: onLongPress,
            onSecondaryTap: PlatformUtils.isMobile ? null : onLongPress,
            borderRadius: Style.cardRadius,
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: Style.aspectRatio,
                  child: LayoutBuilder(
                    builder: (context, boxConstraints) {
                      double maxWidth = boxConstraints.maxWidth;
                      double maxHeight = boxConstraints.maxHeight;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          NetworkImgLayer(
                            src: videoItem.cover,
                            width: maxWidth,
                            height: maxHeight,
                            borderRadius: Style.cardRadius,
                          ),
                          // 底部渐变：让悬浮统计可读，不压在标题区
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 56,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: Style.cardRadius,
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: .38),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // 播放 / 弹幕 / 时长：同一行、同一字号、同一颜色，
                          // 官方样式是三个计数平铺在封面底部（时长不再单独做角标）
                          Positioned(
                            left: AppMetric.coverStatInset + 2,
                            right: AppMetric.coverStatInset + 2,
                            bottom: AppMetric.coverStatInset,
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                StatWidget(
                                  type: .play,
                                  value: videoItem.stat.view,
                                  color: Colors.white.withValues(alpha: .92),
                                  iconSize: AppMetric.coverStatFontSize,
                                  fontSize: AppMetric.coverStatFontSize,
                                ),
                                const SizedBox(width: 7),
                                if (videoItem.goto != 'picture')
                                  StatWidget(
                                    type: .danmaku,
                                    value: videoItem.stat.danmu,
                                    color: Colors.white.withValues(alpha: .92),
                                    iconSize: AppMetric.coverStatFontSize,
                                    fontSize: AppMetric.coverStatFontSize,
                                  ),
                                const Spacer(),
                                if (videoItem.duration > 0)
                                  Text(
                                    DurationUtils.formatDuration(
                                      videoItem.duration,
                                    ),
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: AppMetric.coverStatFontSize,
                                      height: 1.2,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.white.withValues(
                                        alpha: .92,
                                      ),
                                      shadows: const [
                                        Shadow(
                                          blurRadius: 3,
                                          color: Color(0x99000000),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                content(context),
              ],
            ),
          ),
        ),
        if (videoItem.goto == 'av')
          Positioned(
            right: -5,
            bottom: -2,
            width: 29,
            height: 29,
            child: VideoPopupMenu(
              iconSize: 17,
              videoItem: videoItem,
              onRemove: onRemove,
            ),
          ),
      ],
    );
  }

  Widget content(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      // 内边距走令牌，与网格间距同一套数值来源
      padding: const .fromLTRB(
        AppMetric.cardTextPadH,
        AppMetric.cardTextPadV,
        AppMetric.cardTextPadH,
        AppMetric.cardTextPadV,
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          // 标题贴顶，最多两行
          Text(
            videoItem.title,
            maxLines: 2,
            overflow: .ellipsis,
            style: const TextStyle(
              fontSize: AppMetric.cardTitleFontSize,
              height: AppMetric.cardTitleHeight,
            ),
          ),
          // 用 Spacer 把 UP 行压到底部：单行标题时自动补足，
          // 两行标题时正好是官方那 7.5dp 间距。
          // 之前出现「大空白」不是 Spacer 的错，是网格单元格高度算错了。
          const Spacer(),
          Row(
            spacing: 2,
            children: [
                if (videoItem.goto == 'bangumi')
                  PBadge(
                    text: videoItem.pgcBadge,
                    isStack: false,
                    size: .small,
                    type: .line_primary,
                    fontSize: 10,
                  ),
                if (videoItem.rcmdReason != null)
                  PBadge(
                    text: videoItem.rcmdReason,
                    isStack: false,
                    size: .small,
                    type: .secondary,
                  ),
                if (videoItem.isFollowed)
                  const PBadge(
                    text: '已关注',
                    isStack: false,
                    size: .small,
                    type: .secondary,
                  ),
                // 官方作者名区域的前缀标签：UP / 图文 / 竖屏 共用同一个
                // 灰色空心框样式（PBadgeType.up），只换文字。
                // 之前漏了图文与竖屏两种，导致只有普通视频有前置标。
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: PBadge(
                    text: _ownerPrefix,
                    isStack: false,
                    size: .small,
                    type: .up,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    videoItem.owner.name.toString(),
                    maxLines: 1,
                    overflow: .ellipsis,
                    semanticsLabel: 'UP：${videoItem.owner.name}',
                    style: TextStyle(
                      // 官方 UP 主行：12sp / 行高 1.25（实测字形 38px/4 = 9.5dp）
                      height: 1.25,
                      fontSize: 12,
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ),
                if (videoItem.goto == 'av') const SizedBox(width: 10),
            ],
          ),
        ],
      ),
    );
  }


  /// 官方作者名左侧的前缀标签文字：
  /// 普通视频 → UP，图文 → 图文，竖屏 → 竖屏
  String get _ownerPrefix {
    if (videoItem.goto == 'picture') return '图文';
    if (videoItem is RcmdVideoItemAppModel &&
        videoItem.uri?.isVerticalFromUri == true) {
      return '竖屏';
    }
    return 'UP';
  }

  static final shortFormat = DateFormat('M-d');  static final longFormat = DateFormat('yy-M-d');

  Widget videoStat(ThemeData theme) {
    return Row(
      children: [
        StatWidget(
          type: .play,
          value: videoItem.stat.view,
        ),
        if (videoItem.goto != 'picture') ...[
          const SizedBox(width: 4),
          StatWidget(
            type: .danmaku,
            value: videoItem.stat.danmu,
          ),
        ],
        if (videoItem is RcmdVideoItemModel) ...[
          const Spacer(),
          Text.rich(
            maxLines: 1,
            TextSpan(
              style: TextStyle(
                fontSize: theme.textTheme.labelSmall!.fontSize,
                color: theme.colorScheme.outline.withValues(alpha: 0.8),
              ),
              text: DateFormatUtils.dateFormat(
                videoItem.pubdate,
                short: shortFormat,
                long: longFormat,
              ),
            ),
          ),
          const SizedBox(width: 2),
        ],
      ],
    );
  }
}
