import 'package:flutter/material.dart';
import '../../core/constants/tmdb_endpoints.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_summary.dart';
import '../state/social_ui_scope.dart';
import 'glass_widgets.dart';
import 'tmdb_image.dart';

class HeroCarousel extends StatefulWidget {
  final List<MovieSummary> movies;
  final ValueChanged<MovieSummary> onMovieTap;
  final ValueChanged<MovieSummary>? onReviewsTap;
  final VoidCallback? onPopularBadgeTap;

  const HeroCarousel({
    super.key,
    required this.movies,
    required this.onMovieTap,
    this.onReviewsTap,
    this.onPopularBadgeTap,
  });

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final featured = widget.movies.take(5).toList();
    if (featured.isEmpty) return const SizedBox.shrink();

    final screenHeight = MediaQuery.sizeOf(context).height;
    final topPadding = MediaQuery.paddingOf(context).top;
    final heroHeight = (screenHeight * 0.54).clamp(390.0, 490.0) + topPadding * 0.35;
    final uiController = SocialUiScope.maybeOf(context);

    return SizedBox(
      height: heroHeight,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: featured.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              final movie = featured[index];
              final imageUrl = TmdbEndpoints.backdropUrl(
                movie.backdropPath.isNotEmpty
                    ? movie.backdropPath
                    : movie.posterPath,
                size: 'w780',
              );
              final isInWatchlist =
                  uiController?.isInWatchlist(movie.id) ?? false;

              return Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onTap: () => widget.onMovieTap(movie),
                    child: TmdbImage(imageUrl: imageUrl, fit: BoxFit.cover),
                  ),
                  IgnorePointer(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x990B0B0F),
                            Color(0x110B0B0F),
                            Color(0xA60B0B0F),
                            Color(0xEE0B0B0F),
                            ReelPlayTheme.background,
                          ],
                          stops: [0.0, 0.28, 0.62, 0.86, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 24,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () => widget.onMovieTap(movie),
                          child: Text(
                            movie.title.toUpperCase(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.9,
                                  height: 0.98,
                                  color: Colors.white,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0xAA000000),
                                      blurRadius: 18,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            GestureDetector(
                              onTap:
                                  widget.onPopularBadgeTap ??
                                  () => widget.onMovieTap(movie),
                              child: const GlassSurface(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(24),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                child: Text(
                                  'Popular this week',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () =>
                                  widget.onReviewsTap != null
                                      ? widget.onReviewsTap!(movie)
                                      : showMovieReviewsSheet(context, movie),
                              child: const GlassSurface(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(24),
                                ),
                                padding: EdgeInsets.fromLTRB(14, 6, 10, 6),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Rated by',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    StackedProfileAvatars(size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  uiController?.toggleWatchlist(movie);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isInWatchlist
                                      ? ReelPlayTheme.primaryRed
                                      : Colors.white,
                                  foregroundColor: isInWatchlist
                                      ? Colors.white
                                      : ReelPlayTheme.background,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                ),
                                icon: Icon(
                                  isInWatchlist
                                      ? Icons.check_circle_rounded
                                      : Icons.more_time_rounded,
                                  size: 20,
                                ),
                                label: Text(
                                  isInWatchlist
                                      ? 'In watchlist'
                                      : 'Add to watchlist',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            TextButton.icon(
                              onPressed: () {
                                if (widget.onReviewsTap != null) {
                                  widget.onReviewsTap!(movie);
                                } else {
                                  showMovieReviewsSheet(context, movie);
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              icon: const Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 19,
                              ),
                              label: const Text(
                                'Reviews',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          if (featured.length > 1)
            Positioned(
              bottom: 6,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(featured.length, (i) {
                  final isActive = i == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isActive ? 18 : 5,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}
