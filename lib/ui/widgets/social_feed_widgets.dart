import 'package:flutter/material.dart';
import '../../core/constants/tmdb_endpoints.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_summary.dart';
import 'glass_widgets.dart';
import 'tmdb_image.dart';

/// Horizontal category tab bar ("Today", "Reviews", "Lists", "Journal").
class HomeCategoryTabBar extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const HomeCategoryTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onTabSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: isSelected
                    ? ReelPlayTheme.surfaceElevated
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
                border: isSelected
                    ? Border.all(color: Colors.white.withValues(alpha: 0.14))
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : ReelPlayTheme.textMuted,
                  fontSize: 15.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// "Friend's box" social showcase card displaying colorful rounded-square
/// poster cards backed by dynamic TMDB [movies].
class FriendsBoxSection extends StatelessWidget {
  final List<MovieSummary> movies;
  final ValueChanged<MovieSummary> onMovieTap;
  final VoidCallback onSeeAll;
  final VoidCallback? onMoreTap;

  const FriendsBoxSection({
    super.key,
    required this.movies,
    required this.onMovieTap,
    required this.onSeeAll,
    this.onMoreTap,
  });

  static const _frameGradients = [
    [Color(0xFF1D4ED8), Color(0xFF38BDF8)],
    [Color(0xFF4D7C0F), Color(0xFF84CC16)],
    [Color(0xFF9333EA), Color(0xFFE879F9)],
    [Color(0xFFC2410C), Color(0xFFFB923C)],
  ];

  static const _avatarColors = [
    Color(0xFF0F172A),
    Color(0xFF9D174D),
    Color(0xFF312E81),
    Color(0xFF7C2D12),
  ];

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    final items = movies.take(6).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF14141C),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: ReelPlayTheme.borderSubtle),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final movie = items[index];
                  final gradient =
                      _frameGradients[index % _frameGradients.length];
                  final avatarColor =
                      _avatarColors[index % _avatarColors.length];

                  return GestureDetector(
                    onTap: () => onMovieTap(movie),
                    child: Container(
                      width: 86,
                      padding: const EdgeInsets.fromLTRB(5, 5, 5, 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: gradient,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Positioned.fill(
                            bottom: 12,
                            child: Container(
                              decoration: BoxDecoration(
                                color: ReelPlayTheme.background,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: TmdbImage(
                                imageUrl: TmdbEndpoints.posterUrl(
                                  movie.posterPath,
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: avatarColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.person_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  "Friend's box",
                  style: TextStyle(
                    color: ReelPlayTheme.textSecondary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: onMoreTap ?? onSeeAll,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: 34,
                    height: 32,
                    decoration: BoxDecoration(
                      color: ReelPlayTheme.surfaceHighlight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.more_horiz_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onSeeAll,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: ReelPlayTheme.surfaceHighlight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'See all',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Gradient highlight card used for "Popular this week" (deep red) and
/// "Latest rating" (purple-to-red) backed by dynamic TMDB movie data.
class HighlightMovieCard extends StatelessWidget {
  final String label;
  final MovieSummary movie;
  final List<Color> gradientColors;
  final double? overrideRating;
  final VoidCallback onTap;

  const HighlightMovieCard({
    super.key,
    required this.label,
    required this.movie,
    required this.gradientColors,
    required this.onTap,
    this.overrideRating,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          child: Row(
            children: [
              TmdbImage(
                imageUrl: TmdbEndpoints.posterUrl(movie.posterPath),
                width: 78,
                height: 106,
                borderRadius: BorderRadius.circular(14),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      movie.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    RatingSpectrumBar(
                      voteAverage: movie.voteAverage,
                      overrideScore: overrideRating,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
