import 'package:equatable/equatable.dart';
import '../../model/movie_images.dart';
import '../../model/movie_videos.dart' as mv;
import '../../model/movies_details.dart';

enum MovieDetailStatus { initial, loading, loaded, error }

class MovieDetailState extends Equatable {
  final MovieDetailStatus status;
  final MoviesDetails? details;
  final MoviesImages? images;
  final mv.MovieVideos? videos;
  final String? errorMessage;

  const MovieDetailState({
    this.status = MovieDetailStatus.initial,
    this.details,
    this.images,
    this.videos,
    this.errorMessage,
  });

  mv.Result? get primaryTrailer {
    final list = videos?.results ?? [];
    if (list.isEmpty) return null;
    final youtubeVideos = list.where((v) => v.site == mv.Site.YOU_TUBE);
    if (youtubeVideos.isEmpty) return null;

    return youtubeVideos.firstWhere(
      (v) => v.type == mv.Type.TRAILER && v.official,
      orElse: () => youtubeVideos.firstWhere(
        (v) => v.type == mv.Type.TRAILER,
        orElse: () => youtubeVideos.firstWhere(
          (v) => v.type == mv.Type.TEASER,
          orElse: () => youtubeVideos.first,
        ),
      ),
    );
  }

  MovieDetailState copyWith({
    MovieDetailStatus? status,
    MoviesDetails? details,
    MoviesImages? images,
    mv.MovieVideos? videos,
    String? errorMessage,
  }) {
    return MovieDetailState(
      status: status ?? this.status,
      details: details ?? this.details,
      images: images ?? this.images,
      videos: videos ?? this.videos,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, details, images, videos, errorMessage];
}
