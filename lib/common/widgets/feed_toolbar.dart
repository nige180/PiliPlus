import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

/// The touch surface stays 48dp high; only the visible search field is inset.
class FeedToolbar extends StatelessWidget {
  const FeedToolbar({
    super.key,
    required this.avatar,
    required this.hint,
    required this.onSearch,
    required this.messages,
  });
  final Widget avatar;
  final Widget messages;
  final String hint;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.of(context);
    return Material(
      color: Style.cardColor(Theme.of(context)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            SizedBox.square(dimension: 48, child: Center(child: avatar)),
            Expanded(
              child: Semantics(
                button: true,
                label: '搜索',
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: onSearch,
                  child: Center(
                    child: Ink(
                      height: 36,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: colors.outlineVariant,
                          width: .6,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppMetric.pagePaddingCompact,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.search,
                            size: 20,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              hint.isEmpty ? '搜索视频、番剧、UP 主' : hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 14,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            messages,
          ],
        ),
      ),
    );
  }
}
