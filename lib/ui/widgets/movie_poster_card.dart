import 'package:flutter/material.dart';
import '../../core/constants/tmdb_endpoints.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_summary.dart';
import 'tmdb_image.dart';

class MoviePosterCard extends StatelessWidget {
  final MovieSummary movie;
  final VoidCallback onTap;
  final double width;
  final double height;

  const MoviePosterCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.width = 136,
    this.height = 204,
  });

  @override
  Widget build(BuildContext context) {
    final posterUrl = TmdbEndpoints.posterUrl(movie.posterPath);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  width: width,
                  height: height,
                  decoration: BoxDecoration(
                    color: ReelPlayTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: ReelPlayTheme.borderSubtle),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: TmdbImage(
                    imageUrl: posterUrl,
                    width: width,
                    height: height,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: ReelPlayTheme.background.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: ReelPlayTheme.accentGold,
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          movie.voteAverage.toStringAsFixed(1),
                          style: const TextStyle(
                            color: ReelPlayTheme.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              movie.releaseYear,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
