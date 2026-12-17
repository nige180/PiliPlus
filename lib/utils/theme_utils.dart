import 'package:PiliPlus/common/app_icons.dart';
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
    // 默认列表页采用官方 Ga1 浅灰底衬托纯白卡片；视频详情/评论/文章/
    // 动态详情等阅读页会显式使用 Style.contentColor（白/中性墨）。
    final pageBg = black
        ? AppOverlayPalette.black
        : isDark
        ? (neutral ? AppPalette.pageDark : scheme.surfaceContainerLow)
        : neutral
        ? AppPalette.pageLight
        : scheme.surfaceContainerLow;
    final cardBg = scheme.surface;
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
    final shadowColor = AppOverlayPalette.black.withValues(alpha: dark ? .45 : .14);
    final outlineSide = BorderSide(
      color: scheme.outlineVariant,
      width: AppMetric.cardBorderWidth,
    );
    final cardOutlineShape = RoundedRectangleBorder(
      borderRadius: Style.cardRadius,
      side: BorderSide(
        color: Style.cardBorderColor(scheme),
        width: AppMetric.cardBorderWidth,
      ),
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

    final menuStyle = MenuStyle(
      backgroundColor: WidgetStatePropertyAll(cardBg),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(4),
      shadowColor: WidgetStatePropertyAll(shadowColor),
      shape: WidgetStatePropertyAll(popupShape),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 6)),
    );
    final pickerButtonStyle = TextButton.styleFrom(
      foregroundColor: scheme.primary,
      textStyle: textTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: strongLabelWeight,
      ),
      shape: const RoundedRectangleBorder(borderRadius: Style.mdRadius),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    );

    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      // 全局默认图标统一 22dp、中性描边色；AppBar/导航等仍可显式覆盖。
      iconTheme: IconThemeData(size: 22, color: scheme.onSurfaceVariant),
      visualDensity: VisualDensity.standard,
      dividerColor: scheme.outlineVariant,
      disabledColor: disabledInk,
      hintColor: scheme.onSurfaceVariant,
      focusColor: scheme.primary.withValues(alpha: .12),
      hoverColor: scheme.primary.withValues(alpha: .05),
      highlightColor: scheme.primary.withValues(alpha: .06),
      splashColor: scheme.primary.withValues(alpha: .08),
      secondaryHeaderColor: scheme.primaryContainer,
      shadowColor: shadowColor,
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
        // B 站风格：选中文字为正文黑加粗，只有底部短指示条用品牌粉。
        labelColor: scheme.onSurface,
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
          borderSide: BorderSide(
            width: 3,
            color: scheme.primary,
          ),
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
        // 顶栏统一使用卡片白（夜间卡片墨色），与 Ga1 列表底色形成层级。
        backgroundColor: cardBg,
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
      menuBarTheme: MenuBarThemeData(style: menuStyle),
      menuTheme: MenuThemeData(
        style: menuStyle,
        submenuIcon: WidgetStatePropertyAll(
          Icon(
            AppIcons.chevron,
            size: 20,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(scheme.onSurface),
          overlayColor: WidgetStatePropertyAll(
            scheme.primary.withValues(alpha: .06),
          ),
          textStyle: WidgetStatePropertyAll(
            textTheme.bodyMedium?.copyWith(fontSize: 14.5, height: 1.2),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(48, 40)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: Style.mdRadius),
          ),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: textTheme.bodyMedium?.copyWith(fontSize: 14.5),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: scheme.surfaceContainerHigh,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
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
        ),
        menuStyle: menuStyle,
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? scheme.surfaceContainerHigh
              : scheme.surfaceContainerHigh.withValues(alpha: .86),
        ),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        overlayColor: WidgetStatePropertyAll(
          scheme.primary.withValues(alpha: .06),
        ),
        side: const WidgetStatePropertyAll(BorderSide.none),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: Style.pillRadius),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 16),
        ),
        textStyle: WidgetStatePropertyAll(
          textTheme.bodyMedium?.copyWith(fontSize: 15, color: scheme.onSurface),
        ),
        hintStyle: WidgetStatePropertyAll(
          textTheme.bodyMedium?.copyWith(
            fontSize: 15,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      searchViewTheme: SearchViewThemeData(
        backgroundColor: cardBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        side: BorderSide.none,
        shape: const RoundedRectangleBorder(borderRadius: Style.sheetRadius),
        headerHeight: 56,
        headerTextStyle: textTheme.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: strongLabelWeight,
          color: scheme.onSurface,
        ),
        headerHintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: cardBg,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.error,
        textColor: scheme.onError,
        smallSize: 8,
        largeSize: 18,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        textStyle: textTheme.labelSmall?.copyWith(
          fontSize: 10,
          height: 1.1,
          fontWeight: FontWeight.w700,
          color: scheme.onError,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
        // 卡片纯白/夜间抬升墨色，配合 Ga1 页面底色形成清晰层级。
        color: cardBg,
        shape: cardOutlineShape,
        clipBehavior: Clip.none,
        surfaceTintColor: Colors.transparent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHigh,
        circularTrackColor: scheme.outlineVariant.withValues(alpha: .7),
        refreshBackgroundColor: cardBg,
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: dialogTitleStyle,
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: shadowColor,
        iconColor: scheme.primary,
        barrierColor: AppOverlayPalette.black.withValues(alpha: dark ? .62 : .42),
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
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        clipBehavior: Clip.antiAlias,
        constraints: const BoxConstraints(minWidth: 240, maxWidth: 420),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: shadowColor,
        shape: RoundedRectangleBorder(
          borderRadius: Style.sheetRadius,
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: .8),
            width: AppMetric.cardBorderWidth,
          ),
        ),
        headerBackgroundColor: scheme.primaryContainer,
        headerForegroundColor: scheme.onPrimaryContainer,
        weekdayStyle: textTheme.labelMedium?.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: scheme.onSurfaceVariant,
        ),
        dayStyle: textTheme.bodyMedium?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        dayShape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        todayBorder: BorderSide(color: scheme.primary, width: 1.2),
        dividerColor: scheme.outlineVariant,
        subHeaderForegroundColor: scheme.onSurfaceVariant,
        cancelButtonStyle: pickerButtonStyle,
        confirmButtonStyle: pickerButtonStyle,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: cardBg,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: Style.sheetRadius,
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: .8),
            width: AppMetric.cardBorderWidth,
          ),
        ),
        hourMinuteColor: scheme.surfaceContainerHigh,
        hourMinuteTextColor: scheme.onSurface,
        hourMinuteShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        dialBackgroundColor: scheme.surfaceContainerHighest,
        dialHandColor: scheme.primary,
        dialTextColor: scheme.onPrimary,
        dayPeriodColor: scheme.surfaceContainerHigh,
        dayPeriodTextColor: scheme.onSurfaceVariant,
        dayPeriodShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        entryModeIconColor: scheme.onSurfaceVariant,
        helpTextStyle: textTheme.labelLarge?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: scheme.onSurfaceVariant,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        cancelButtonStyle: pickerButtonStyle,
        confirmButtonStyle: pickerButtonStyle,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: pageBg,
        surfaceTintColor: Colors.transparent,
        shadowColor: shadowColor,
        elevation: 0,
        scrimColor: AppOverlayPalette.black.withValues(alpha: dark ? .55 : .32),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(
            right: Radius.circular(AppMetric.sheetRadius),
          ),
        ),
        endShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(
            left: Radius.circular(AppMetric.sheetRadius),
          ),
        ),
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
          color: AppOverlayPalette.white,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w500,
        ),
        decoration: const BoxDecoration(
          color: Color(0xF21D212B),
          borderRadius: BorderRadius.all(Radius.circular(8)),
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
      expansionTileTheme: ExpansionTileThemeData(
        shape: const RoundedRectangleBorder(borderRadius: Style.mdRadius),
        collapsedShape: const RoundedRectangleBorder(
          borderRadius: Style.mdRadius,
        ),
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        iconColor: scheme.primary,
        collapsedIconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        collapsedTextColor: scheme.onSurface,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.only(bottom: 4),
        expandedAlignment: Alignment.centerLeft,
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
          iconSize: const WidgetStatePropertyAll(22),
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          padding: const WidgetStatePropertyAll(EdgeInsets.all(10)),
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
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        },
      ),
    );
    final navigationBarTheme = NavigationBarThemeData(
      height: AppMetric.navBarHeight,
      backgroundColor: cardBg,
      indicatorColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: AppMetric.navIconSize,
          color: selected ? scheme.primary : scheme.onSurfaceVariant,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 10.5,
          height: 1.1,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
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
