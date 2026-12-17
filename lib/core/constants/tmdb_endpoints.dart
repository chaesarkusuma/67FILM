class TmdbEndpoints {
  TmdbEndpoints._();

  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p';

  // Movie list endpoints
  static const String nowPlaying = '/movie/now_playing';
  static const String popular = '/movie/popular';
  static const String topRated = '/movie/top_rated';
  static const String upcoming = '/movie/upcoming';

  // Genre & discovery endpoints
  static const String movieGenres = '/genre/movie/list';
  static const String searchMovie = '/search/movie';
  static const String discoverMovie = '/discover/movie';

  // Movie detail endpoints
  static String movieDetails(int movieId) => '/movie/$movieId';
  static String movieImages(int movieId) => '/movie/$movieId/images';
  static String movieVideos(int movieId) => '/movie/$movieId/videos';

  // Image helpers
  static String posterUrl(String? path, {String size = 'w500'}) {
    if (path == null || path.isEmpty) return '';
    return '$imageBaseUrl/$size$path';
  }

  static String backdropUrl(String? path, {String size = 'w780'}) {
    if (path == null || path.isEmpty) return '';
    return '$imageBaseUrl/$size$path';
  }

  static String originalImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    return '$imageBaseUrl/original$path';
  }

  static String youtubeThumbnail(String key) =>
      'https://img.youtube.com/vi/$key/hqdefault.jpg';

  static String youtubeWatchUrl(String key) =>
      'https://www.youtube.com/watch?v=$key';
}
