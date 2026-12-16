import 'package:PiliPlus/jade/surfaces.dart';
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

  final bool compact, showStats;
  final int titleLines;
  const VideoCardV({
    super.key,
    required this.videoItem,
    this.onRemove,
    this.compact = false,
    this.showStats = true,
    this.titleLines = 2,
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
    return JadeStory(
      compact: compact,
      titleLines: titleLines,
      title: videoItem.title,
      author: '$_ownerPrefix · ${videoItem.owner.name}',
      duration: videoItem.duration > 0
          ? DurationUtils.formatDuration(videoItem.duration)
          : '',
      open: onPushDetail,
      hold: onLongPress,
      cover: LayoutBuilder(
        builder: (context, box) => NetworkImgLayer(
          src: videoItem.cover,
          width: box.maxWidth,
          height: box.maxHeight,
          borderRadius: const BorderRadius.vertical(top: Style.imgRadius),
          animate: false,
        ),
      ),
      stats: !showStats
          ? const SizedBox.shrink()
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                StatWidget(
                  type: .play,
                  value: videoItem.stat.view,
                  color: Colors.white,
                ),
                if (videoItem.goto != 'picture')
                  StatWidget(
                    type: .danmaku,
                    value: videoItem.stat.danmu,
                    color: Colors.white,
                  ),
              ],
            ),
      menu: videoItem.goto == 'av'
          ? SizedBox.square(
              dimension: AppMetric.homeAuthorMinHeight,
              child: VideoPopupMenu(
                iconSize: 18,
                videoItem: videoItem,
                onRemove: onRemove,
              ),
            )
          : const SizedBox.shrink(),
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

  static final shortFormat = DateFormat('M-d');
  static final longFormat = DateFormat('yy-M-d');

  Widget videoStat(ThemeData theme) {
    return Row(
      children: [
        StatWidget(type: .play, value: videoItem.stat.view),
        if (videoItem.goto != 'picture') ...[
          const SizedBox(width: 4),
          StatWidget(type: .danmaku, value: videoItem.stat.danmu),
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
