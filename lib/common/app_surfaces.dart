import 'package:PiliPlus/common/design_tokens.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:material_ui/material_ui.dart';

/// One semantic background schedule for every page in the app.
///
/// Widgets should ask for a role (page / card / field / muted) instead of
/// choosing arbitrary grey shades or overloading `colorScheme.surface`.
@immutable
final class AppSurfaces {
  const AppSurfaces({
    required this.page,
    required this.card,
    required this.field,
    required this.muted,
    required this.border,
    this.scrim = AppPalette.coverScrim,
  });

  factory AppSurfaces.fromScheme(ColorScheme scheme) => AppSurfaces(
    page: scheme.surface,
    card: scheme.surfaceContainerLow,
    field: scheme.surfaceContainerHigh,
    muted: scheme.surfaceContainerHighest,
    border: scheme.outlineVariant,
  );

  factory AppSurfaces.fromTheme(ThemeData theme) =>
      AppSurfaces.fromScheme(theme.colorScheme);

  static AppSurfaces of(BuildContext context) =>
      AppSurfaces.fromTheme(Theme.of(context));

  final Color page;
  final Color card;
  final Color field;
  final Color muted;
  final Color border;
  final Color scrim;
}

extension AppSurfacesContext on BuildContext {
  AppSurfaces get surfaces => AppSurfaces.of(this);
}

extension AppSurfacesTheme on ThemeData {
  AppSurfaces get surfaces => AppSurfaces.fromTheme(this);
}
