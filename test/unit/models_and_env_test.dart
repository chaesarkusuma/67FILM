import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelplay/core/config/env_config.dart';
import 'package:reelplay/model/movie_videos.dart' as mv;
import 'package:reelplay/model/movies_details.dart' as md;
import 'package:reelplay/model/upcoming.dart' as up;

void main() {
  group('EnvConfig', () {
    test('reads TMDB credentials from dotenv without hardcoding', () {
      dotenv.loadFromString(
        envString: '''
TMDB_READ_ACCES_TOKEN=sample_token_value
TMDB_API_KEY= sample_api_key_value
''',
      );

      expect(EnvConfig.tmdbReadAccessToken, 'sample_token_value');
      expect(EnvConfig.tmdbApiKey, 'sample_api_key_value');
      expect(EnvConfig.hasCredentials, isTrue);
    });
  });

  group('Hardened TMDB Models', () {
    test('Upcoming.fromJson handles unknown language and null paths safely', () {
      final json = {
        'page': 1,
        'total_pages': 1,
        'total_results': 1,
        'results': [
          {
            'id': 99,
            'title': 'Spirited Film',
            'original_language': 'ja',
            'backdrop_path': null,
            'poster_path': null,
            'release_date': '',
            'genre_ids': [16],
            'vote_average': 8,
            'vote_count': 100,
          },
        ],
      };

      final upcoming = up.Upcoming.fromJson(json);
      expect(upcoming.results, hasLength(1));
      expect(upcoming.results.first.title, 'Spirited Film');
      expect(upcoming.results.first.originalLanguage, up.OriginalLanguage.EN);
      expect(upcoming.results.first.posterPath, '');
    });

    test('MoviesDetails.fromJson handles null belongsToCollection & logoPath', () {
      final json = {
        'id': 550,
        'title': 'Fight Club',
        'belongs_to_collection': null,
        'backdrop_path': null,
        'poster_path': '/poster.jpg',
        'homepage': null,
        'imdb_id': null,
        'tagline': null,
        'release_date': '1999-10-15',
        'runtime': 139,
        'budget': 63000000,
        'revenue': 100853753,
        'vote_average': 8.4,
        'vote_count': 26000,
        'production_companies': [
          {'id': 1, 'logo_path': null, 'name': 'Fox 2000', 'origin_country': 'US'},
        ],
      };

      final details = md.MoviesDetails.fromJson(json);
      expect(details.belongsToCollection, isNull);
      expect(details.backdropPath, '');
      expect(details.productionCompanies.first.logoPath, '');
      expect(details.runtime, 139);
    });

    test('MovieVideos.fromJson handles Teaser and unknown types safely', () {
      final json = {
        'id': 550,
        'results': [
          {
            'id': 'v1',
            'key': 'abc123',
            'name': 'Teaser 1',
            'site': 'YouTube',
            'type': 'Teaser',
            'official': true,
            'iso_639_1': 'fr',
            'iso_3166_1': 'FR',
            'size': 1080,
            'published_at': '2026-01-01T00:00:00.000Z',
          },
          {
            'id': 'v2',
            'key': 'xyz789',
            'name': 'Bloopers',
            'site': 'YouTube',
            'type': 'Bloopers',
            'official': false,
          },
        ],
      };

      final videos = mv.MovieVideos.fromJson(json);
      expect(videos.results, hasLength(2));
      expect(videos.results[0].type, mv.Type.TEASER);
      expect(videos.results[1].type, mv.Type.OTHER);
    });
  });
}
