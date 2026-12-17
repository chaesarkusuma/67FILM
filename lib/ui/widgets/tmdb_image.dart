import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/theme/reelplay_theme.dart';

class TmdbImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const TmdbImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final child = imageUrl.isEmpty
        ? _placeholder(Icons.movie_outlined)
        : CachedNetworkImage(
            imageUrl: imageUrl,
            width: width,
            height: height,
            fit: fit,
            placeholder: (context, url) => Container(
              width: width,
              height: height,
              color: ReelPlayTheme.surfaceElevated,
            ),
            errorWidget: (context, url, error) =>
                _placeholder(Icons.broken_image_outlined),
          );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _placeholder(IconData icon) {
    return Container(
      width: width,
      height: height,
      color: ReelPlayTheme.surfaceElevated,
      alignment: Alignment.center,
      child: Icon(icon, color: ReelPlayTheme.textMuted, size: 32),
    );
  }
}
