import 'package:PiliPlus/utils/feed_back.dart';
import 'package:material_ui/material_ui.dart';

/// 全屏播放器底部的弹幕输入条（对齐官方 B 站全屏样式）。
///
/// 官方样式（见官方全屏截图）：
/// - 横跨底部中间区域，圆角胶囊
/// - 半透明白底，深色提示文字
/// - 点击唤起发弹幕面板，本身不可直接输入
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
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          // 官方是浅色半透明底，压在视频上
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
        alignment: Alignment.centerLeft,
        child: Text(
          enabled ? hint : '当前无法发送弹幕',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            height: 1.2,
            color: Colors.white.withValues(alpha: enabled ? 0.82 : 0.5),
          ),
        ),
      ),
    );
  }
}
