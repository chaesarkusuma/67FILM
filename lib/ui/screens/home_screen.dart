import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/category_movies/category_movies_state.dart';
import '../../bloc/home/home_cubit.dart';
import '../../bloc/home/home_state.dart';
import '../../core/constants/tmdb_endpoints.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_summary.dart';
import '../state/social_ui_scope.dart';
import '../widgets/error_view.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/movie_poster_card.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/social_feed_widgets.dart';
import '../widgets/tmdb_image.dart';
import 'category_movies_screen.dart';
import 'movie_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onSearchTap;
  final VoidCallback? onActivityTap;

  const HomeScreen({super.key, this.onSearchTap, this.onActivityTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _tabs = ['Today', 'Reviews', 'Lists', 'Journal'];
  final ScrollController _scrollController = ScrollController();
  int _selectedTab = 0;
  double _headerBlurOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final nextOpacity = (_scrollController.offset / 120).clamp(0.0, 1.0);
    if ((nextOpacity - _headerBlurOpacity).abs() > 0.04) {
      setState(() => _headerBlurOpacity = nextOpacity);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state.status == HomeStatus.initial ||
              state.status == HomeStatus.loading) {
            return const HomeShimmerLoading();
          }

          if (state.status == HomeStatus.error) {
            return ErrorView(
              message: state.errorMessage ?? 'Unable to load movies.',
              onRetry: () => context.read<HomeCubit>().loadHome(),
            );
          }

          final heroMovies = state.nowPlaying.isNotEmpty
              ? state.nowPlaying
              : state.popular;

          return Stack(
            children: [
              RefreshIndicator(
                color: ReelPlayTheme.primaryRed,
                backgroundColor: ReelPlayTheme.surfaceElevated,
                onRefresh: () => context.read<HomeCubit>().loadHome(),
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: HeroCarousel(
                        movies: heroMovies,
                        onMovieTap: (movie) => _openDetail(context, movie),
                        onReviewsTap: (movie) =>
                            showMovieReviewsSheet(context, movie),
                        onPopularBadgeTap: () => _openCategory(
                          context,
                          'Popular this week',
                          MovieCategory.popular,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.only(top: 8, bottom: 16),
                      sliver: SliverToBoxAdapter(
                        child: HomeCategoryTabBar(
                          tabs: _tabs,
                          selectedIndex: _selectedTab,
                          onTabSelected: (index) =>
                              setState(() => _selectedTab = index),
                        ),
                      ),
                    ),
                    ..._buildTabSlivers(context, state),
                    const SliverToBoxAdapter(child: SizedBox(height: 112)),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _TopBrandHeader(
                  blurOpacity: _headerBlurOpacity,
                  onSearchTap: widget.onSearchTap,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildTabSlivers(BuildContext context, HomeState state) {
    switch (_selectedTab) {
      case 1:
        return _buildReviewsTab(context, state);
      case 2:
        return _buildListsTab(context, state);
      case 3:
        return _buildJournalTab(context, state);
      case 0:
      default:
        return _buildTodayTab(context, state);
    }
  }

  List<Widget> _buildTodayTab(BuildContext context, HomeState state) {
    final friendMovies = _dedupeMovies([
      ...state.popular,
      ...state.nowPlaying,
      ...state.topRated,
      ...state.upcoming,
    ]);
    final popularMovie = state.popular.isNotEmpty
        ? state.popular.first
        : (state.nowPlaying.isNotEmpty ? state.nowPlaying.first : null);

    final uiController = SocialUiScope.maybeOf(context);
    final latestReview = uiController?.reviews.firstOrNull;
    final latestRatingMovie =
        latestReview?.movie ??
        (state.topRated.isNotEmpty
            ? state.topRated.first
            : (state.upcoming.isNotEmpty
                  ? state.upcoming.first
                  : (state.nowPlaying.length > 1
                        ? state.nowPlaying[1]
                        : state.nowPlaying.firstOrNull)));

    return [
      if (friendMovies.isNotEmpty)
        SliverToBoxAdapter(
          child: FriendsBoxSection(
            movies: friendMovies,
            onMovieTap: (movie) => _openDetail(context, movie),
            onSeeAll: () => _openCategory(
              context,
              "Friend's box",
              MovieCategory.popular,
            ),
            onMoreTap: () => _showFriendsMoreSheet(context, friendMovies),
          ),
        ),
      if (popularMovie != null) ...[
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverToBoxAdapter(
          child: HighlightMovieCard(
            label: 'Popular this week',
            movie: popularMovie,
            gradientColors: const [
              Color(0xFF471215),
              Color(0xFF96221C),
              Color(0xFF1A0D10),
            ],
            onTap: () => _openDetail(context, popularMovie),
          ),
        ),
      ],
      if (latestRatingMovie != null) ...[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                const Text(
                  'Recent activity',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap:
                      widget.onActivityTap ??
                      () => _openCategory(
                        context,
                        'Top Rated',
                        MovieCategory.topRated,
                      ),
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
          ),
        ),
        SliverToBoxAdapter(
          child: HighlightMovieCard(
            label: 'Latest rating',
            movie: latestRatingMovie,
            overrideRating: latestReview?.rating,
            gradientColors: const [
              Color(0xFF5D226D),
              Color(0xFFA61D4C),
              Color(0xFF280D1B),
            ],
            onTap: () => _openDetail(context, latestRatingMovie),
          ),
        ),
      ],
      if (state.genres.isNotEmpty)
        SliverToBoxAdapter(child: _GenreBar(state: state)),
      if (state.selectedGenreId != null)
        SliverToBoxAdapter(
          child: _SelectedGenreSection(
            state: state,
            onMovieTap: (movie) => _openDetail(context, movie),
          ),
        ),
      SliverToBoxAdapter(
        child: _MovieSection(
          title: 'Now Playing',
          movies: state.nowPlaying,
          onMovieTap: (movie) => _openDetail(context, movie),
          onSeeAll: () => _openCategory(
            context,
            'Now Playing',
            MovieCategory.nowPlaying,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: _MovieSection(
          title: 'Popular',
          movies: state.popular,
          onMovieTap: (movie) => _openDetail(context, movie),
          onSeeAll: () => _openCategory(
            context,
            'Popular',
            MovieCategory.popular,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: _MovieSection(
          title: 'Top Rated',
          movies: state.topRated,
          onMovieTap: (movie) => _openDetail(context, movie),
          onSeeAll: () => _openCategory(
            context,
            'Top Rated',
            MovieCategory.topRated,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: _MovieSection(
          title: 'Upcoming',
          movies: state.upcoming,
          onMovieTap: (movie) => _openDetail(context, movie),
          onSeeAll: () => _openCategory(
            context,
            'Upcoming',
            MovieCategory.upcoming,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildReviewsTab(BuildContext context, HomeState state) {
    final uiController = SocialUiScope.maybeOf(context);
    final userReviews = uiController?.reviews ?? const <UserMovieReview>[];
    final reviewMovies = _dedupeMovies([
      ...state.topRated,
      ...state.popular,
      ...state.nowPlaying,
    ]);

    return [
      if (userReviews.isNotEmpty)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = userReviews[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HighlightMovieCard(
                    label: 'Your review • ${item.rating.toStringAsFixed(1)} ★',
                    movie: item.movie,
                    overrideRating: item.rating,
                    gradientColors: const [
                      Color(0xFF471215),
                      Color(0xFF8C1E19),
                      Color(0xFF1B0E11),
                    ],
                    onTap: () => showMovieReviewsSheet(context, item.movie),
                  ),
                );
              },
              childCount: userReviews.length,
            ),
          ),
        ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final movie = reviewMovies[index];
              return GestureDetector(
                onTap: () => showMovieReviewsSheet(context, movie),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ReelPlayTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: ReelPlayTheme.borderSubtle),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TmdbImage(
                        imageUrl: TmdbEndpoints.posterUrl(movie.posterPath),
                        width: 68,
                        height: 98,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${movie.releaseYear}  •  ${movie.voteCount} community ratings',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            RatingSpectrumBar(voteAverage: movie.voteAverage),
                            if (movie.overview.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                movie.overview,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: ReelPlayTheme.textSecondary,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            childCount: reviewMovies.take(10).length,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildListsTab(BuildContext context, HomeState state) {
    return [
      if (state.genres.isNotEmpty)
        SliverToBoxAdapter(child: _GenreBar(state: state)),
      if (state.selectedGenreId != null)
        SliverToBoxAdapter(
          child: _SelectedGenreSection(
            state: state,
            onMovieTap: (movie) => _openDetail(context, movie),
          ),
        ),
      SliverToBoxAdapter(
        child: _MovieSection(
          title: 'Now Playing',
          movies: state.nowPlaying,
          onMovieTap: (movie) => _openDetail(context, movie),
          onSeeAll: () => _openCategory(
            context,
            'Now Playing',
            MovieCategory.nowPlaying,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: _MovieSection(
          title: 'Popular',
          movies: state.popular,
          onMovieTap: (movie) => _openDetail(context, movie),
          onSeeAll: () => _openCategory(
            context,
            'Popular',
            MovieCategory.popular,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: _MovieSection(
          title: 'Top Rated',
          movies: state.topRated,
          onMovieTap: (movie) => _openDetail(context, movie),
          onSeeAll: () => _openCategory(
            context,
            'Top Rated',
            MovieCategory.topRated,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: _MovieSection(
          title: 'Upcoming',
          movies: state.upcoming,
          onMovieTap: (movie) => _openDetail(context, movie),
          onSeeAll: () => _openCategory(
            context,
            'Upcoming',
            MovieCategory.upcoming,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildJournalTab(BuildContext context, HomeState state) {
    final stories = _dedupeMovies([
      ...state.upcoming,
      ...state.nowPlaying,
      ...state.topRated,
    ]);

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final movie = stories[index];
              final imageUrl = TmdbEndpoints.backdropUrl(
                movie.backdropPath.isNotEmpty
                    ? movie.backdropPath
                    : movie.posterPath,
                size: 'w780',
              );

              return GestureDetector(
                onTap: () => _openDetail(context, movie),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: ReelPlayTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: ReelPlayTheme.borderSubtle),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          TmdbImage(
                            imageUrl: imageUrl,
                            width: double.infinity,
                            height: 164,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child: GlassSurface(
                              borderRadius: BorderRadius.circular(18),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Text(
                                'SPOTLIGHT • ${movie.releaseYear}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            if (movie.overview.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                movie.overview,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            childCount: stories.take(8).length,
          ),
        ),
      ),
    ];
  }

  List<MovieSummary> _dedupeMovies(List<MovieSummary> source) {
    final seen = <int>{};
    final result = <MovieSummary>[];
    for (final movie in source) {
      if (seen.add(movie.id)) {
        result.add(movie);
      }
    }
    return result;
  }

  void _showFriendsMoreSheet(BuildContext context, List<MovieSummary> movies) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ReelPlayTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
                "Friend's box Picks",
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ...movies.take(5).map(
                (movie) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: TmdbImage(
                    imageUrl: TmdbEndpoints.posterUrl(movie.posterPath),
                    width: 42,
                    height: 60,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  title: Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '★ ${movie.voteAverage.toStringAsFixed(1)}  •  ${movie.releaseYear}',
                    style: const TextStyle(color: ReelPlayTheme.textMuted),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: ReelPlayTheme.textSecondary,
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _openDetail(context, movie);
                  },
                ),
              ),
            ],
          ),
        );
      },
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

  void _openCategory(
    BuildContext context,
    String title,
    MovieCategory category, {
    int? genreId,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryMoviesScreen(
          title: title,
          category: category,
          genreId: genreId,
        ),
      ),
    );
  }
}

class _TopBrandHeader extends StatelessWidget {
  final double blurOpacity;
  final VoidCallback? onSearchTap;

  const _TopBrandHeader({required this.blurOpacity, this.onSearchTap});

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 16 * blurOpacity,
          sigmaY: 16 * blurOpacity,
        ),
        child: Container(
          padding: EdgeInsets.fromLTRB(16, topPad + 6, 12, 8),
          decoration: BoxDecoration(
            color: ReelPlayTheme.background.withValues(
              alpha: 0.78 * blurOpacity,
            ),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: 0.08 * blurOpacity),
              ),
            ),
          ),
          child: SizedBox(
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Center(
                  child: Text(
                    '69FILM',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                if (onSearchTap != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: 'Search Movies',
                      onPressed: onSearchTap,
                      icon: const Icon(
                        Icons.search_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GenreBar extends StatelessWidget {
  final HomeState state;

  const _GenreBar({required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 4),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: state.genres.length + 1,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            if (index == 0) {
              final isSelected = state.selectedGenreId == null;
              return ChoiceChip(
                label: const Text('All'),
                selected: isSelected,
                onSelected: (_) => context.read<HomeCubit>().selectGenre(null),
              );
            }
            final genre = state.genres[index - 1];
            final isSelected = state.selectedGenreId == genre.id;
            return ChoiceChip(
              label: Text(genre.name),
              selected: isSelected,
              onSelected: (_) =>
                  context.read<HomeCubit>().selectGenre(genre.id),
            );
          },
        ),
      ),
    );
  }
}

class _SelectedGenreSection extends StatelessWidget {
  final HomeState state;
  final ValueChanged<MovieSummary> onMovieTap;

  const _SelectedGenreSection({
    required this.state,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    final genre = state.genres
        .where((g) => g.id == state.selectedGenreId)
        .firstOrNull;
    final genreName = genre?.name ?? 'Selected Genre';

    if (state.isLoadingGenre) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: CircularProgressIndicator(color: ReelPlayTheme.primaryRed),
        ),
      );
    }

    return _MovieSection(
      title: '$genreName Picks',
      movies: state.genreMovies,
      onMovieTap: onMovieTap,
      onSeeAll: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CategoryMoviesScreen(
            title: genreName,
            category: MovieCategory.genre,
            genreId: state.selectedGenreId,
          ),
        ),
      ),
    );
  }
}

class _MovieSection extends StatelessWidget {
  final String title;
  final List<MovieSummary> movies;
  final ValueChanged<MovieSummary> onMovieTap;
  final VoidCallback onSeeAll;

  const _MovieSection({
    required this.title,
    required this.movies,
    required this.onMovieTap,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                InkWell(
                  onTap: onSeeAll,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: ReelPlayTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: ReelPlayTheme.borderSubtle),
                    ),
                    child: const Text(
                      'See All',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 258,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: movies.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final movie = movies[index];
                return MoviePosterCard(
                  movie: movie,
                  onTap: () => onMovieTap(movie),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
