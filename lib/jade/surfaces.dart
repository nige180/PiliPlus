import 'package:material_ui/material_ui.dart';

class JadeHeader extends StatelessWidget {
  const JadeHeader({
    super.key,
    required this.avatar,
    required this.hint,
    required this.onSearch,
    required this.messages,
  });
  final Widget avatar, messages;
  final String hint;
  final VoidCallback onSearch;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      color: c.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            avatar,
            const SizedBox(width: 8),
            Expanded(
              child: InkWell(
                onTap: onSearch,
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 22,
                        color: c.primary,
                        semanticLabel: '搜索',
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          hint.isEmpty ? '搜索视频、作者或番剧' : hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.35,
                            letterSpacing: 0,
                            color: c.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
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

class JadeDock extends StatelessWidget {
  const JadeDock({
    super.key,
    required this.index,
    required this.labels,
    required this.icons,
    required this.select,
  });
  final int index;
  final List<String> labels;
  final List<Widget> icons;
  final ValueChanged<int> select;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      color: c.surface,
      child: SafeArea(
        top: false,
        maintainBottomViewPadding: true,
        child: Row(
          children: [
            for (int i = 0; i < labels.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  button: true,
                  child: InkWell(
                    onTap: () => select(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOut,
                            width: 52,
                            height: 30,
                            decoration: BoxDecoration(
                              color: i == index
                                  ? c.primaryContainer
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            alignment: Alignment.center,
                            child: IconTheme(
                              data: IconThemeData(
                                size: 22,
                                color: i == index
                                    ? c.onPrimaryContainer
                                    : c.onSurfaceVariant,
                              ),
                              child: icons[i],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            labels[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.25,
                              letterSpacing: 0,
                              fontWeight: i == index
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: i == index
                                  ? c.primary
                                  : c.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class JadeStory extends StatelessWidget {
  const JadeStory({
    super.key,
    required this.cover,
    required this.title,
    required this.author,
    required this.stats,
    required this.duration,
    required this.menu,
    required this.open,
    required this.hold,
  });
  final Widget cover, stats, menu;
  final String title, author, duration;
  final VoidCallback open, hold;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      color: c.surface,
      child: InkWell(
        onTap: open,
        onLongPress: hold,
        onSecondaryTap: hold,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    cover,
                    if (duration.isNotEmpty)
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xC4101618),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            child: Text(
                              duration,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                                letterSpacing: 0,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 17,
                          height: 1.4,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.onSurfaceVariant,
                                fontSize: 13,
                                height: 1.4,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: stats,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                menu,
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class JadeLibrary extends StatelessWidget {
  const JadeLibrary({super.key, required this.entries});
  final List<({IconData icon, String title, VoidCallback? tap})> entries;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      color: c.surface,
      child: Column(
        children: [
          for (final item in entries)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 2,
              ),
              onTap: item.tap,
              leading: Icon(item.icon, color: c.primary, size: 22),
              title: Text(
                item.title,
                style: TextStyle(
                  fontSize: 16,
                  letterSpacing: 0,
                  height: 1.4,
                  color: c.onSurface,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: c.outline,
              ),
            ),
        ],
      ),
    );
  }
}

class JadeAction extends StatelessWidget {
  const JadeAction({
    super.key,
    required this.art,
    required this.label,
    required this.active,
  });
  final Widget art, label;
  final bool active;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 44,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active
                    ? c.primary.withValues(alpha: .1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: art,
            ),
            const SizedBox(height: 3),
            label,
          ],
        ),
      ),
    );
  }
}
