import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/utils/font_utils.dart';
import 'package:PiliPlus/utils/reading_palette.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/typography.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoThemeData;
import 'package:flutter/foundation.dart' show PlatformDispatcher;
import 'package:material_ui/material_ui.dart';

abstract final class ThemeUtils {
  static late ThemeData lightTheme;
  static late ThemeData darkTheme;
  static late ThemeMode themeMode;

  static ThemeData get theme {
    if (themeMode == .dark ||
        (themeMode == .system &&
            PlatformDispatcher.instance.platformBrightness == .dark)) {
      return darkTheme;
    }
    return lightTheme;
  }

  static bool get isDarkMode => theme.isDark;

  static String themeUrl(bool isDark) =>
      'native.theme=${isDark ? 2 : 1}&night=${isDark ? 1 : 0}';

  static ThemeData getThemeData({
    required ColorScheme colorScheme,
    required bool isDynamic,
    bool isDark = false,
  }) {
    if (!isDynamic && Pref.customColor == 1) {
      colorScheme = ColorScheme.fromSeed(
        seedColor: AppPalette.brandLight,
        brightness: colorScheme.brightness,
      );
    }
    colorScheme = readingPalette(
      colorScheme,
      pureBlack: isDark && Pref.isPureBlackTheme,
      neutral: Pref.quietSurfaces,
      strongText: Pref.strongText,
    );
    final pageBg = colorScheme.surface;
    final cardBg = colorScheme.surfaceContainerLow;
    final fieldBg = colorScheme.surfaceContainerHigh;
    final fontWeight = Pref.appFontWeight;
    final fontFamily = FontUtils.fontFamily;
    final textTheme = AppTypography.textTheme(
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      globalWeight: fontWeight,
      relaxedReading: Pref.relaxedReading,
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppMetric.controlRadius),
    );
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppMetric.cardRadius),
    );
    final sheetShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppMetric.sheetRadius),
    );
    final titleStyle = TextStyle(
      fontSize: AppTypography.sizeTitle,
      height: AppTypography.heightTitle,
      letterSpacing: AppTypography.tracking,
      fontWeight: fontWeight == FontWeight.w400 ? FontWeight.w600 : fontWeight,
      fontFamily: fontFamily,
      color: colorScheme.onSurface,
    );

    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      iconTheme: IconThemeData(size: 24, color: colorScheme.onSurface),
      primaryIconTheme: IconThemeData(size: 24, color: colorScheme.onPrimary),
      splashColor: colorScheme.primary.withValues(alpha: .08),
      highlightColor: Colors.transparent,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldBg,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        prefixIconColor: colorScheme.onSurfaceVariant,
        suffixIconColor: colorScheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: const OutlineInputBorder(
          borderRadius: Style.mdRadius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: Style.mdRadius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Style.mdRadius,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: Style.mdRadius,
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: textTheme.labelLarge,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: colorScheme.outlineVariant,
        splashBorderRadius: Style.controlRadius,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(width: 3, color: colorScheme.primary),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: controlShape,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: fieldBg,
        selectedColor: colorScheme.primaryContainer,
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
        shape: controlShape,
        side: BorderSide.none,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        titleSpacing: 16,
        toolbarHeight: 56,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(size: 24, color: colorScheme.onSurface),
        actionsIconTheme: IconThemeData(size: 24, color: colorScheme.onSurface),
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        titleTextStyle: titleStyle,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 0.6,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: controlShape,
        elevation: 2,
        actionTextColor: colorScheme.inversePrimary,
        closeIconColor: colorScheme.onInverseSurface,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: fontWeight,
          color: colorScheme.onInverseSurface,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: 2,
        surfaceTintColor: Colors.transparent,
        textStyle: textTheme.bodyLarge,
        iconSize: 20,
        color: cardBg,
        shape: controlShape,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
        color: cardBg,
        shape: cardShape,
        surfaceTintColor: Colors.transparent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        color: colorScheme.primary,
        refreshBackgroundColor: fieldBg,
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: titleStyle.copyWith(
          fontSize: AppTypography.sizeTitleLarge,
        ),
        backgroundColor: cardBg,
        shape: sheetShape,
        contentTextStyle: textTheme.bodyLarge,
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppMetric.sheetRadius),
          ),
        ),
      ),
      // ignore: deprecated_member_use
      sliderTheme: const SliderThemeData(year2023: false),
      tooltipTheme: TooltipThemeData(
        textStyle: TextStyle(
          fontSize: 13,
          height: AppTypography.heightCaption,
          letterSpacing: AppTypography.tracking,
          color: colorScheme.onInverseSurface,
          fontFamily: fontFamily,
          fontWeight: fontWeight,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: colorScheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppMetric.controlRadius),
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        selectionHandleColor: colorScheme.primary,
      ),
      switchTheme: SwitchThemeData(
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        materialTapTargetSize: const WidgetStatePropertyAll(
          MaterialTapTargetSize.shrinkWrap,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : colorScheme.outlineVariant,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colorScheme.onPrimary
              : colorScheme.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest,
        ),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
      ),
      listTileTheme: ListTileThemeData(
        controlAffinity: .leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minLeadingWidth: 24,
        horizontalTitleGap: 12,
        iconColor: colorScheme.onSurfaceVariant,
        textColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontSize: 15,
          height: 1.4,
        ),
        subtitleTextStyle: textTheme.bodySmall?.copyWith(
          fontSize: 13,
          height: 1.4,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(40, 40)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14),
          ),
          visualDensity: VisualDensity.compact,
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colorScheme.onSurface.withValues(alpha: .38)
                : colorScheme.onSurface,
          ),
          iconSize: const WidgetStatePropertyAll(18.0),
          side: WidgetStatePropertyAll(
            BorderSide(color: colorScheme.outlineVariant),
          ),
          shape: WidgetStatePropertyAll(controlShape),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(40, 40)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16),
          ),
          visualDensity: VisualDensity.compact,
          elevation: const WidgetStatePropertyAll(0.0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          iconSize: const WidgetStatePropertyAll(18.0),
          shape: WidgetStatePropertyAll(controlShape),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(40, 40)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12),
          ),
          visualDensity: VisualDensity.compact,
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colorScheme.onSurface.withValues(alpha: .38)
                : colorScheme.primary,
          ),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          shape: WidgetStatePropertyAll(controlShape),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.square(44)),
          iconSize: const WidgetStatePropertyAll(22),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colorScheme.onSurface.withValues(alpha: .38)
                : colorScheme.onSurfaceVariant,
          ),
          shape: WidgetStatePropertyAll(controlShape),
          overlayColor: WidgetStatePropertyAll(
            colorScheme.primary.withValues(alpha: .08),
          ),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colorScheme.primary
              : colorScheme.onSurfaceVariant,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colorScheme.primary
              : Colors.transparent,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: ZoomPageTransitionsBuilder()},
      ),
    );

    final navigationBarTheme = NavigationBarThemeData(
      height: AppMetric.navBarHeight,
      backgroundColor: cardBg,
      indicatorColor: colorScheme.primaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: AppMetric.navIconSize,
          color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: AppMetric.navLabelSize,
          height: 1.2,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
        );
      }),
    );
    final bottomNavigationBarTheme = BottomNavigationBarThemeData(
      backgroundColor: cardBg,
      elevation: 0,
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: colorScheme.onSurfaceVariant,
      selectedIconTheme: IconThemeData(
        size: AppMetric.navIconSize,
        color: colorScheme.primary,
      ),
      unselectedIconTheme: IconThemeData(
        size: AppMetric.navIconSize,
        color: colorScheme.onSurfaceVariant,
      ),
      selectedLabelStyle: TextStyle(
        fontSize: AppMetric.navLabelSize,
        color: colorScheme.primary,
        height: 1.3,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: AppMetric.navLabelSize,
        color: colorScheme.onSurfaceVariant,
        height: 1.3,
      ),
      type: BottomNavigationBarType.fixed,
    );

    return theme.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: pageBg,
      canvasColor: pageBg,
      navigationBarTheme: navigationBarTheme,
      bottomNavigationBarTheme: bottomNavigationBarTheme,
    );
  }
}
