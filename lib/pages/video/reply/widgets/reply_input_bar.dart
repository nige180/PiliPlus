import 'package:PiliPlus/utils/feed_back.dart';
import 'package:material_ui/material_ui.dart';

/// 评论区常驻输入条（对齐官方 B 站评论区底部样式）。
///
/// 官方样式要点（取自 m.bilibili.com 评论区）：
/// - 固定在列表底部，不随内容滚动
/// - 圆角胶囊（高度 40、圆角 20），浅灰底
/// - 左侧小头像位，右侧提示文字
/// - 点击进入发布页，本身不可输入
class ReplyInputBar extends StatelessWidget {
  const ReplyInputBar({
    super.key,
    required this.onTap,
    this.hint = '发一条友善的评论',
    this.avatar,
    this.enabled = true,
  });

  final VoidCallback onTap;
  final String hint;
  final Widget? avatar;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark ? const Color(0xFF1F2226) : const Color(0xFFF6F7F8);
    final hintColor = isDark ? const Color(0xFF9CA3AD) : const Color(0xFF9499A0);

    return Material(
      color: colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          child: Row(
            children: [
              if (avatar != null) ...[
                SizedBox.square(dimension: 28, child: avatar),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: enabled
                      ? () {
                          feedBack();
                          onTap();
                        }
                      : null,
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: barBg,
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                    ),
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: hintColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            enabled ? hint : '当前无法评论',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.3,
                              color: hintColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
