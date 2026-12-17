import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/category_movies/category_movies_cubit.dart';
import '../../bloc/category_movies/category_movies_state.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../repository/tmdb_repository.dart';
import '../widgets/error_view.dart';
import '../widgets/movie_poster_card.dart';
import 'movie_detail_screen.dart';

class CategoryMoviesScreen extends StatelessWidget {
  final String title;
  final MovieCategory category;
  final int? genreId;

  const CategoryMoviesScreen({
    super.key,
    required this.title,
    required this.category,
    this.genreId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CategoryMoviesCubit(
        repository: context.read<TmdbRepository>(),
        category: category,
        genreId: genreId,
      )..loadInitial(),
      child: _CategoryMoviesView(title: title),
    );
  }
}

class _CategoryMoviesView extends StatefulWidget {
  final String title;

  const _CategoryMoviesView({required this.title});

  @override
  State<_CategoryMoviesView> createState() => _CategoryMoviesViewState();
}

class _CategoryMoviesViewState extends State<_CategoryMoviesView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      context.read<CategoryMoviesCubit>().loadMore();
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
      appBar: AppBar(title: Text(widget.title)),
      body: BlocBuilder<CategoryMoviesCubit, CategoryMoviesState>(
        builder: (context, state) {
          if (state.status == CategoryMoviesStatus.initial ||
              state.status == CategoryMoviesStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(color: ReelPlayTheme.primaryRed),
            );
          }

          if (state.status == CategoryMoviesStatus.error) {
            return ErrorView(
              message: state.errorMessage ?? 'Unable to load movies.',
              onRetry: () => context.read<CategoryMoviesCubit>().loadInitial(),
            );
          }

          return GridView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.58,
              crossAxisSpacing: 14,
              mainAxisSpacing: 16,
            ),
            itemCount: state.movies.length + (state.isLoadingMore ? 2 : 0),
            itemBuilder: (context, index) {
              if (index >= state.movies.length) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: ReelPlayTheme.primaryRed,
                  ),
                );
              }
              final movie = state.movies[index];
              return MoviePosterCard(
                movie: movie,
                width: double.infinity,
                height: 225,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MovieDetailScreen(
                      movieId: movie.id,
                      initialTitle: movie.title,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
