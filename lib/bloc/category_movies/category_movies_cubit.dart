import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/network/tmdb_dio_client.dart';
import '../../model/movie_summary.dart';
import '../../repository/tmdb_repository.dart';
import 'category_movies_state.dart';

class CategoryMoviesCubit extends Cubit<CategoryMoviesState> {
  final TmdbRepository repository;
  final MovieCategory category;
  final int? genreId;

  CategoryMoviesCubit({
    required this.repository,
    required this.category,
    this.genreId,
  }) : super(const CategoryMoviesState());

  Future<void> loadInitial() async {
    emit(
      state.copyWith(
        status: CategoryMoviesStatus.loading,
        errorMessage: null,
      ),
    );

    try {
      final result = await _fetchPage(1);
      emit(
        state.copyWith(
          status: CategoryMoviesStatus.loaded,
          movies: result.$1,
          currentPage: 1,
          totalPages: result.$2,
        ),
      );
    } on TmdbException catch (e) {
      emit(
        state.copyWith(
          status: CategoryMoviesStatus.error,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: CategoryMoviesStatus.error,
          errorMessage: 'Failed to load movies.',
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || state.hasReachedMax) return;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final nextPage = state.currentPage + 1;
      final result = await _fetchPage(nextPage);
      emit(
        state.copyWith(
          movies: [...state.movies, ...result.$1],
          currentPage: nextPage,
          totalPages: result.$2,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<(List<MovieSummary>, int)> _fetchPage(int page) async {
    switch (category) {
      case MovieCategory.nowPlaying:
        final res = await repository.getNowPlaying(page: page);
        return (
          res.results.map(MovieSummary.fromNowPlaying).toList(),
          res.totalPages,
        );
      case MovieCategory.popular:
        final res = await repository.getPopular(page: page);
        return (
          res.results.map(MovieSummary.fromPopular).toList(),
          res.totalPages,
        );
      case MovieCategory.topRated:
        final res = await repository.getTopRated(page: page);
        return (
          res.results.map(MovieSummary.fromTopRated).toList(),
          res.totalPages,
        );
      case MovieCategory.upcoming:
        final res = await repository.getUpcoming(page: page);
        return (
          res.results.map(MovieSummary.fromUpcoming).toList(),
          res.totalPages,
        );
      case MovieCategory.genre:
        final res = await repository.discoverByGenre(genreId ?? 28, page: page);
        return (
          res.results.map(MovieSummary.fromPopular).toList(),
          res.totalPages,
        );
    }
  }
}
