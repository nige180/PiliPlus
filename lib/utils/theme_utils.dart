import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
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
    final black = isDark && Pref.isPureBlackTheme;
    final neutral = Pref.quietSurfaces;
    if (!isDynamic && Pref.customColor == 1) {
      colorScheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFFBA164F),
        brightness: colorScheme.brightness,
      );
    }
    colorScheme = readingPalette(
      colorScheme,
      pureBlack: black,
      neutral: neutral,
      strongText: Pref.strongText,
    );
    final pageBg = black
        ? Colors.black
        : !neutral
        ? colorScheme.surfaceContainerLow
        : isDark
        ? AppPalette.pageDark
        : AppPalette.pageLight;
    final cardBg = black ? colorScheme.surfaceContainer : colorScheme.surface;

    final fontWeight = Pref.appFontWeight;
    final fontFamily = FontUtils.fontFamily;

    final textTheme = AppTypography.textTheme(
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      globalWeight: fontWeight,
      relaxedReading: Pref.relaxedReading,
    );

    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: const OutlineInputBorder(
          borderRadius: Style.mdRadius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Style.mdRadius,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        labelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: textTheme.titleSmall,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: colorScheme.outlineVariant,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(width: 3, color: colorScheme.primary),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: const RoundedRectangleBorder(borderRadius: Style.mdRadius),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHighest,
        selectedColor: colorScheme.primaryContainer,
        shape: const RoundedRectangleBorder(borderRadius: Style.mdRadius),
        side: BorderSide.none,
        labelStyle: textTheme.bodySmall,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        titleSpacing: 12,
        toolbarHeight: 56,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(size: 24, color: colorScheme.onSurface),
        actionsIconTheme: IconThemeData(size: 24, color: colorScheme.onSurface),
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        titleTextStyle: TextStyle(
          fontSize: AppTypography.sizeTitle,
          height: AppTypography.heightTitle,
          letterSpacing: AppTypography.tracking,
          fontWeight: fontWeight == FontWeight.w400
              ? FontWeight.w600
              : fontWeight,
          fontFamily: fontFamily,
          color: colorScheme.onSurface,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 0.6,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: Style.mdRadius),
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
        elevation: 3,
        textStyle: textTheme.bodyLarge,
        iconSize: 20,
        color: cardBg,
        shape: Style.cardShape(colorScheme),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
        // 显式给卡片底色，避免 Card 回落到 surface 后与页面同色而不见
        color: cardBg,
        // 圆角走统一令牌。之前没设 shape，Card 用的是 M3 默认 12，
        // 所以改 Style.cardRadius 对卡片完全无效。
        shape: RoundedRectangleBorder(borderRadius: Style.cardRadius),
        surfaceTintColor: Colors.transparent,
      ),
      progressIndicatorTheme: isDark
          ? ProgressIndicatorThemeData(
              // ignore: deprecated_member_use
              year2023: false,
              refreshBackgroundColor: colorScheme.onInverseSurface,
            )
          // ignore: deprecated_member_use
          : const ProgressIndicatorThemeData(year2023: false),
      dialogTheme: DialogThemeData(
        titleTextStyle: TextStyle(
          fontSize: 20,
          height: AppTypography.heightTitle,
          letterSpacing: AppTypography.tracking,
          fontWeight: fontWeight == FontWeight.w400
              ? FontWeight.w600
              : fontWeight,
          fontFamily: fontFamily,
          color: colorScheme.onSurface,
        ),
        backgroundColor: cardBg,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        contentTextStyle: textTheme.bodyLarge,
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardBg,
        shape: const RoundedRectangleBorder(
          borderRadius: Style.bottomSheetRadius,
        ),
      ),
      // ignore: deprecated_member_use
      sliderTheme: const SliderThemeData(year2023: false),
      tooltipTheme: TooltipThemeData(
        textStyle: TextStyle(
          fontSize: 14,
          height: AppTypography.heightCaption,
          letterSpacing: AppTypography.tracking,
          color: Colors.white,
          fontFamily: fontFamily,
          fontWeight: fontWeight,
        ),
        decoration: const BoxDecoration(
          color: Color(0xE6616161), // Colors.grey[700]!.withValues(alpha: 0.9)
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        selectionHandleColor: colorScheme.primary,
      ),
      switchTheme: const SwitchThemeData(
        padding: .zero,
        materialTapTargetSize: .shrinkWrap,
        thumbIcon: WidgetStateProperty<Icon?>.fromMap(
          <WidgetStatesConstraint, Icon?>{
            WidgetState.selected: Icon(Icons.done),
            WidgetState.any: null,
          },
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
        titleTextStyle: textTheme.titleSmall,
        subtitleTextStyle: textTheme.bodySmall?.copyWith(
          color: colorScheme.outline,
        ),
      ),
      outlinedButtonTheme: const OutlinedButtonThemeData(
        style: ButtonStyle(
          iconSize: WidgetStatePropertyAll(18.0),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: Style.mdRadius),
          ),
        ),
      ),
      filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(
          shadowColor: WidgetStatePropertyAll(Colors.transparent),
          iconSize: WidgetStatePropertyAll(18.0),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: Style.mdRadius),
          ),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: ZoomPageTransitionsBuilder()},
      ),
    );
    final navigationBarTheme = NavigationBarThemeData(
      height: AppMetric.navBarHeight,
      backgroundColor: cardBg,
      indicatorColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: AppMetric.navIconSize,
          color: selected ? colorScheme.primary : colorScheme.outline,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: AppMetric.navLabelSize,
          height: 1.15,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? colorScheme.primary : colorScheme.outline,
        );
      }),
    );

    final bottomNavigationBarTheme = BottomNavigationBarThemeData(
      backgroundColor: cardBg,
      elevation: 0,
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: colorScheme.outline,
      selectedIconTheme: IconThemeData(
        size: AppMetric.navIconSize,
        color: colorScheme.primary,
      ),
      unselectedIconTheme: IconThemeData(
        size: AppMetric.navIconSize,
        color: colorScheme.outline,
      ),
      selectedLabelStyle: TextStyle(
        fontSize: AppMetric.navLabelSize,
        color: colorScheme.primary,
        height: 1.3,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: AppMetric.navLabelSize,
        color: colorScheme.outline,
        height: 1.3,
      ),
      type: BottomNavigationBarType.fixed,
    );

    final result = theme.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: pageBg,
      // 页面底层的 Material 取 canvasColor，这里必须是页面灰，
      // 否则页面底色永远是白的（Card 已单独指定白色，不受影响）。
      canvasColor: pageBg,
      navigationBarTheme: navigationBarTheme,
      bottomNavigationBarTheme: bottomNavigationBarTheme,
    );

    return result;
  }
}
