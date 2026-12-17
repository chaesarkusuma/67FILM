import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:reelplay/bloc/category_movies/category_movies_cubit.dart';
import 'package:reelplay/bloc/category_movies/category_movies_state.dart';
import 'package:reelplay/bloc/home/home_cubit.dart';
import 'package:reelplay/bloc/home/home_state.dart';
import 'package:reelplay/bloc/movie_detail/movie_detail_cubit.dart';
import 'package:reelplay/bloc/movie_detail/movie_detail_state.dart';
import 'package:reelplay/bloc/search/search_cubit.dart';
import 'package:reelplay/bloc/search/search_state.dart';
import 'package:reelplay/core/network/tmdb_dio_client.dart';
import 'package:reelplay/model/popular.dart' as pop;
import 'package:reelplay/repository/tmdb_repository.dart';
import '../helpers/test_fixtures.dart';

class MockTmdbRepository extends Mock implements TmdbRepository {}

void main() {
  late MockTmdbRepository mockRepo;

  setUp(() {
    mockRepo = MockTmdbRepository();
  });

  group('HomeCubit', () {
    blocTest<HomeCubit, HomeState>(
      'emits [loading, loaded] when loadHome succeeds',
      build: () {
        when(() => mockRepo.getNowPlaying()).thenAnswer((_) async => sampleNowPlaying);
        when(() => mockRepo.getPopular()).thenAnswer((_) async => samplePopular);
        when(() => mockRepo.getTopRated()).thenAnswer((_) async => sampleTopRated);
        when(() => mockRepo.getUpcoming()).thenAnswer((_) async => sampleUpcoming);
        when(() => mockRepo.getGenres()).thenAnswer((_) async => sampleGenres);
        return HomeCubit(mockRepo);
      },
      act: (cubit) => cubit.loadHome(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        isA<HomeState>()
            .having((s) => s.status, 'status', HomeStatus.loaded)
            .having((s) => s.nowPlaying.length, 'nowPlaying', 1)
            .having((s) => s.popular.length, 'popular', 1)
            .having((s) => s.topRated.length, 'topRated', 1)
            .having((s) => s.upcoming.length, 'upcoming', 1)
            .having((s) => s.genres.length, 'genres', 2),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'emits [loading, error] when loadHome throws TmdbException',
      build: () {
        when(() => mockRepo.getNowPlaying()).thenThrow(
          const TmdbException('Unauthorized: Check your TMDB credentials in .env.', statusCode: 401),
        );
        when(() => mockRepo.getPopular()).thenAnswer((_) async => samplePopular);
        when(() => mockRepo.getTopRated()).thenAnswer((_) async => sampleTopRated);
        when(() => mockRepo.getUpcoming()).thenAnswer((_) async => sampleUpcoming);
        when(() => mockRepo.getGenres()).thenAnswer((_) async => sampleGenres);
        return HomeCubit(mockRepo);
      },
      act: (cubit) => cubit.loadHome(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        const HomeState(
          status: HomeStatus.error,
          errorMessage: 'Unauthorized: Check your TMDB credentials in .env.',
        ),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'selectGenre loads genre movies and toggles off when selected again',
      build: () {
        when(() => mockRepo.discoverByGenre(28)).thenAnswer((_) async => samplePopular);
        return HomeCubit(mockRepo);
      },
      act: (cubit) async {
        await cubit.selectGenre(28);
        await cubit.selectGenre(28);
      },
      expect: () => [
        const HomeState(selectedGenreId: 28, isLoadingGenre: true),
        isA<HomeState>()
            .having((s) => s.selectedGenreId, 'selectedGenreId', 28)
            .having((s) => s.isLoadingGenre, 'isLoadingGenre', false)
            .having((s) => s.genreMovies.length, 'genreMovies', 1),
        const HomeState(selectedGenreId: null, isLoadingGenre: false, genreMovies: []),
      ],
    );
  });

  group('MovieDetailCubit', () {
    blocTest<MovieDetailCubit, MovieDetailState>(
      'emits [loading, loaded] with primaryTrailer when loadMovieDetail succeeds',
      build: () {
        when(() => mockRepo.getMovieDetails(101)).thenAnswer((_) async => sampleMovieDetails);
        when(() => mockRepo.getMovieImages(101)).thenAnswer((_) async => sampleMovieImages);
        when(() => mockRepo.getMovieVideos(101)).thenAnswer((_) async => sampleMovieVideos);
        return MovieDetailCubit(mockRepo);
      },
      act: (cubit) => cubit.loadMovieDetail(101),
      expect: () => [
        const MovieDetailState(status: MovieDetailStatus.loading),
        isA<MovieDetailState>()
            .having((s) => s.status, 'status', MovieDetailStatus.loaded)
            .having((s) => s.details?.title, 'title', 'Interstellar Odyssey')
            .having((s) => s.primaryTrailer?.key, 'trailerKey', 'dQw4w9WgXcQ'),
      ],
    );
  });

  group('SearchCubit', () {
    blocTest<SearchCubit, SearchState>(
      'emits [loading, loaded] for matching query and resets on clear',
      build: () {
        when(() => mockRepo.searchMovies('neon')).thenAnswer((_) async => samplePopular);
        return SearchCubit(mockRepo);
      },
      act: (cubit) async {
        await cubit.search('neon');
        cubit.clear();
      },
      expect: () => [
        const SearchState(status: SearchStatus.loading, query: 'neon'),
        isA<SearchState>()
            .having((s) => s.status, 'status', SearchStatus.loaded)
            .having((s) => s.results.length, 'results', 1),
        const SearchState(status: SearchStatus.initial, query: ''),
      ],
    );

    blocTest<SearchCubit, SearchState>(
      'emits [loading, empty] when search returns no movies',
      build: () {
        when(() => mockRepo.searchMovies('unknown')).thenAnswer(
          (_) async => pop.Popular(page: 1, results: const [], totalPages: 1, totalResults: 0),
        );
        return SearchCubit(mockRepo);
      },
      act: (cubit) => cubit.search('unknown'),
      expect: () => [
        const SearchState(status: SearchStatus.loading, query: 'unknown'),
        const SearchState(status: SearchStatus.empty, query: 'unknown', results: []),
      ],
    );
  });

  group('CategoryMoviesCubit', () {
    blocTest<CategoryMoviesCubit, CategoryMoviesState>(
      'loads initial page and appends page 2 on loadMore',
      build: () {
        when(() => mockRepo.getPopular(page: 1)).thenAnswer((_) async => samplePopular);
        when(() => mockRepo.getPopular(page: 2)).thenAnswer((_) async => samplePopular);
        return CategoryMoviesCubit(
          repository: mockRepo,
          category: MovieCategory.popular,
        );
      },
      act: (cubit) async {
        await cubit.loadInitial();
        await cubit.loadMore();
      },
      expect: () => [
        const CategoryMoviesState(status: CategoryMoviesStatus.loading),
        isA<CategoryMoviesState>()
            .having((s) => s.status, 'status', CategoryMoviesStatus.loaded)
            .having((s) => s.movies.length, 'count', 1)
            .having((s) => s.currentPage, 'page', 1),
        isA<CategoryMoviesState>().having((s) => s.isLoadingMore, 'loadingMore', true),
        isA<CategoryMoviesState>()
            .having((s) => s.movies.length, 'count', 2)
            .having((s) => s.currentPage, 'page', 2)
            .having((s) => s.isLoadingMore, 'loadingMore', false),
      ],
    );
  });
}
