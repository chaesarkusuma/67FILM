import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/tmdb_endpoints.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_summary.dart';
import '../screens/movie_detail_screen.dart';
import '../state/social_ui_scope.dart';
import 'tmdb_image.dart';

/// Reusable frosted glassmorphism surface using [BackdropFilter].
class GlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final double blurSigma;
  final Color? fillColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;

  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.blurSigma = 16,
    this.fillColor,
    this.borderColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: fillColor ?? ReelPlayTheme.glassFill,
            borderRadius: borderRadius,
            border: Border.all(
              color: borderColor ?? Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Overlapping circular user avatar stack for the "Rated by" badge.
class StackedProfileAvatars extends StatelessWidget {
  final double size;

  const StackedProfileAvatars({super.key, this.size = 20});

  static const _avatarPalettes = [
    [Color(0xFFE11D48), Color(0xFFFB7185)],
    [Color(0xFF2563EB), Color(0xFF60A5FA)],
    [Color(0xFF7C3AED), Color(0xFFA78BFA)],
  ];

  @override
  Widget build(BuildContext context) {
    final overlap = size * 0.34;
    final totalWidth = size + (size - overlap) * (_avatarPalettes.length - 1);

    return SizedBox(
      width: totalWidth,
      height: size,
      child: Stack(
        children: List.generate(_avatarPalettes.length, (index) {
          final palette = _avatarPalettes[index];
          return Positioned(
            left: index * (size - overlap),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: palette,
                ),
                border: Border.all(
                  color: const Color(0xFF15151C),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.person_rounded,
                size: size * 0.58,
                color: Colors.white.withValues(alpha: 0.92),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Colorful rating spectrum bar with a glowing floating score pill derived
/// dynamically from TMDB's [voteAverage] (0-10) or a 5-point [overrideScore].
class RatingSpectrumBar extends StatelessWidget {
  final double voteAverage;
  final double? overrideScore;

  const RatingSpectrumBar({
    super.key,
    required this.voteAverage,
    this.overrideScore,
  });

  double get _fivePointScore {
    if (overrideScore != null) return overrideScore!.clamp(0.5, 5.0);
    if (voteAverage <= 0) return 3.5;
    return (voteAverage / 2).clamp(0.5, 5.0);
  }

  String get _formattedScore {
    final score = _fivePointScore;
    if ((score - score.roundToDouble()).abs() < 0.08) {
      return score.round().toString();
    }
    return score.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final normalized = ((_fivePointScore - 0.5) / 4.5).clamp(0.14, 0.88);

    return SizedBox(
      height: 34,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const pillSize = 30.0;
          final available = (constraints.maxWidth - pillSize).clamp(
            0.0,
            double.infinity,
          );
          final leftOffset = available * normalized;

          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF2B213A),
                      Color(0xFF4F46E5),
                      Color(0xFF06B6D4),
                      Color(0xFF84CC16),
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    5,
                    (_) => Container(
                      width: 3.5,
                      height: 3.5,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: leftOffset,
                child: Container(
                  width: pillSize,
                  height: pillSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Color(0xFFE0F7FA), Color(0xFF67E8F9)],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.75),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.45),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _formattedScore,
                    style: const TextStyle(
                      color: Color(0xFF0B0B0F),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Opens a dark glassmorphism modal showing dynamic movie ratings/overview,
/// user reviews, and quick review creation.
Future<void> showMovieReviewsSheet(BuildContext context, MovieSummary movie) {
  final controller = SocialUiScope.maybeOf(context);
  final textController = TextEditingController();
  double selectedRating = (movie.voteAverage > 0 ? movie.voteAverage / 2 : 4.0)
      .clamp(1.0, 5.0);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ReelPlayTheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final userReviews = controller?.reviewsForMovie(movie.id) ?? const [];
          final tmdbFiveScale = (movie.voteAverage / 2).clamp(0.0, 5.0);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      TmdbImage(
                        imageUrl: TmdbEndpoints.posterUrl(movie.posterPath),
                        width: 54,
                        height: 78,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(sheetContext).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'TMDB ${tmdbFiveScale.toStringAsFixed(1)} / 5.0  •  ${movie.voteCount} votes  •  ${movie.releaseYear}',
                              style: Theme.of(sheetContext).textTheme.bodySmall
                                  ?.copyWith(color: ReelPlayTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  RatingSpectrumBar(voteAverage: movie.voteAverage),
                  if (movie.overview.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      movie.overview,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(sheetContext).textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    'Add your review',
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text(
                        'Rating:',
                        style: TextStyle(
                          color: ReelPlayTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ...List.generate(5, (i) {
                        final starValue = i + 1.0;
                        final active = selectedRating >= starValue - 0.25;
                        return GestureDetector(
                          onTap: () =>
                              setSheetState(() => selectedRating = starValue),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Icon(
                              active
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: active
                                  ? ReelPlayTheme.accentGold
                                  : ReelPlayTheme.textMuted,
                              size: 24,
                            ),
                          ),
                        );
                      }),
                      const Spacer(),
                      Text(
                        selectedRating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: textController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Write a quick thought on this film...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => MovieDetailScreen(
                                  movieId: movie.id,
                                  initialTitle: movie.title,
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                          child: const Text('Movie Details'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (controller != null) {
                              controller.addReview(
                                movie: movie,
                                rating: selectedRating,
                                comment: textController.text.isEmpty
                                    ? 'Rated ${selectedRating.toStringAsFixed(1)}/5 on 69FILM'
                                    : textController.text,
                              );
                            }
                            Navigator.of(sheetContext).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: ReelPlayTheme.background,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                          child: const Text(
                            'Post Review',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (userReviews.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      'Your Reviews',
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...userReviews.map(
                      (review) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: ReelPlayTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: ReelPlayTheme.borderSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: ReelPlayTheme.accentGold,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  review.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            if (review.comment.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                review.comment,
                                style: Theme.of(sheetContext).textTheme.bodyMedium,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    },
  ).whenComplete(textController.dispose);
}

/// Opens the "+" Quick Log & Watchlist modal using currently loaded dynamic TMDB films.
Future<void> showQuickLogSheet(
  BuildContext context,
  List<MovieSummary> movies,
) {
  if (movies.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Movies are still loading...')),
    );
    return Future.value();
  }

  final controller = SocialUiScope.maybeOf(context);
  final commentController = TextEditingController();
  MovieSummary selectedMovie = movies.first;
  double rating = 4.0;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ReelPlayTheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final inWatchlist = controller?.isInWatchlist(selectedMovie.id) ?? false;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Log a Film to 69FILM',
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 112,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: movies.take(10).length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, index) {
                        final movie = movies[index];
                        final selected = movie.id == selectedMovie.id;
                        return GestureDetector(
                          onTap: () => setSheetState(() => selectedMovie = movie),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 74,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? ReelPlayTheme.primaryRed
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: TmdbImage(
                              imageUrl: TmdbEndpoints.posterUrl(movie.posterPath),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    selectedMovie.title,
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text(
                        'Your Rating',
                        style: TextStyle(color: ReelPlayTheme.textSecondary),
                      ),
                      const Spacer(),
                      ...List.generate(5, (i) {
                        final value = i + 1.0;
                        final active = rating >= value;
                        return GestureDetector(
                          onTap: () => setSheetState(() => rating = value),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Icon(
                              active
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: active
                                  ? ReelPlayTheme.accentGold
                                  : ReelPlayTheme.textMuted,
                              size: 26,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: commentController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Add a short review or diary note...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            controller?.toggleWatchlist(selectedMovie);
                            setSheetState(() {});
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                          icon: Icon(
                            inWatchlist
                                ? Icons.check_rounded
                                : Icons.more_time_rounded,
                            size: 18,
                          ),
                          label: Text(
                            inWatchlist ? 'In Watchlist' : 'Watchlist',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            controller?.addReview(
                              movie: selectedMovie,
                              rating: rating,
                              comment: commentController.text.isEmpty
                                  ? 'Logged ${rating.toStringAsFixed(1)}/5'
                                  : commentController.text,
                            );
                            Navigator.of(sheetContext).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ReelPlayTheme.primaryRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                          child: const Text(
                            'Save Log',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  ).whenComplete(commentController.dispose);
}
