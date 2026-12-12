import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/font_utils.dart';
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
    final pageBg = isDark ? AppPalette.pageDark : AppPalette.pageLight;
    final cardBg = isDark ? AppPalette.cardDark : AppPalette.cardLight;
    final brandPink = isDark ? AppPalette.brandDark : AppPalette.brandLight;

    final fontWeight = Pref.appFontWeight;
    final fontFamily = FontUtils.fontFamily;

    final textTheme = AppTypography.textTheme(
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      globalWeight: fontWeight,
    );

    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        titleSpacing: 0,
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
      navigationBarTheme: NavigationBarThemeData(
        surfaceTintColor: isDark ? colorScheme.surfaceContainerHighest : null,
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: 20,
        actionTextColor: colorScheme.primary,
        closeIconColor: colorScheme.secondary,
        backgroundColor: colorScheme.secondaryContainer,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: fontWeight,
          color: colorScheme.onSecondaryContainer,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        surfaceTintColor: isDark ? colorScheme.surfaceContainerHighest : null,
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
        surfaceTintColor: isDark ? colorScheme.onSurfaceVariant : null,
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
          fontSize: 22,
          height: AppTypography.heightTitle,
          letterSpacing: AppTypography.tracking,
          fontWeight: fontWeight == FontWeight.w400
              ? FontWeight.w600
              : fontWeight,
          fontFamily: fontFamily,
          color: colorScheme.onSurface,
        ),
        backgroundColor: colorScheme.surface,
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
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
      listTileTheme: const ListTileThemeData(controlAffinity: .leading),
      filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(
          shadowColor: WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
        },
      ),
    );
    // ===== 官方中性灰阶（取自 bilibili 9.23.0 resources.arsc 的 Ga* 令牌）=====
    // Ga0  #F6F7F8 页面底   / night #101011
    // Ga1  #F1F2F3 卡片浮层 / night #0A0B0C
    // Ga2  #E3E5E7 分割线   / night #2F3134
    // Ga4  #AEB3B9 禁用文字 / night #5E6267
    // Ga5  #9499A0 三级文字 / night #757A81
    // Ga6  #797F87 次级文字 / night #8B9097
    // Ga7  #61666D 二级文字 / night #A2A7AE
    // Ga9  #2F3238 主文字   / night #D0D3D7
    // Ga10 #18191C 标题     / night #E7E9EB
    final designScheme = colorScheme.copyWith(
      primary: brandPink,
      onPrimary: Colors.white,
      primaryContainer: isDark
          ? const Color(0xFF3D1A26)
          : const Color(0xFFFFE6EF),
      onPrimaryContainer: isDark
          ? const Color(0xFFFFB7CD)
          : const Color(0xFFD4467A),
      secondary: brandPink,
      onSecondary: Colors.white,
      // 二级文字（官方 Ga7）
      outline: isDark ? const Color(0xFFA2A7AE) : const Color(0xFF61666D),
      // 三级文字（官方 Ga5）
      onSurfaceVariant: isDark
          ? const Color(0xFF757A81)
          : const Color(0xFF9499A0),
      // 分割线：加深，保证在浅灰底上可见
      outlineVariant: isDark
          ? AppPalette.lineDark
          : AppPalette.lineLight,
      // 主文字（官方 Ga10 / Ga9）
      onSurface: isDark ? const Color(0xFFE7E9EB) : const Color(0xFF18191C),
      // 全 App 有 20 多处把 onInverseSurface 当「浅色背景」用，
      // 而它在粉色种子方案下会带紫调，导致评论区/引用块发紫。
      // 这里统一改成中性灰：当背景是浅灰，当反色文字也足够亮。
      onInverseSurface: isDark ? AppPalette.nestedDark : AppPalette.nestedLight,
      // 反色容器保持深色，保证上面的文字对比度
      inverseSurface: isDark ? const Color(0xFFE7E9EB) : const Color(0xFF2B2E33),
      // surface 语义是「表面」= 卡片/导航栏/弹窗的底色，必须是白。
      // 页面底色走 scaffoldBackgroundColor，两者不能混用——
      // 之前把 surface 设成页面灰，导致卡片和导航栏一起变灰。
      surface: cardBg,
      surfaceContainerLowest: cardBg,
      // 嵌套区块 / 输入条底色（中性灰，不带色相）
      surfaceContainerHighest: isDark
          ? AppPalette.nestedDark
          : AppPalette.nestedLight,
      // 卡片本身用白底，与灰色页面形成层次
      surfaceContainer: cardBg,
      surfaceContainerHigh: cardBg,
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
          color: selected ? designScheme.primary : designScheme.outline,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: AppMetric.navLabelSize,
          height: 1.15,
          fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
          color: selected ? designScheme.primary : designScheme.outline,
        );
      }),
    );

    final bottomNavigationBarTheme = BottomNavigationBarThemeData(
      backgroundColor: cardBg,
      elevation: 0,
      selectedItemColor: designScheme.primary,
      unselectedItemColor: designScheme.outline,
      selectedIconTheme: IconThemeData(
        size: AppMetric.navIconSize,
        color: designScheme.primary,
      ),
      unselectedIconTheme: IconThemeData(
        size: AppMetric.navIconSize,
        color: designScheme.outline,
      ),
      selectedLabelStyle: TextStyle(
        fontSize: 10,
        color: designScheme.primary,
        height: 1.3,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: 10,
        color: designScheme.outline,
        height: 1.3,
      ),
      type: BottomNavigationBarType.fixed,
    );

    final result = theme.copyWith(
      colorScheme: designScheme,
      scaffoldBackgroundColor: pageBg,
      // 页面底层的 Material 取 canvasColor，这里必须是页面灰，
      // 否则页面底色永远是白的（Card 已单独指定白色，不受影响）。
      canvasColor: pageBg,
      navigationBarTheme: navigationBarTheme,
      bottomNavigationBarTheme: bottomNavigationBarTheme,
    );

    if (isDark && Pref.isPureBlackTheme) {
      return darkenTheme(result);
    }
    return result;
  }

  static ThemeData darkenTheme(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final color = colorScheme.surfaceContainerHighest.darken(0.7);
    return theme.copyWith(
      canvasColor: Colors.black,
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      cardTheme: theme.cardTheme.copyWith(
        color: colorScheme.surfaceContainer.darken(0.75),
      ),
      dialogTheme: theme.dialogTheme.copyWith(backgroundColor: color),
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        backgroundColor: color,
      ),
      bottomNavigationBarTheme: theme.bottomNavigationBarTheme.copyWith(
        backgroundColor: color,
      ),
      navigationBarTheme: theme.navigationBarTheme.copyWith(
        backgroundColor: color,
      ),
      navigationRailTheme: theme.navigationRailTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      popupMenuTheme: theme.popupMenuTheme.copyWith(color: color),
      colorScheme: colorScheme.copyWith(
        primary: colorScheme.primary.darken(0.1),
        onPrimary: colorScheme.onPrimary.darken(0.1),
        primaryContainer: colorScheme.primaryContainer.darken(0.1),
        onPrimaryContainer: colorScheme.onPrimaryContainer.darken(0.1),
        inversePrimary: colorScheme.inversePrimary.darken(0.1),
        secondary: colorScheme.secondary.darken(0.05),
        onSecondary: colorScheme.onSecondary.darken(0.05),
        secondaryContainer: colorScheme.secondaryContainer.darken(0.05),
        onSecondaryContainer: colorScheme.onSecondaryContainer.darken(0.05),
        error: colorScheme.error.darken(0.05),
        surface: Colors.black,
        onSurface: colorScheme.onSurface.darken(0.15),
        surfaceTint: colorScheme.surfaceTint.darken(),
        inverseSurface: colorScheme.inverseSurface.darken(),
        onInverseSurface: colorScheme.onInverseSurface.darken(),
        surfaceContainer: colorScheme.surfaceContainer.darken(),
        surfaceContainerHigh: colorScheme.surfaceContainerHigh.darken(),
        surfaceContainerHighest: colorScheme.surfaceContainerHighest.darken(
          0.4,
        ),
      ),
    );
  }
}
