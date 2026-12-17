import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/models/common/image_type.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class NetworkImgLayer extends StatelessWidget {
  const NetworkImgLayer({
    super.key,
    required this.src,
    required this.width,
    required this.height,
    this.type = .def,
    this.fadeOutDuration = Duration.zero,
    this.fadeInDuration = Duration.zero,
    this.quality = 1,
    this.borderRadius = Style.mdRadius,
    this.getPlaceHolder,
    this.fit = .cover,
    this.alignment = .center,
    this.cacheWidth,
    this.animate = true,
  });

  final String? src;
  final double width;
  final double height;
  final ImageType type;
  final Duration fadeOutDuration;
  final Duration fadeInDuration;
  final int quality;
  final BorderRadius borderRadius;
  final ValueGetter<Widget>? getPlaceHolder;
  final BoxFit fit;
  final Alignment alignment;
  final bool? cacheWidth;
  final bool animate;

  static Color? reduceLuxColor = Pref.reduceLuxColor;
  static bool reduce = false;

  @override
  Widget build(BuildContext context) {
    final isEmote = type == ImageType.emote;
    final isAvatar = type == ImageType.avatar;
    if (src?.isNotEmpty == true) {
      Widget child = _buildImage(context, isEmote: isEmote, isAvatar: isAvatar);
      if (isEmote) {
        return child;
      } else if (isAvatar) {
        return ClipOval(child: child);
      } else if (borderRadius == BorderRadius.zero) {
        return child;
      } else {
        return ClipRRect(borderRadius: borderRadius, child: child);
      }
    } else {
      return getPlaceHolder?.call() ??
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar);
    }
  }

  Widget _buildImage(
    BuildContext context, {
    required bool isEmote,
    required bool isAvatar,
  }) {
    int? memCacheWidth, memCacheHeight;
    if (cacheWidth ?? width <= height) {
      memCacheWidth = width.cacheSize(context);
    } else {
      memCacheHeight = height.cacheSize(context);
    }
    final url = ImageUtils.thumbnailUrl(src, quality);
    final fadeOut = animate ? fadeOutDuration : Duration.zero;
    final fadeIn = animate ? fadeInDuration : Duration.zero;
    if (fadeOut == Duration.zero && fadeIn == Duration.zero) {
      // Avoid CachedNetworkImage's FadeTransition stack when no fade is
      // requested: each FadeTransition adds an OpacityLayer and turns the
      // enclosing ClipRRect/ClipPath into composited clips, which makes long
      // scrolling feeds much heavier on the raster thread.
      return Image(
        image: ResizeImage.resizeIfNeeded(
          memCacheWidth,
          memCacheHeight,
          CachedNetworkImageProvider(url),
        ),
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        filterQuality: FilterQuality.low,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            return child;
          }
          return getPlaceHolder?.call() ??
              _placeholder(context, isEmote: isEmote, isAvatar: isAvatar);
        },
        errorBuilder: (_, _, _) =>
            _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
        colorBlendMode: reduce ? BlendMode.modulate : null,
        color: reduce ? reduceLuxColor : null,
      );
    }
    return CachedNetworkImage(
      gaplessPlayback: true,
      imageUrl: url,
      width: width,
      height: height,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      fit: fit,
      alignment: alignment,
      fadeOutDuration: fadeOut,
      fadeInDuration: fadeIn,
      filterQuality: FilterQuality.low,
      placeholder: (_, _) =>
          getPlaceHolder?.call() ??
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
      errorBuilder: (_, _, _) =>
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
      colorBlendMode: reduce ? BlendMode.modulate : null,
      color: reduce ? reduceLuxColor : null,
    );
  }

  Widget _placeholder(
    BuildContext context, {
    required bool isEmote,
    required bool isAvatar,
  }) {
    final colorScheme = ColorScheme.of(context);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: isAvatar ? BoxShape.circle : BoxShape.rectangle,
        color: colorScheme.surfaceContainerHighest,
        borderRadius: isEmote || isAvatar ? null : borderRadius,
      ),
      child: isAvatar
          ? Center(
              child: Icon(
                AppIcons.mineActive,
                size: width * .58,
                color: colorScheme.onSurfaceVariant,
              ),
            )
          : null,
    );
  }
}
