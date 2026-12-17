import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/search/search_cubit.dart';
import '../../bloc/search/search_state.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../repository/tmdb_repository.dart';
import '../widgets/error_view.dart';
import '../widgets/movie_poster_card.dart';
import 'movie_detail_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SearchCubit(context.read<TmdbRepository>()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discover & Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                setState(() {});
                context.read<SearchCubit>().onQueryChanged(value);
              },
              onSubmitted: (value) =>
                  context.read<SearchCubit>().search(value),
              decoration: InputDecoration(
                hintText: 'Search movies by title...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _controller.clear();
                          setState(() {});
                          context.read<SearchCubit>().clear();
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<SearchCubit, SearchState>(
              builder: (context, state) {
                switch (state.status) {
                  case SearchStatus.initial:
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.movie_filter_rounded,
                            size: 64,
                            color: ReelPlayTheme.textMuted.withValues(
                              alpha: 0.6,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Find your next favorite film',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Type a movie title above to search TMDB',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  case SearchStatus.loading:
                    return const Center(
                      child: CircularProgressIndicator(
                        color: ReelPlayTheme.primaryRed,
                      ),
                    );
                  case SearchStatus.empty:
                    return Center(
                      child: Text(
                        'No movies found for "${state.query}".',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  case SearchStatus.error:
                    return ErrorView(
                      message: state.errorMessage ?? 'Search failed.',
                      onRetry: () =>
                          context.read<SearchCubit>().search(state.query),
                    );
                  case SearchStatus.loaded:
                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.58,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 16,
                          ),
                      itemCount: state.results.length,
                      itemBuilder: (context, index) {
                        final movie = state.results[index];
                        return MoviePosterCard(
                          movie: movie,
                          width: double.infinity,
                          height: 225,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MovieDetailScreen(
                                movieId: movie.id,
                                initialTitle: movie.title,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
