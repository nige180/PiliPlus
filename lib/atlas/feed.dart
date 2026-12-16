import 'package:PiliPlus/common/app_icons.dart';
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
      child: Material(
        color: c.surface,
        shape: Style.cardShape(c),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 24, color: c.primary),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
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
            Icon(
              error == null ? Icons.inbox_outlined : Icons.cloud_off_outlined,
              color: error == null ? c.onSurfaceVariant : c.error,
              size: 36,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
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
