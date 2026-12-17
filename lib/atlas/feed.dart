import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

class AtlasDestination extends StatelessWidget {
  const AtlasDestination({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: Theme.of(context).cardTheme.color ?? c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppMetric.cardRadius),
          side: BorderSide(
            color: Style.cardBorderColor(c),
            width: AppMetric.cardBorderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            feedBack();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, size: 22, color: c.onPrimaryContainer),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w500,
                    color: c.onSurface,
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

class AtlasFeedNotice extends StatelessWidget {
  const AtlasFeedNotice({
    super.key,
    required this.title,
    required this.reload,
    this.error,
  });
  final String title;
  final VoidCallback reload;
  final String? error;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: error == null
                    ? Theme.of(context).cardTheme.color ?? c.surface
                    : c.errorContainer,
                borderRadius: BorderRadius.circular(22),
                border: error == null
                    ? Border.all(
                        color: c.outlineVariant,
                        width: 0.6,
                      )
                    : null,
              ),
              child: Icon(
                error == null ? AppIcons.inbox : AppIcons.cloudOff,
                color: error == null ? c.onSurfaceVariant : c.onErrorContainer,
                size: 30,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (error?.isNotEmpty == true)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.onSurfaceVariant,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: reload,
              icon: const Icon(AppIcons.refresh),
              label: Text(error == null ? '刷新' : '重试'),
            ),
          ],
        ),
      ),
    );
  }
}
