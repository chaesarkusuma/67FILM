import '../core/constants/tmdb_endpoints.dart';
import '../core/network/tmdb_dio_client.dart';
import '../model/movie.dart';
import '../model/movie_images.dart';
import '../model/movie_videos.dart';
import '../model/movies_details.dart';
import '../model/now_playing.dart';
import '../model/popular.dart';
import '../model/top_rated.dart';
import '../model/upcoming.dart';

abstract class TmdbRepository {
  Future<NowPlaying> getNowPlaying({int page = 1});
  Future<Popular> getPopular({int page = 1});
  Future<TopRated> getTopRated({int page = 1});
  Future<Upcoming> getUpcoming({int page = 1});
  Future<MovieList> getGenres();
  Future<MoviesDetails> getMovieDetails(int movieId);
  Future<MoviesImages> getMovieImages(int movieId);
  Future<MovieVideos> getMovieVideos(int movieId);
  Future<Popular> searchMovies(String query, {int page = 1});
  Future<Popular> discoverByGenre(int genreId, {int page = 1});
}

class TmdbRepositoryImpl implements TmdbRepository {
  final TmdbDioClient _client;

  TmdbRepositoryImpl(this._client);

  @override
  Future<NowPlaying> getNowPlaying({int page = 1}) async {
    final json = await _client.get(
      TmdbEndpoints.nowPlaying,
      queryParameters: {'page': page},
    );
    return NowPlaying.fromJson(json);
  }

  @override
  Future<Popular> getPopular({int page = 1}) async {
    final json = await _client.get(
      TmdbEndpoints.popular,
      queryParameters: {'page': page},
    );
    return Popular.fromJson(json);
  }

  @override
  Future<TopRated> getTopRated({int page = 1}) async {
    final json = await _client.get(
      TmdbEndpoints.topRated,
      queryParameters: {'page': page},
    );
    return TopRated.fromJson(json);
  }

  @override
  Future<Upcoming> getUpcoming({int page = 1}) async {
    final json = await _client.get(
      TmdbEndpoints.upcoming,
      queryParameters: {'page': page},
    );
    return Upcoming.fromJson(json);
  }

  @override
  Future<MovieList> getGenres() async {
    final json = await _client.get(TmdbEndpoints.movieGenres);
    return MovieList.fromJson(json);
  }

  @override
  Future<MoviesDetails> getMovieDetails(int movieId) async {
    final json = await _client.get(TmdbEndpoints.movieDetails(movieId));
    return MoviesDetails.fromJson(json);
  }

  @override
  Future<MoviesImages> getMovieImages(int movieId) async {
    final json = await _client.get(
      TmdbEndpoints.movieImages(movieId),
      queryParameters: {'include_image_language': 'en,null'},
    );
    return MoviesImages.fromJson(json);
  }

  @override
  Future<MovieVideos> getMovieVideos(int movieId) async {
    final json = await _client.get(TmdbEndpoints.movieVideos(movieId));
    return MovieVideos.fromJson(json);
  }

  @override
  Future<Popular> searchMovies(String query, {int page = 1}) async {
    final json = await _client.get(
      TmdbEndpoints.searchMovie,
      queryParameters: {'query': query, 'page': page, 'include_adult': false},
    );
    return Popular.fromJson(json);
  }

  @override
  Future<Popular> discoverByGenre(int genreId, {int page = 1}) async {
    final json = await _client.get(
      TmdbEndpoints.discoverMovie,
      queryParameters: {
        'with_genres': genreId,
        'page': page,
        'sort_by': 'popularity.desc',
      },
    );
    return Popular.fromJson(json);
  }
}
