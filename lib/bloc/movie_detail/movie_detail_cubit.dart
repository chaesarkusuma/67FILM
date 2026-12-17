import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/network/tmdb_dio_client.dart';
import '../../model/movie_images.dart';
import '../../model/movie_videos.dart';
import '../../model/movies_details.dart';
import '../../repository/tmdb_repository.dart';
import 'movie_detail_state.dart';

class MovieDetailCubit extends Cubit<MovieDetailState> {
  final TmdbRepository _repository;

  MovieDetailCubit(this._repository) : super(const MovieDetailState());

  Future<void> loadMovieDetail(int movieId) async {
    emit(
      state.copyWith(status: MovieDetailStatus.loading, errorMessage: null),
    );

    try {
      final results = await Future.wait([
        _repository.getMovieDetails(movieId),
        _repository.getMovieImages(movieId),
        _repository.getMovieVideos(movieId),
      ]);

      emit(
        state.copyWith(
          status: MovieDetailStatus.loaded,
          details: results[0] as MoviesDetails,
          images: results[1] as MoviesImages,
          videos: results[2] as MovieVideos,
        ),
      );
    } on TmdbException catch (e) {
      emit(
        state.copyWith(
          status: MovieDetailStatus.error,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: MovieDetailStatus.error,
          errorMessage: 'Failed to load movie details. Please try again.',
        ),
      );
    }
  }
}
