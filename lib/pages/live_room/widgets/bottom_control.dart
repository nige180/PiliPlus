import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/models/common/video/base_quality.dart';
import 'package:PiliPlus/pages/live_room/controller.dart';
import 'package:PiliPlus/pages/video/widgets/header_mixin.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/models/video_fit_type.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/common_btn.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/play_pause_btn.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class BottomControl extends StatefulWidget {
  const BottomControl({
    super.key,
    required this.plPlayerController,
    required this.liveRoomCtr,
    required this.onRefresh,
    this.subTitleStyle = const TextStyle(fontSize: AppTextSize.bodySmall),
    this.titleStyle = const TextStyle(fontSize: AppTextSize.bodyLarge),
  });

  final PlPlayerController plPlayerController;
  final LiveRoomController liveRoomCtr;
  final VoidCallback onRefresh;

  final TextStyle subTitleStyle;
  final TextStyle titleStyle;

  @override
  State<BottomControl> createState() => _BottomControlState();
}

class _BottomControlState extends State<BottomControl> with HeaderMixin {
  late final LiveRoomController liveRoomCtr = widget.liveRoomCtr;
  @override
  late final PlPlayerController plPlayerController = widget.plPlayerController;
  @override
  ThemeData get theme => ThemeUtils.darkTheme;

  @override
  Widget build(BuildContext context) {
    final isFullScreen = plPlayerController.isFullScreen.value;
    return Padding(
      padding: const .symmetric(horizontal: 10, vertical: 5),
      child: Material(
        type: .transparency,
        child: Row(
          children: [
            PlayOrPauseButton(plPlayerController: plPlayerController),
            ComBtn(
              height: AppMetric.touchTarget,
              width: AppMetric.touchTarget,
              tooltip: '刷新',
              icon: const Icon(
                AppIcons.refresh,
                size: 18,
                color: AppOverlayPalette.white,
              ),
              onTap: widget.onRefresh,
            ),
            const Spacer(),
            ComBtn(
              height: AppMetric.touchTarget,
              width: AppMetric.touchTarget,
              tooltip: '屏蔽',
              icon: const Icon(
                size: 18,
                AppIcons.block,
                color: AppOverlayPalette.white,
              ),
              onTap: () {
                if (kDebugMode || liveRoomCtr.isMainLogin) {
                  Get.toNamed(
                    '/liveDmBlockPage',
                    parameters: {
                      'roomId': liveRoomCtr.roomId.toString(),
                    },
                    arguments: liveRoomCtr,
                  );
                } else {
                  SmartDialog.showToast('账号未登录');
                }
              },
            ),
            const SizedBox(width: 3),
            Obx(
              () {
                final enableShowLiveDanmaku =
                    plPlayerController.enableShowLiveDanmaku.value;
                return ComBtn(
                  height: AppMetric.touchTarget,
                  width: AppMetric.touchTarget,
                  toggled: enableShowLiveDanmaku,
                  tooltip: "${enableShowLiveDanmaku ? '关闭' : '开启'}弹幕",
                  icon: enableShowLiveDanmaku
                      ? const Icon(
                          size: 18,
                          AppIcons.subtitles,
                          color: AppOverlayPalette.white,
                        )
                      : const Icon(
                          size: 18,
                          AppIcons.subtitlesOffOutlined,
                          color: AppOverlayPalette.white,
                        ),
                  onTap: () {
                    final newVal = !enableShowLiveDanmaku;
                    plPlayerController.enableShowLiveDanmaku.value = newVal;
                    if (!plPlayerController.tempPlayerConf) {
                      GStorage.setting.put(
                        SettingBoxKey.enableShowLiveDanmaku,
                        newVal,
                      );
                    }
                  },
                );
              },
            ),
            ComBtn(
              height: AppMetric.touchTarget,
              width: AppMetric.touchTarget,
              tooltip: '弹幕设置',
              icon: const Icon(
                size: 18,
                AppIcons.dmSettings,
                color: AppOverlayPalette.white,
              ),
              onTap: () => showSetDanmaku(isLive: true),
            ),
            Obx(
              () => PopupMenuButton<VideoFitType>(
                tooltip: '画面比例',
                initialValue: plPlayerController.videoFit.value,
                color: AppOverlayPalette.black.withValues(alpha: 0.8),
                itemBuilder: (context) {
                  return VideoFitType.values
                      .map(
                        (boxFit) => PopupMenuItem<VideoFitType>(
                          height: 35,
                          padding: const EdgeInsets.only(left: 32),
                          value: boxFit,
                          onTap: () =>
                              plPlayerController.toggleVideoFit(boxFit),
                          child: Text(
                            boxFit.desc,
                            style: const TextStyle(
                              color: AppOverlayPalette.white,
                              fontSize: AppTextSize.body,
                            ),
                          ),
                        ),
                      )
                      .toList();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppMetric.pagePaddingCompact,
                  ),
                  child: Text(
                    plPlayerController.videoFit.value.desc,
                    style: const TextStyle(color: AppOverlayPalette.white, fontSize: AppTextSize.body),
                  ),
                ),
              ),
            ),
            Obx(
              () {
                final quality = liveRoomCtr.currentQn.value;
                if (quality == null) {
                  return const SizedBox.shrink();
                }
                return PopupMenuButton<LiveQuality>(
                  tooltip: '画质',
                  padding: .zero,
                  initialValue: quality,
                  onSelected: liveRoomCtr.changeQn,
                  color: AppOverlayPalette.black.withValues(alpha: 0.8),
                  itemBuilder: (context) {
                    return liveRoomCtr.acceptQnList
                        .map(
                          (e) => PopupMenuItem<LiveQuality>(
                            height: 35,
                            padding: const EdgeInsets.only(left: 32),
                            value: e,
                            child: Text(
                              e.desc,
                              style: const TextStyle(
                                color: AppOverlayPalette.white,
                                fontSize: AppTextSize.body,
                              ),
                            ),
                          ),
                        )
                        .toList();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppMetric.pagePaddingCompact,
                    ),
                    child: Text(
                      quality.desc,
                      style: const TextStyle(color: AppOverlayPalette.white, fontSize: AppTextSize.body),
                    ),
                  ),
                );
              },
            ),
            if (!plPlayerController.isDesktopPip)
              ComBtn(
                height: AppMetric.touchTarget,
                width: AppMetric.touchTarget,
                toggled: isFullScreen,
                tooltip: isFullScreen ? '退出全屏' : '全屏',
                icon: isFullScreen
                    ? const Icon(
                        AppIcons.fullscreenExit,
                        size: 24,
                        color: AppOverlayPalette.white,
                      )
                    : const Icon(
                        AppIcons.fullscreen,
                        size: 24,
                        color: AppOverlayPalette.white,
                      ),
                onTap: () =>
                    plPlayerController.triggerFullScreen(status: !isFullScreen),
                onSecondaryTap: () => plPlayerController.triggerFullScreen(
                  status: !isFullScreen,
                  inAppFullScreen: true,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
