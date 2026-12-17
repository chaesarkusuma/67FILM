import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/home/home_cubit.dart';
import '../../bloc/home/home_state.dart';
import '../../core/constants/tmdb_endpoints.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_summary.dart';
import '../state/social_ui_scope.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/social_feed_widgets.dart';
import '../widgets/tmdb_image.dart';
import 'movie_detail_screen.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uiController = SocialUiScope.maybeOf(context);
    final userReviews = uiController?.reviews ?? const <UserMovieReview>[];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            final feedMovies = <MovieSummary>[
              ...state.topRated,
              ...state.popular,
              ...state.nowPlaying,
            ];

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Text(
                          'Activity',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const Spacer(),
                        const GlassSurface(
                          borderRadius: BorderRadius.all(Radius.circular(18)),
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Text(
                            '69FILM FEED',
                            style: TextStyle(
                              color: ReelPlayTheme.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (userReviews.isNotEmpty) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        'Your Recent Logs',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final review = userReviews[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: HighlightMovieCard(
                            label: 'You rated ${review.rating.toStringAsFixed(1)} ★',
                            movie: review.movie,
                            overrideRating: review.rating,
                            gradientColors: const [
                              Color(0xFF5D226D),
                              Color(0xFFA61D4C),
                              Color(0xFF280D1B),
                            ],
                            onTap: () => _openDetail(context, review.movie),
                          ),
                        );
                      },
                      childCount: userReviews.length,
                    ),
                  ),
                ],
                if (feedMovies.isNotEmpty) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        'Latest Ratings & Buzz',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final movie = feedMovies[index];
                          return GestureDetector(
                            onTap: () => _openDetail(context, movie),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: ReelPlayTheme.surfaceElevated,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: ReelPlayTheme.borderSubtle,
                                ),
                              ),
                              child: Row(
                                children: [
                                  TmdbImage(
                                    imageUrl: TmdbEndpoints.posterUrl(
                                      movie.posterPath,
                                    ),
                                    width: 60,
                                    height: 86,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const StackedProfileAvatars(
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '${movie.voteCount} ratings',
                                              style: const TextStyle(
                                                color: ReelPlayTheme.textMuted,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          movie.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 6),
                                        RatingSpectrumBar(
                                          voteAverage: movie.voteAverage,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: feedMovies.take(10).length,
                      ),
                    ),
                  ),
                ] else
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        'Recent film activity will appear here.',
                        style: TextStyle(color: ReelPlayTheme.textSecondary),
                      ),
                    ),
                  ),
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
