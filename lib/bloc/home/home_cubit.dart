import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/network/tmdb_dio_client.dart';
import '../../model/movie.dart';
import '../../model/movie_summary.dart';
import '../../model/now_playing.dart';
import '../../model/popular.dart';
import '../../model/top_rated.dart';
import '../../model/upcoming.dart';
import '../../repository/tmdb_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final TmdbRepository _repository;

  HomeCubit(this._repository) : super(const HomeState());

  Future<void> loadHome() async {
    emit(state.copyWith(status: HomeStatus.loading, errorMessage: null));
    try {
      final results = await Future.wait([
        _repository.getNowPlaying(),
        _repository.getPopular(),
        _repository.getTopRated(),
        _repository.getUpcoming(),
        _repository.getGenres(),
      ]);

      final nowPlaying = results[0] as NowPlaying;
      final popular = results[1] as Popular;
      final topRated = results[2] as TopRated;
      final upcoming = results[3] as Upcoming;
      final genres = results[4] as MovieList;

      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          nowPlaying: nowPlaying.results
              .map(MovieSummary.fromNowPlaying)
              .toList(),
          popular: popular.results.map(MovieSummary.fromPopular).toList(),
          topRated: topRated.results.map(MovieSummary.fromTopRated).toList(),
          upcoming: upcoming.results.map(MovieSummary.fromUpcoming).toList(),
          genres: genres.genres,
        ),
      );
    } on TmdbException catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage: 'Failed to load movies. Please try again.',
        ),
      );
    }
  }

  Future<void> selectGenre(int? genreId) async {
    if (genreId == null || genreId == state.selectedGenreId) {
      emit(
        state.copyWith(
          clearSelectedGenre: true,
          genreMovies: const [],
          isLoadingGenre: false,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        selectedGenreId: genreId,
        isLoadingGenre: true,
      ),
    );

    try {
      final result = await _repository.discoverByGenre(genreId);
      emit(
        state.copyWith(
          genreMovies: result.results.map(MovieSummary.fromPopular).toList(),
          isLoadingGenre: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoadingGenre: false,
          genreMovies: const [],
        ),
      );
    }
  }
}
