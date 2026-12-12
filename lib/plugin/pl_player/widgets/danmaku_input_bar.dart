import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:material_ui/material_ui.dart';

/// 全屏播放器底部的弹幕输入条（对齐官方 B 站全屏样式）。
///
/// 官方实测（1440×3168 截屏，dpr=4）：
/// - 一条 **纯白实心** 胶囊，不是半透明——所以视频再亮也不会糊
/// - 高约 36dp，圆角取半高（18dp）
/// - 胶囊内部 **没有** 放大镜等图标，只有从左边距开始的提示文字
/// - 文字是深色（黑 + 不透明度），不是白色
/// - 左右各留 4dp 与「弹幕开关」「字幕 / 倍速 / 清晰度」隔开
///
/// 附带 `DanmakuTextAction`：官方底栏右侧的「字幕」「倍速」「1080P」
/// 是**纯文字按钮**，不带图标、不带背景，这里统一成一个组件，
/// 避免各处再写一遍字号/字重/内边距导致大小不一。
class DanmakuInputBar extends StatelessWidget {
  const DanmakuInputBar({
    super.key,
    required this.onTap,
    this.hint = '发个友善的弹幕见证当下',
    this.enabled = true,
  });

  final VoidCallback onTap;
  final String hint;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled
          ? () {
              feedBack();
              onTap();
            }
          : null,
      child: Container(
        height: AppMetric.fsDanmakuBarHeight,
        padding: EdgeInsets.symmetric(
          horizontal: AppMetric.fsDanmakuBarPadH,
        ),
        decoration: BoxDecoration(
          // 官方是纯白实心胶囊（实测 #FFFFFF），不是半透明白。
          color: Colors.white.withValues(alpha: enabled ? 1.0 : 0.5),
          borderRadius: BorderRadius.all(
            Radius.circular(AppMetric.fsDanmakuBarHeight / 2),
          ),
        ),
        alignment: Alignment.centerLeft,
        child: Text(
          enabled ? hint : '当前无法发送弹幕',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: AppMetric.fsDanmakuBarFontSize,
            height: 1.2,
            // 官方文字是深色，白底上必须用深色才看得清。
            color: Colors.black.withValues(alpha: enabled ? 0.72 : 0.35),
          ),
        ),
      ),
    );
  }
}

/// 官方全屏底栏右侧的纯文字动作按钮（字幕 / 倍速 / 清晰度）。
///
/// 官方这三个都不是图标按钮，也没有背景和描边，就是白字，
/// 字号比弹幕条略大，字间距紧。抽成组件统一调度。
class DanmakuTextAction extends StatelessWidget {
  const DanmakuTextAction({
    super.key,
    required this.label,
    this.onTap,
  });

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppMetric.fsTextActionPadH,
        vertical: AppMetric.fsTextActionPadV,
      ),
      child: Text(
        label,
        maxLines: 1,
        style: TextStyle(
          fontSize: AppMetric.fsTextActionFontSize,
          height: 1.1,
          color: Colors.white,
        ),
      ),
    );
    if (onTap == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        feedBack();
        onTap!();
      },
      child: child,
    );
  }
}
