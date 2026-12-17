import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../bloc/movie_detail/movie_detail_cubit.dart';
import '../../bloc/movie_detail/movie_detail_state.dart';
import '../../core/constants/tmdb_endpoints.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_images.dart';
import '../../model/movie_summary.dart';
import '../../model/movie_videos.dart' as mv;
import '../../model/movies_details.dart';
import '../../repository/tmdb_repository.dart';
import '../state/social_ui_scope.dart';
import '../widgets/error_view.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/tmdb_image.dart';

class MovieDetailScreen extends StatelessWidget {
  final int movieId;
  final String? initialTitle;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
    this.initialTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          MovieDetailCubit(context.read<TmdbRepository>())
            ..loadMovieDetail(movieId),
      child: _MovieDetailView(movieId: movieId, initialTitle: initialTitle),
    );
  }
}

class _MovieDetailView extends StatelessWidget {
  final int movieId;
  final String? initialTitle;

  const _MovieDetailView({required this.movieId, this.initialTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, state) {
          if (state.status == MovieDetailStatus.initial ||
              state.status == MovieDetailStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(color: ReelPlayTheme.primaryRed),
            );
          }

          if (state.status == MovieDetailStatus.error ||
              state.details == null) {
            return Scaffold(
              appBar: AppBar(title: Text(initialTitle ?? 'Movie Details')),
              body: ErrorView(
                message: state.errorMessage ?? 'Unable to load movie details.',
                onRetry: () =>
                    context.read<MovieDetailCubit>().loadMovieDetail(movieId),
              ),
            );
          }

          final details = state.details!;
          final trailer = state.primaryTrailer;
          final images = state.images;
          final videos = state.videos?.results ?? [];
          final summary = _toSummary(details);
          final uiController = SocialUiScope.maybeOf(context);
          final inWatchlist = uiController?.isInWatchlist(details.id) ?? false;

          return CustomScrollView(
            slivers: [
              _buildHeader(context, details, trailer),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (details.tagline.isNotEmpty) ...[
                      Text(
                        '"${details.tagline}"',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: ReelPlayTheme.accentGold,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _buildMetaRow(context, details),
                    const SizedBox(height: 14),
                    RatingSpectrumBar(voteAverage: details.voteAverage),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                uiController?.toggleWatchlist(summary),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: inWatchlist
                                  ? ReelPlayTheme.primaryRed
                                  : Colors.white,
                              foregroundColor: inWatchlist
                                  ? Colors.white
                                  : ReelPlayTheme.background,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            icon: Icon(
                              inWatchlist
                                  ? Icons.check_circle_rounded
                                  : Icons.more_time_rounded,
                              size: 19,
                            ),
                            label: Text(
                              inWatchlist ? 'In watchlist' : 'Add to watchlist',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () =>
                              showMovieReviewsSheet(context, summary),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 18,
                          ),
                          label: const Text(
                            'Reviews',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (details.genres.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: details.genres
                            .map(
                              (g) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: ReelPlayTheme.surfaceElevated,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: ReelPlayTheme.borderSubtle,
                                  ),
                                ),
                                child: Text(
                                  g.name,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: ReelPlayTheme.textPrimary,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 22),
                    Text(
                      'Synopsis',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      details.overview.isNotEmpty
                          ? details.overview
                          : 'No overview available.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 22),
                    _buildStatsGrid(context, details),
                    if (details.belongsToCollection != null) ...[
                      const SizedBox(height: 24),
                      _buildCollectionCard(
                        context,
                        details.belongsToCollection!,
                      ),
                    ],
                    if (videos.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      _buildVideosSection(context, videos),
                    ],
                    if (images != null &&
                        (images.backdrops.isNotEmpty ||
                            images.posters.isNotEmpty)) ...[
                      const SizedBox(height: 26),
                      _buildGallerySection(context, images),
                    ],
                    if (details.productionCompanies.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      Text(
                        'Production',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: details.productionCompanies
                            .map(
                              (c) => Chip(
                                label: Text(c.name),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    MoviesDetails details,
    mv.Result? trailer,
  ) {
    final backdropUrl = TmdbEndpoints.backdropUrl(
      details.backdropPath.isNotEmpty
          ? details.backdropPath
          : details.posterPath,
      size: 'w780',
    );
    final posterUrl = TmdbEndpoints.posterUrl(details.posterPath);

    return SliverAppBar(
      expandedHeight: 330,
      pinned: true,
      backgroundColor: ReelPlayTheme.background,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            TmdbImage(imageUrl: backdropUrl, fit: BoxFit.cover),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x660B0B0F),
                    Color(0x440B0B0F),
                    Color(0xDD0B0B0F),
                    ReelPlayTheme.background,
                  ],
                  stops: [0.0, 0.35, 0.8, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TmdbImage(
                    imageUrl: posterUrl,
                    width: 100,
                    height: 150,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          details.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 10),
                        if (trailer != null)
                          ElevatedButton.icon(
                            onPressed: () => _launchYouTube(trailer.key),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ReelPlayTheme.primaryRed,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text(
                              'Watch Trailer',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaRow(BuildContext context, MoviesDetails details) {
    final runtimeHours = details.runtime ~/ 60;
    final runtimeMins = details.runtime % 60;
    final runtimeText = details.runtime > 0
        ? '${runtimeHours}h ${runtimeMins}m'
        : 'N/A';
    final yearText = details.releaseDate.year > 1970
        ? details.releaseDate.year.toString()
        : 'TBA';

    return Row(
      children: [
        const Icon(
          Icons.star_rounded,
          color: ReelPlayTheme.accentGold,
          size: 20,
        ),
        const SizedBox(width: 4),
        Text(
          '${details.voteAverage.toStringAsFixed(1)} (${details.voteCount})',
          style: const TextStyle(
            color: ReelPlayTheme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 16),
        const Icon(
          Icons.schedule_rounded,
          color: ReelPlayTheme.textSecondary,
          size: 16,
        ),
        const SizedBox(width: 4),
        Text(
          runtimeText,
          style: const TextStyle(color: ReelPlayTheme.textSecondary),
        ),
        const SizedBox(width: 16),
        const Icon(
          Icons.calendar_today_rounded,
          color: ReelPlayTheme.textSecondary,
          size: 15,
        ),
        const SizedBox(width: 4),
        Text(
          yearText,
          style: const TextStyle(color: ReelPlayTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context, MoviesDetails details) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ReelPlayTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ReelPlayTheme.borderSubtle),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('Status', details.status.isEmpty ? 'N/A' : details.status),
          _statItem('Language', details.originalLanguage.toUpperCase()),
          _statItem('Budget', _formatMoney(details.budget)),
          _statItem('Revenue', _formatMoney(details.revenue)),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: ReelPlayTheme.textMuted,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: ReelPlayTheme.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildCollectionCard(
    BuildContext context,
    BelongsToCollection collection,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ReelPlayTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ReelPlayTheme.borderSubtle),
      ),
      child: Row(
        children: [
          TmdbImage(
            imageUrl: TmdbEndpoints.posterUrl(collection.posterPath),
            width: 54,
            height: 80,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PART OF COLLECTION',
                  style: TextStyle(
                    color: ReelPlayTheme.accentGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  collection.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideosSection(BuildContext context, List<mv.Result> videos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Videos & Trailers', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: videos.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final video = videos[index];
              return GestureDetector(
                onTap: () => _launchYouTube(video.key),
                child: SizedBox(
                  width: 220,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          TmdbImage(
                            imageUrl: TmdbEndpoints.youtubeThumbnail(video.key),
                            width: 220,
                            height: 118,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        video.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: ReelPlayTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGallerySection(BuildContext context, MoviesImages images) {
    final backdrops = images.backdrops.take(12).toList();
    if (backdrops.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gallery', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: backdrops.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final img = backdrops[index];
              final thumbUrl = TmdbEndpoints.backdropUrl(img.filePath);
              final fullUrl = TmdbEndpoints.originalImageUrl(img.filePath);
              return GestureDetector(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => Dialog(
                    backgroundColor: Colors.black,
                    insetPadding: const EdgeInsets.all(12),
                    child: Stack(
                      children: [
                        InteractiveViewer(
                          child: TmdbImage(imageUrl: fullUrl, fit: BoxFit.contain),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                child: TmdbImage(
                  imageUrl: thumbUrl,
                  width: 200,
                  height: 120,
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  MovieSummary _toSummary(MoviesDetails details) {
    return MovieSummary(
      id: details.id,
      title: details.title,
      overview: details.overview,
      posterPath: details.posterPath,
      backdropPath: details.backdropPath,
      voteAverage: details.voteAverage,
      voteCount: details.voteCount,
      releaseDate: details.releaseDate,
      genreIds: details.genres.map((g) => g.id).toList(),
      popularity: details.popularity,
    );
  }

  String _formatMoney(int amount) {
    if (amount <= 0) return 'N/A';
    if (amount >= 1000000000) {
      return '\$${(amount / 1000000000).toStringAsFixed(1)}B';
    }
    if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(1)}M';
    }
    return '\$${(amount / 1000).toStringAsFixed(0)}K';
  }

  Future<void> _launchYouTube(String key) async {
    final uri = Uri.parse(TmdbEndpoints.youtubeWatchUrl(key));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
