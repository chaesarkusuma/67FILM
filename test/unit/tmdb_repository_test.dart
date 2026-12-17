import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:reelplay/core/constants/tmdb_endpoints.dart';
import 'package:reelplay/core/network/tmdb_dio_client.dart';
import 'package:reelplay/repository/tmdb_repository.dart';

class MockTmdbDioClient extends Mock implements TmdbDioClient {}

void main() {
  late MockTmdbDioClient mockClient;
  late TmdbRepositoryImpl repository;

  setUp(() {
    mockClient = MockTmdbDioClient();
    repository = TmdbRepositoryImpl(mockClient);
  });

  group('TmdbRepositoryImpl', () {
    test('getNowPlaying calls /movie/now_playing and parses NowPlaying', () async {
      when(
        () => mockClient.get(
          TmdbEndpoints.nowPlaying,
          queryParameters: {'page': 1},
        ),
      ).thenAnswer(
        (_) async => {
          'page': 1,
          'total_pages': 1,
          'total_results': 1,
          'results': [
            {'id': 1, 'title': 'Movie A', 'release_date': '2026-01-01'},
          ],
        },
      );

      final result = await repository.getNowPlaying();
      expect(result.results.first.title, 'Movie A');
      verify(
        () => mockClient.get(
          TmdbEndpoints.nowPlaying,
          queryParameters: {'page': 1},
        ),
      ).called(1);
    });

    test('getPopular calls /movie/popular and parses Popular', () async {
      when(
        () => mockClient.get(
          TmdbEndpoints.popular,
          queryParameters: {'page': 1},
        ),
      ).thenAnswer(
        (_) async => {
          'page': 1,
          'total_pages': 1,
          'total_results': 1,
          'results': [
            {'id': 2, 'title': 'Popular B', 'release_date': '2026-02-01'},
          ],
        },
      );

      final result = await repository.getPopular();
      expect(result.results.first.title, 'Popular B');
    });

    test('getTopRated calls /movie/top_rated', () async {
      when(
        () => mockClient.get(
          TmdbEndpoints.topRated,
          queryParameters: {'page': 1},
        ),
      ).thenAnswer(
        (_) async => {
          'page': 1,
          'total_pages': 1,
          'total_results': 1,
          'results': [
            {'id': 3, 'title': 'Top C', 'release_date': '2020-05-05'},
          ],
        },
      );

      final result = await repository.getTopRated();
      expect(result.results.first.title, 'Top C');
    });

    test('getUpcoming calls /movie/upcoming', () async {
      when(
        () => mockClient.get(
          TmdbEndpoints.upcoming,
          queryParameters: {'page': 1},
        ),
      ).thenAnswer(
        (_) async => {
          'page': 1,
          'total_pages': 1,
          'total_results': 1,
          'results': [
            {'id': 4, 'title': 'Upcoming D', 'release_date': '2027-01-01'},
          ],
        },
      );

      final result = await repository.getUpcoming();
      expect(result.results.first.title, 'Upcoming D');
    });

    test('getGenres calls /genre/movie/list', () async {
      when(() => mockClient.get(TmdbEndpoints.movieGenres)).thenAnswer(
        (_) async => {
          'genres': [
            {'id': 28, 'name': 'Action'},
          ],
        },
      );

      final result = await repository.getGenres();
      expect(result.genres.first.name, 'Action');
    });

    test('getMovieDetails, getMovieImages, getMovieVideos call detail endpoints', () async {
      when(() => mockClient.get(TmdbEndpoints.movieDetails(101))).thenAnswer(
        (_) async => {'id': 101, 'title': 'Detail Film'},
      );
      when(
        () => mockClient.get(
          TmdbEndpoints.movieImages(101),
          queryParameters: {'include_image_language': 'en,null'},
        ),
      ).thenAnswer(
        (_) async => {'id': 101, 'backdrops': [], 'logos': [], 'posters': []},
      );
      when(() => mockClient.get(TmdbEndpoints.movieVideos(101))).thenAnswer(
        (_) async => {'id': 101, 'results': []},
      );

      final details = await repository.getMovieDetails(101);
      final images = await repository.getMovieImages(101);
      final videos = await repository.getMovieVideos(101);

      expect(details.title, 'Detail Film');
      expect(images.id, 101);
      expect(videos.id, 101);
    });

    test('searchMovies & discoverByGenre pass expected query params', () async {
      when(
        () => mockClient.get(
          TmdbEndpoints.searchMovie,
          queryParameters: {'query': 'dune', 'page': 1, 'include_adult': false},
        ),
      ).thenAnswer(
        (_) async => {'page': 1, 'total_pages': 1, 'total_results': 0, 'results': []},
      );
      when(
        () => mockClient.get(
          TmdbEndpoints.discoverMovie,
          queryParameters: {
            'with_genres': 28,
            'page': 1,
            'sort_by': 'popularity.desc',
          },
        ),
      ).thenAnswer(
        (_) async => {'page': 1, 'total_pages': 1, 'total_results': 0, 'results': []},
      );

      final searchRes = await repository.searchMovies('dune');
      final genreRes = await repository.discoverByGenre(28);
      expect(searchRes.results, isEmpty);
      expect(genreRes.results, isEmpty);
    });
  });
}
