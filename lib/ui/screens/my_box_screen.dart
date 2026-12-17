import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/home/home_cubit.dart';
import '../../bloc/home/home_state.dart';
import '../../core/constants/tmdb_endpoints.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_summary.dart';
import '../state/social_ui_scope.dart';
import '../widgets/movie_poster_card.dart';
import '../widgets/tmdb_image.dart';
import 'movie_detail_screen.dart';

class MyBoxScreen extends StatelessWidget {
  const MyBoxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uiController = SocialUiScope.maybeOf(context);
    final watchlist = uiController?.watchlist ?? const <MovieSummary>[];
    final reviews = uiController?.reviews ?? const <UserMovieReview>[];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            final suggestions = state.popular.isNotEmpty
                ? state.popular
                : state.nowPlaying;

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My box',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _StatPill(
                                label: 'Watchlist',
                                count: watchlist.length.toString(),
                                accent: ReelPlayTheme.primaryRed,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatPill(
                                label: 'Logged',
                                count: reviews.length.toString(),
                                accent: const Color(0xFF38BDF8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (watchlist.isNotEmpty) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        'Saved to Watchlist',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.58,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 16,
                          ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final movie = watchlist[index];
                          return MoviePosterCard(
                            movie: movie,
                            width: double.infinity,
                            height: 225,
                            onTap: () => _openDetail(context, movie),
                          );
                        },
                        childCount: watchlist.length,
                      ),
                    ),
                  ),
                ] else ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    sliver: SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: ReelPlayTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: ReelPlayTheme.borderSubtle,
                          ),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.inventory_2_outlined,
                              color: ReelPlayTheme.textSecondary,
                              size: 38,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Your box is empty',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Tap "Add to watchlist" on the hero banner or "+" below to save films here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ReelPlayTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (suggestions.isNotEmpty) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        'Recommended to Box',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final movie = suggestions[index];
                          final inList =
                              uiController?.isInWatchlist(movie.id) ?? false;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: ReelPlayTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: ReelPlayTheme.borderSubtle,
                              ),
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => _openDetail(context, movie),
                                  child: TmdbImage(
                                    imageUrl: TmdbEndpoints.posterUrl(
                                      movie.posterPath,
                                    ),
                                    width: 52,
                                    height: 76,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _openDetail(context, movie),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          movie.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${movie.releaseYear}  •  ★ ${movie.voteAverage.toStringAsFixed(1)}',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      uiController?.toggleWatchlist(movie),
                                  icon: Icon(
                                    inList
                                        ? Icons.check_circle_rounded
                                        : Icons.add_circle_outline_rounded,
                                    color: inList
                                        ? ReelPlayTheme.primaryRed
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        childCount: suggestions.take(6).length,
                      ),
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 112)),
              ],
            );
          },
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, MovieSummary movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MovieDetailScreen(
          movieId: movie.id,
          initialTitle: movie.title,
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String count;
  final Color accent;

  const _StatPill({
    required this.label,
    required this.count,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: ReelPlayTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ReelPlayTheme.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              color: ReelPlayTheme.textSecondary,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
