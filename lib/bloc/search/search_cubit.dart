import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/network/tmdb_dio_client.dart';
import '../../model/movie_summary.dart';
import '../../repository/tmdb_repository.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final TmdbRepository _repository;
  Timer? _debounce;

  SearchCubit(this._repository) : super(const SearchState());

  void onQueryChanged(String query) {
    _debounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(const SearchState(status: SearchStatus.initial, query: ''));
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 400), () {
      search(trimmed);
    });
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(const SearchState(status: SearchStatus.initial, query: ''));
      return;
    }

    emit(
      state.copyWith(
        status: SearchStatus.loading,
        query: trimmed,
        errorMessage: null,
      ),
    );

    try {
      final response = await _repository.searchMovies(trimmed);
      final movies = response.results.map(MovieSummary.fromPopular).toList();
      if (movies.isEmpty) {
        emit(
          state.copyWith(
            status: SearchStatus.empty,
            results: const [],
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: SearchStatus.loaded,
            results: movies,
          ),
        );
      }
    } on TmdbException catch (e) {
      emit(
        state.copyWith(
          status: SearchStatus.error,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SearchStatus.error,
          errorMessage: 'Failed to search movies.',
        ),
      );
    }
  }

  void clear() {
    _debounce?.cancel();
    emit(const SearchState(status: SearchStatus.initial, query: ''));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
