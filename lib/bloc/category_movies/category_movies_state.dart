import 'package:equatable/equatable.dart';
import '../../model/movie_summary.dart';

enum MovieCategory { nowPlaying, popular, topRated, upcoming, genre }

enum CategoryMoviesStatus { initial, loading, loaded, error }

class CategoryMoviesState extends Equatable {
  final CategoryMoviesStatus status;
  final List<MovieSummary> movies;
  final int currentPage;
  final int totalPages;
  final bool isLoadingMore;
  final String? errorMessage;

  const CategoryMoviesState({
    this.status = CategoryMoviesStatus.initial,
    this.movies = const [],
    this.currentPage = 1,
    this.totalPages = 1,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  bool get hasReachedMax => currentPage >= totalPages;

  CategoryMoviesState copyWith({
    CategoryMoviesStatus? status,
    List<MovieSummary>? movies,
    int? currentPage,
    int? totalPages,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return CategoryMoviesState(
      status: status ?? this.status,
      movies: movies ?? this.movies,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    movies,
    currentPage,
    totalPages,
    isLoadingMore,
    errorMessage,
  ];
}
