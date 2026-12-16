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
    final scheme = colorScheme = readingPalette(
      colorScheme,
      pureBlack: black,
      neutral: neutral,
      strongText: Pref.strongText,
    );
    final pageBg = black
        ? Colors.black
        : !neutral
        ? scheme.surfaceContainerLow
        : isDark
        ? AppPalette.pageDark
        : AppPalette.pageLight;
    final cardBg = black ? scheme.surfaceContainer : scheme.surface;
    final dark = isDark || scheme.brightness == Brightness.dark;

    final fontWeight = Pref.appFontWeight;
    final fontFamily = FontUtils.fontFamily;
    final titleWeight = fontWeight == FontWeight.w400
        ? FontWeight.w600
        : fontWeight;
    final strongLabelWeight = fontWeight == FontWeight.w400
        ? FontWeight.w600
        : fontWeight;

    final textTheme = AppTypography.textTheme(
      colorScheme: scheme,
      fontFamily: fontFamily,
      globalWeight: fontWeight,
      relaxedReading: Pref.relaxedReading,
    );

    final disabledInk = scheme.onSurface.withValues(alpha: .38);
    final shadowColor = Colors.black.withValues(alpha: dark ? .45 : .14);
    final outlineSide = BorderSide(
      color: scheme.outlineVariant,
      width: AppMetric.cardBorderWidth,
    );
    final cardOutlineShape = RoundedRectangleBorder(
      borderRadius: Style.cardRadius,
      side: outlineSide,
    );
    final popupShape = RoundedRectangleBorder(
      borderRadius: Style.cardRadius,
      side: outlineSide,
    );
    final buttonTextStyle = textTheme.labelLarge?.copyWith(
      fontSize: 14,
      height: 1.3,
      fontWeight: strongLabelWeight,
      color: scheme.onPrimary,
    );
    final dialogTitleStyle = TextStyle(
      fontSize: 20,
      height: AppTypography.heightTitle,
      letterSpacing: AppTypography.tracking,
      fontWeight: fontWeight == FontWeight.w400 ? FontWeight.w600 : fontWeight,
      fontFamily: fontFamily,
      color: scheme.onSurface,
    );

    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      visualDensity: VisualDensity.standard,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        helperStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        iconColor: scheme.onSurfaceVariant,
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: const OutlineInputBorder(
          borderRadius: Style.fieldRadius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: Style.fieldRadius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Style.fieldRadius,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: Style.fieldRadius,
          borderSide: BorderSide(color: scheme.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: Style.fieldRadius,
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        disabledBorder: const OutlineInputBorder(
          borderRadius: Style.fieldRadius,
          borderSide: BorderSide.none,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: textTheme.titleSmall?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: textTheme.titleSmall?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: scheme.outlineVariant,
        dividerHeight: AppMetric.cardBorderWidth,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(width: 3, color: scheme.primary),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
        ),
        splashBorderRadius: Style.pillRadius,
        overlayColor: WidgetStatePropertyAll(
          scheme.primary.withValues(alpha: .06),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        focusElevation: 3,
        hoverElevation: 4,
        highlightElevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        extendedTextStyle: textTheme.labelLarge?.copyWith(
          fontWeight: strongLabelWeight,
          letterSpacing: 0,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primaryContainer,
        disabledColor: scheme.surfaceContainerLowest,
        checkmarkColor: scheme.onPrimaryContainer,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        pressElevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        side: BorderSide.none,
        labelStyle: textTheme.labelMedium?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          fontSize: 13,
          color: scheme.onSurfaceVariant,
        ),
        iconTheme: IconThemeData(size: 16, color: scheme.onSurfaceVariant),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return scheme.surfaceContainerLowest;
            }
            return states.contains(WidgetState.selected)
                ? scheme.primaryContainer
                : scheme.surfaceContainerLow;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return disabledInk;
            return states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurface;
          }),
          overlayColor: WidgetStatePropertyAll(
            scheme.primary.withValues(alpha: .06),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant, width: .8),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: Style.mdRadius),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          iconSize: const WidgetStatePropertyAll(18),
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        titleSpacing: 12,
        toolbarHeight: 56,
        surfaceTintColor: Colors.transparent,
        backgroundColor: pageBg,
        foregroundColor: scheme.onSurface,
        iconTheme: IconThemeData(size: 24, color: scheme.onSurface),
        actionsIconTheme: IconThemeData(size: 24, color: scheme.onSurface),
        centerTitle: false,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontSize: AppTypography.sizeTitle,
          height: AppTypography.heightTitle,
          letterSpacing: AppTypography.tracking,
          fontWeight: titleWeight,
          fontFamily: fontFamily,
          color: scheme.onSurface,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: AppMetric.cardBorderWidth,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: Style.mdRadius),
        elevation: 4,
        insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        actionTextColor: scheme.inversePrimary,
        closeIconColor: scheme.onInverseSurface,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          height: 1.4,
          fontWeight: fontWeight,
          color: scheme.onInverseSurface,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: 6,
        shadowColor: shadowColor,
        surfaceTintColor: Colors.transparent,
        textStyle: textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.35),
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        iconSize: 20,
        iconColor: scheme.onSurfaceVariant,
        menuPadding: const EdgeInsets.symmetric(vertical: 6),
        color: cardBg,
        shape: popupShape,
      ),
      menuBarTheme: MenuBarThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(cardBg),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(4),
          shadowColor: WidgetStatePropertyAll(shadowColor),
          shape: WidgetStatePropertyAll(popupShape),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: 6),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
        // 显式给卡片底色与描边，避免卡片回落到 surface 后与页面同色。
        color: cardBg,
        shape: cardOutlineShape,
        clipBehavior: Clip.none,
        surfaceTintColor: Colors.transparent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.outlineVariant.withValues(alpha: .7),
        refreshBackgroundColor: dark
            ? scheme.onInverseSurface
            : scheme.surfaceContainerLow,
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: dialogTitleStyle,
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: shadowColor,
        iconColor: scheme.primary,
        barrierColor: Colors.black.withValues(alpha: dark ? .62 : .42),
        shape: RoundedRectangleBorder(
          borderRadius: Style.dialogRadius,
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: .8),
            width: AppMetric.cardBorderWidth,
          ),
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          fontSize: 15,
          height: 1.5,
          color: scheme.onSurfaceVariant,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(12, 0, 16, 12),
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        clipBehavior: Clip.antiAlias,
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardBg,
        modalBackgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        shadowColor: shadowColor,
        elevation: 0,
        modalElevation: 6,
        shape: const RoundedRectangleBorder(
          borderRadius: Style.bottomSheetRadius,
        ),
        clipBehavior: Clip.antiAlias,
      ),
      // ignore: deprecated_member_use
      sliderTheme: SliderThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        trackHeight: 4,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        secondaryActiveTrackColor: scheme.primary.withValues(alpha: .4),
        disabledActiveTrackColor: scheme.onSurface.withValues(alpha: .24),
        disabledInactiveTrackColor: scheme.onSurface.withValues(alpha: .12),
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: .12),
        valueIndicatorColor: scheme.primary,
        valueIndicatorTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          color: scheme.onPrimary,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        textStyle: TextStyle(
          fontSize: 12.5,
          height: AppTypography.heightCaption,
          letterSpacing: AppTypography.tracking,
          color: Colors.white,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w500,
        ),
        decoration: BoxDecoration(
          color: const Color(0xF21D212B),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        selectionHandleColor: scheme.primary,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: .22),
        selectionHandleColor: scheme.primary,
      ),
      switchTheme: SwitchThemeData(
        padding: EdgeInsets.zero,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabledInk;
          return states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return scheme.onSurface.withValues(alpha: .08);
          }
          return states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return scheme.onSurface.withValues(alpha: .12);
          }
          return states.contains(WidgetState.selected)
              ? Colors.transparent
              : scheme.outlineVariant;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll(1.2),
        overlayColor: WidgetStatePropertyAll(
          scheme.primary.withValues(alpha: .08),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const RoundedRectangleBorder(borderRadius: Style.borderRadius6),
        side: BorderSide(color: scheme.outline, width: 1.6),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return states.contains(WidgetState.selected)
                ? scheme.onSurface.withValues(alpha: .24)
                : Colors.transparent;
          }
          return states.contains(WidgetState.selected)
              ? scheme.primary
              : Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(scheme.onPrimary),
        overlayColor: WidgetStatePropertyAll(
          scheme.primary.withValues(alpha: .08),
        ),
      ),
      radioTheme: RadioThemeData(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabledInk;
          return states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant;
        }),
        overlayColor: WidgetStatePropertyAll(
          scheme.primary.withValues(alpha: .08),
        ),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
      ),
      listTileTheme: ListTileThemeData(
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minLeadingWidth: 24,
        horizontalTitleGap: 12,
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        titleTextStyle: textTheme.titleSmall?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
        ),
        subtitleTextStyle: textTheme.bodySmall?.copyWith(
          fontSize: 13,
          color: scheme.onSurfaceVariant,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return scheme.onSurface.withValues(alpha: .12);
            }
            return scheme.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return disabledInk;
            return scheme.onPrimary;
          }),
          overlayColor: WidgetStatePropertyAll(
            scheme.onPrimary.withValues(alpha: .10),
          ),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(0),
          iconSize: const WidgetStatePropertyAll(18),
          minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: Style.buttonRadius),
          ),
          textStyle: WidgetStatePropertyAll(buttonTextStyle),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? disabledInk
                : scheme.primary,
          ),
          overlayColor: WidgetStatePropertyAll(
            scheme.primary.withValues(alpha: .08),
          ),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(0),
          iconSize: const WidgetStatePropertyAll(18),
          minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: Style.buttonRadius),
          ),
          textStyle: WidgetStatePropertyAll(buttonTextStyle),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return disabledInk;
            return scheme.primary;
          }),
          overlayColor: WidgetStatePropertyAll(
            scheme.primary.withValues(alpha: .08),
          ),
          side: WidgetStateProperty.resolveWith((states) {
            return BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? scheme.outlineVariant.withValues(alpha: .5)
                  : scheme.outlineVariant,
              width: 1,
            );
          }),
          iconSize: const WidgetStatePropertyAll(18),
          minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: Style.buttonRadius),
          ),
          textStyle: WidgetStatePropertyAll(
            buttonTextStyle?.copyWith(color: null),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return disabledInk;
            return scheme.primary;
          }),
          overlayColor: WidgetStatePropertyAll(
            scheme.primary.withValues(alpha: .08),
          ),
          iconSize: const WidgetStatePropertyAll(18),
          minimumSize: const WidgetStatePropertyAll(Size(48, 36)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: Style.mdRadius),
          ),
          textStyle: WidgetStatePropertyAll(
            buttonTextStyle?.copyWith(fontSize: 14),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return disabledInk;
            return scheme.onSurface;
          }),
          overlayColor: WidgetStatePropertyAll(
            scheme.primary.withValues(alpha: .08),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: Style.mdRadius),
          ),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.dragged) ? 6 : 4,
        ),
        radius: const Radius.circular(8),
        crossAxisMargin: 2,
        mainAxisMargin: 2,
        interactive: true,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          final alpha = states.contains(WidgetState.dragged)
              ? .75
              : states.contains(WidgetState.hovered)
              ? .55
              : .35;
          return scheme.onSurfaceVariant.withValues(alpha: alpha);
        }),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: ZoomPageTransitionsBuilder()},
      ),
    );
    final navigationBarTheme = NavigationBarThemeData(
      height: AppMetric.navBarHeight,
      backgroundColor: cardBg,
      indicatorColor: scheme.primaryContainer,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: AppMetric.navIconSize,
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: AppMetric.navLabelSize,
          height: 1.15,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? scheme.primary : scheme.onSurfaceVariant,
        );
      }),
    );

    final bottomNavigationBarTheme = BottomNavigationBarThemeData(
      backgroundColor: cardBg,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: scheme.primary,
      unselectedItemColor: scheme.onSurfaceVariant,
      selectedIconTheme: IconThemeData(
        size: AppMetric.navIconSize,
        color: scheme.primary,
      ),
      unselectedIconTheme: IconThemeData(
        size: AppMetric.navIconSize,
        color: scheme.onSurfaceVariant,
      ),
      selectedLabelStyle: TextStyle(
        fontSize: AppMetric.navLabelSize,
        fontWeight: FontWeight.w600,
        color: scheme.primary,
        height: 1.3,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: AppMetric.navLabelSize,
        fontWeight: FontWeight.w500,
        color: scheme.onSurfaceVariant,
        height: 1.3,
      ),
    );

    final navigationRailTheme = NavigationRailThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      useIndicator: true,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      minWidth: 64,
      selectedIconTheme: IconThemeData(
        size: 24,
        color: scheme.onPrimaryContainer,
      ),
      unselectedIconTheme: IconThemeData(
        size: 24,
        color: scheme.onSurfaceVariant,
      ),
      selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: scheme.primary,
      ),
      unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        fontSize: 12,
        color: scheme.onSurfaceVariant,
      ),
    );

    final navigationDrawerTheme = NavigationDrawerThemeData(
      backgroundColor: cardBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      tileHeight: 52,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 24,
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        );
      }),
    );

    return theme.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: pageBg,
      // 页面底层的 Material 取 canvasColor，这里必须是页面底色，
      // 否则页面底色永远是白的（Card 已单独指定表面色，不受影响）。
      canvasColor: pageBg,
      cardColor: cardBg,
      navigationBarTheme: navigationBarTheme,
      bottomNavigationBarTheme: bottomNavigationBarTheme,
      navigationRailTheme: navigationRailTheme,
      navigationDrawerTheme: navigationDrawerTheme,
    );
  }
}
