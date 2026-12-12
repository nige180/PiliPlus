import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// 官方 B 站图标（矢量路径）。
///
/// 路径数据取自 bilibili 官方网页播放页的真实 <path d="...">，
/// 用 Flutter 内置的 Path.parse 直接绘制，不依赖图标字体或 SVG 解析库，
/// 避免「字体缺字形显示成字母 B」「SVG 解析失败画不出来」这类问题。
abstract final class BiliPath {
  /// like（viewBox 36x36）
  static const String like = 'M9.77234 30.8573V11.7471H7.54573C5.50932 11.7471 3.85742 13.3931 3.85742 15.425V27.1794C3.85742 29.2112 5.50932 30.8573 7.54573 30.8573H9.77234ZM11.9902 30.8573V11.7054C14.9897 10.627 16.6942 7.8853 17.1055 3.33591C17.2666 1.55463 18.9633 0.814421 20.5803 1.59505C22.1847 2.36964 23.243 4.32583 23.243 6.93947C23.243 8.50265 23.0478 10.1054 22.6582 11.7471H29.7324C31.7739 11.7471 33.4289 13.402 33.4289 15.4435C33.4289 15.7416 33.3928 16.0386 33.3215 16.328L30.9883 25.7957C30.2558 28.7683 27.5894 30.8573 24.528 30.8573H11.9911H11.9902Z';
  /// coin（viewBox 28x28）
  static const String coin = 'M14.045 25.5454C7.69377 25.5454 2.54504 20.3967 2.54504 14.0454C2.54504 7.69413 7.69377 2.54541 14.045 2.54541C20.3963 2.54541 25.545 7.69413 25.545 14.0454C25.545 17.0954 24.3334 20.0205 22.1768 22.1771C20.0201 24.3338 17.095 25.5454 14.045 25.5454ZM9.66202 6.81624H18.2761C18.825 6.81624 19.27 7.22183 19.27 7.72216C19.27 8.22248 18.825 8.62807 18.2761 8.62807H14.95V10.2903C17.989 10.4444 20.3766 12.9487 20.3855 15.9916V17.1995C20.3854 17.6997 19.9799 18.1052 19.4796 18.1052C18.9793 18.1052 18.5738 17.6997 18.5737 17.1995V15.9916C18.5667 13.9478 16.9882 12.2535 14.95 12.1022V20.5574C14.95 21.0577 14.5444 21.4633 14.0441 21.4633C13.5437 21.4633 13.1382 21.0577 13.1382 20.5574V12.1022C11.1 12.2535 9.52148 13.9478 9.51448 15.9916V17.1995C9.5144 17.6997 9.10883 18.1052 8.60856 18.1052C8.1083 18.1052 7.70273 17.6997 7.70265 17.1995V15.9916C7.71158 12.9487 10.0992 10.4444 13.1382 10.2903V8.62807H9.66202C9.11309 8.62807 8.66809 8.22248 8.66809 7.72216C8.66809 7.22183 9.11309 6.81624 9.66202 6.81624Z';
  /// fav（viewBox 28x28）
  static const String fav = 'M19.8071 9.26152C18.7438 9.09915 17.7624 8.36846 17.3534 7.39421L15.4723 3.4972C14.8998 2.1982 13.1004 2.1982 12.4461 3.4972L10.6468 7.39421C10.1561 8.36846 9.25639 9.09915 8.19315 9.26152L3.94016 9.91102C2.63155 10.0734 2.05904 11.6972 3.04049 12.6714L6.23023 15.9189C6.96632 16.6496 7.29348 17.705 7.1299 18.7605L6.39381 23.307C6.14844 24.6872 7.62063 25.6614 8.84745 25.0119L12.4461 23.0634C13.4276 22.4951 14.6544 22.4951 15.6359 23.0634L19.2345 25.0119C20.4614 25.6614 21.8518 24.6872 21.6882 23.307L20.8703 18.7605C20.7051 17.705 21.0339 16.6496 21.77 15.9189L24.9597 12.6714C25.9412 11.6972 25.3687 10.0734 24.06 9.91102L19.8071 9.26152Z';
  /// share（viewBox 28x28）
  static const String share = 'M12.6058 10.3326V5.44359C12.6058 4.64632 13.2718 4 14.0934 4C14.4423 4 14.78 4.11895 15.0476 4.33606L25.3847 12.7221C26.112 13.3121 26.2087 14.3626 25.6007 15.0684C25.5352 15.1443 25.463 15.2144 25.3847 15.2779L15.0476 23.6639C14.4173 24.1753 13.4791 24.094 12.9521 23.4823C12.7283 23.2226 12.6058 22.8949 12.6058 22.5564V18.053C7.59502 18.053 5.37116 19.9116 2.57197 23.5251C2.47607 23.6489 2.00031 23.7769 2.00031 23.2122C2.00031 16.2165 3.90102 10.3326 12.6058 10.3326Z';
  /// more（viewBox 24x24）
  static const String more = 'M13.7484 5.49841C13.7484 6.46404 12.9656 7.24683 11.9999 7.24683C11.0343 7.24683 10.2515 6.46404 10.2515 5.49841C10.2515 4.53279 11.0343 3.75 11.9999 3.75C12.9656 3.75 13.7484 4.53279 13.7484 5.49841ZM13.7484 18.4985C13.7484 19.4641 12.9656 20.2469 11.9999 20.2469C11.0343 20.2469 10.2515 19.4641 10.2515 18.4985C10.2515 17.5328 11.0343 16.75 11.9999 16.75C12.9656 16.75 13.7484 17.5328 13.7484 18.4985ZM11.9999 13.7485C12.9656 13.7485 13.7484 12.9656 13.7484 12C13.7484 11.0343 12.9656 10.2515 11.9999 10.2515C11.0343 10.2515 10.2515 11.0343 10.2515 12C10.2515 12.9656 11.0343 13.7485 11.9999 13.7485Z';
}

