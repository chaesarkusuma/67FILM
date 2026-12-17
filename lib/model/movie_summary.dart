import 'package:equatable/equatable.dart';
import 'now_playing.dart' as np;
import 'popular.dart' as pop;
import 'top_rated.dart' as tr;
import 'upcoming.dart' as up;

/// Unified movie summary model bridging the TMDB list models
/// (`NowPlaying`, `Popular`, `TopRated`, `Upcoming`) for shared UI components.
class MovieSummary extends Equatable {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final double voteAverage;
  final int voteCount;
  final DateTime releaseDate;
  final List<int> genreIds;
  final double popularity;

  const MovieSummary({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.voteCount,
    required this.releaseDate,
    required this.genreIds,
    required this.popularity,
  });

  factory MovieSummary.fromNowPlaying(np.Result r) => MovieSummary(
    id: r.id,
    title: r.title,
    overview: r.overview,
    posterPath: r.posterPath,
    backdropPath: r.backdropPath,
    voteAverage: r.voteAverage,
    voteCount: r.voteCount,
    releaseDate: r.releaseDate,
    genreIds: r.genreIds,
    popularity: r.popularity,
  );

  factory MovieSummary.fromPopular(pop.Result r) => MovieSummary(
    id: r.id,
    title: r.title,
    overview: r.overview,
    posterPath: r.posterPath,
    backdropPath: r.backdropPath ?? '',
    voteAverage: r.voteAverage,
    voteCount: r.voteCount,
    releaseDate: r.releaseDate,
    genreIds: r.genreIds,
    popularity: r.popularity,
  );

  factory MovieSummary.fromTopRated(tr.Result r) => MovieSummary(
    id: r.id,
    title: r.title,
    overview: r.overview,
    posterPath: r.posterPath,
    backdropPath: r.backdropPath,
    voteAverage: r.voteAverage,
    voteCount: r.voteCount,
    releaseDate: r.releaseDate,
    genreIds: r.genreIds,
    popularity: r.popularity,
  );

  factory MovieSummary.fromUpcoming(up.Result r) => MovieSummary(
    id: r.id,
    title: r.title,
    overview: r.overview,
    posterPath: r.posterPath,
    backdropPath: r.backdropPath,
    voteAverage: r.voteAverage,
    voteCount: r.voteCount,
    releaseDate: r.releaseDate,
    genreIds: r.genreIds,
    popularity: r.popularity,
  );

  String get releaseYear =>
      releaseDate.year > 1970 ? releaseDate.year.toString() : 'TBA';

  @override
  List<Object?> get props => [
    id,
    title,
    overview,
    posterPath,
    backdropPath,
    voteAverage,
    voteCount,
    releaseDate,
    genreIds,
    popularity,
  ];
}
