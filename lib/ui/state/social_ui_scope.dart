import 'package:flutter/material.dart';
import '../../model/movie_summary.dart';

/// UI-only entry for user-submitted reviews and ratings on a movie.
class UserMovieReview {
  final MovieSummary movie;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const UserMovieReview({
    required this.movie,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });
}

/// Pure UI state controller for watchlist toggles and local social interactions.
/// Wraps dynamic TMDB [MovieSummary] objects without altering backend/bloc logic.
class SocialUiController extends ChangeNotifier {
  final Map<int, MovieSummary> _watchlist = {};
  final List<UserMovieReview> _reviews = [];

  List<MovieSummary> get watchlist => _watchlist.values.toList(growable: false);

  List<UserMovieReview> get reviews => List.unmodifiable(_reviews);

  bool isInWatchlist(int movieId) => _watchlist.containsKey(movieId);

  void toggleWatchlist(MovieSummary movie) {
    if (_watchlist.containsKey(movie.id)) {
      _watchlist.remove(movie.id);
    } else {
      _watchlist[movie.id] = movie;
    }
    notifyListeners();
  }

  List<UserMovieReview> reviewsForMovie(int movieId) {
    return _reviews.where((r) => r.movie.id == movieId).toList(growable: false);
  }

  void addReview({
    required MovieSummary movie,
    required double rating,
    required String comment,
  }) {
    _reviews.insert(
      0,
      UserMovieReview(
        movie: movie,
        rating: rating.clamp(0.5, 5.0),
        comment: comment.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }
}

class SocialUiScope extends InheritedNotifier<SocialUiController> {
  const SocialUiScope({
    super.key,
    required SocialUiController controller,
    required super.child,
  }) : super(notifier: controller);

  static SocialUiController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SocialUiScope>()
        ?.notifier;
  }
}

class SocialUiProvider extends StatefulWidget {
  final Widget child;

  const SocialUiProvider({super.key, required this.child});

  @override
  State<SocialUiProvider> createState() => _SocialUiProviderState();
}

class _SocialUiProviderState extends State<SocialUiProvider> {
  final SocialUiController _controller = SocialUiController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SocialUiScope(controller: _controller, child: widget.child);
  }
}