/// 各图标原始 viewBox 边长，绘制时据此等比缩放。
abstract final class BiliViewBox {
  static const double like = 36.0;
  static const double coin = 28.0;
  static const double fav = 28.0;
  static const double share = 28.0;
  static const double more = 24.0;
}

/// 官方图标绘制组件。按 viewBox 等比缩放并居中，支持着色与垂直翻转。
class BiliIcon extends StatelessWidget {
  const BiliIcon(
    this.path, {
    super.key,
    required this.viewBox,
    this.size = 24,
    this.color,
    this.flipY = false,
    this.semanticLabel,
  });

  final String path;
  final double viewBox;
  final double size;
  final Color? color;
  final bool flipY;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolved = color ??
        IconTheme.of(context).color ??
        ColorScheme.of(context).onSurface;
    return Semantics(
      label: semanticLabel,
      child: CustomPaint(
        size: Size.square(size),
        painter: _BiliIconPainter(
          path: path,
          viewBox: viewBox,
          color: resolved,
          flipY: flipY,
        ),
      ),
    );
  }
}

class _BiliIconPainter extends CustomPainter {
  _BiliIconPainter({
    required this.path,
    required this.viewBox,
    required this.color,
    required this.flipY,
  });

  final String path;
  final double viewBox;
  final Color color;
  final bool flipY;

  static final Map<String, ui.Path> _cache = <String, ui.Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / viewBox;
    final dx = (size.width - viewBox * scale) / 2;
    final dy = (size.height - viewBox * scale) / 2;
    final p = _cache.putIfAbsent(path, () => parseSvgPath(path));

    canvas.save();
    canvas.translate(dx, dy);
    if (flipY) {
      canvas.translate(0, viewBox * scale);
      canvas.scale(1, -1);
    }
    canvas.scale(scale);
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..isAntiAlias = true
        ..style = PaintingStyle.fill,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BiliIconPainter old) =>
      old.path != path ||
      old.viewBox != viewBox ||
      old.color != color ||
      old.flipY != flipY;
}

/// 极简 SVG path 解析器。
///
/// 只支持 M/L/H/V/C/Z（含相对指令），这正是官方这五个图标用到的全部指令。
/// 之所以不用 `ui.Path.parse`：当前 Flutter 版本没有该方法；
/// 之所以不引入第三方 SVG 库：避免依赖解析失败导致图标画不出来。
ui.Path parseSvgPath(String d) {
  final path = ui.Path()
    // 官方这几条路径都用 fill-rule="evenodd"：
    // 投币图标里「币」字的镂空、点赞图标的内部负形都靠它挖出来。
    // Flutter 默认是 nonZero，不显式设置会把负形填实，看起来就是个实心块。
    ..fillType = ui.PathFillType.evenOdd;
  final tokenRe = RegExp(r'[MmLlHhVvCcZz]|-?\d*\.?\d+(?:[eE][-+]?\d+)?');
  final tokens = <String>[];
  for (final m in tokenRe.allMatches(d)) {
    tokens.add(m.group(0)!);
  }

  double cx = 0, cy = 0, sx = 0, sy = 0;
  var i = 0;
  String cmd = '';

  bool isNum(String t) => double.tryParse(t) != null;
  double num() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    if (!isNum(tokens[i])) {
      cmd = tokens[i];
      i++;
    }
    if (i >= tokens.length) break;
    final isRel = cmd == cmd.toLowerCase();

    if (cmd.toUpperCase() == 'M') {
      final x = num(), y = num();
      cx = isRel ? cx + x : x;
      cy = isRel ? cy + y : y;
      path.moveTo(cx, cy);
      sx = cx;
      sy = cy;
      // M 后续的无指令坐标按 L 处理（SVG 规范）
      cmd = isRel ? 'l' : 'L';
    } else if (cmd.toUpperCase() == 'L') {
      final x = num(), y = num();
      cx = isRel ? cx + x : x;
      cy = isRel ? cy + y : y;
      path.lineTo(cx, cy);
    } else if (cmd.toUpperCase() == 'H') {
      final x = num();
      cx = isRel ? cx + x : x;
      path.lineTo(cx, cy);
    } else if (cmd.toUpperCase() == 'V') {
      final y = num();
      cy = isRel ? cy + y : y;
      path.lineTo(cx, cy);
    } else if (cmd.toUpperCase() == 'C') {
      final x1 = isRel ? cx + num() : num();
      final y1 = isRel ? cy + num() : num();
      final x2 = isRel ? cx + num() : num();
      final y2 = isRel ? cy + num() : num();
      final x = isRel ? cx + num() : num();
      final y = isRel ? cy + num() : num();
      path.cubicTo(x1, y1, x2, y2, x, y);
      cx = x;
      cy = y;
    } else if (cmd.toUpperCase() == 'Z') {
      path.close();
      cx = sx;
      cy = sy;
    } else {
      // 不认识的指令，跳过当前 token 防止死循环
      i++;
    }
  }
  return path;
}
