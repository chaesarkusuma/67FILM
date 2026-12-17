import 'package:equatable/equatable.dart';
import '../../model/movie.dart';
import '../../model/movie_summary.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<MovieSummary> nowPlaying;
  final List<MovieSummary> popular;
  final List<MovieSummary> topRated;
  final List<MovieSummary> upcoming;
  final List<Genre> genres;
  final int? selectedGenreId;
  final List<MovieSummary> genreMovies;
  final bool isLoadingGenre;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.nowPlaying = const [],
    this.popular = const [],
    this.topRated = const [],
    this.upcoming = const [],
    this.genres = const [],
    this.selectedGenreId,
    this.genreMovies = const [],
    this.isLoadingGenre = false,
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    List<MovieSummary>? nowPlaying,
    List<MovieSummary>? popular,
    List<MovieSummary>? topRated,
    List<MovieSummary>? upcoming,
    List<Genre>? genres,
    int? selectedGenreId,
    bool clearSelectedGenre = false,
    List<MovieSummary>? genreMovies,
    bool? isLoadingGenre,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      nowPlaying: nowPlaying ?? this.nowPlaying,
      popular: popular ?? this.popular,
      topRated: topRated ?? this.topRated,
      upcoming: upcoming ?? this.upcoming,
      genres: genres ?? this.genres,
      selectedGenreId: clearSelectedGenre
          ? null
          : (selectedGenreId ?? this.selectedGenreId),
      genreMovies: genreMovies ?? this.genreMovies,
      isLoadingGenre: isLoadingGenre ?? this.isLoadingGenre,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    nowPlaying,
    popular,
    topRated,
    upcoming,
    genres,
    selectedGenreId,
    genreMovies,
    isLoadingGenre,
    errorMessage,
  ];
}
