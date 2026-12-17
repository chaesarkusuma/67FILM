import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:reelplay/core/network/tmdb_dio_client.dart';
import 'package:reelplay/main.dart';
import 'package:reelplay/model/popular.dart' as pop;
import 'package:reelplay/repository/tmdb_repository.dart';
import 'helpers/test_fixtures.dart';

class MockTmdbRepository extends Mock implements TmdbRepository {}

void main() {
  late MockTmdbRepository mockRepo;

  setUp(() {
    mockRepo = MockTmdbRepository();
    when(() => mockRepo.getNowPlaying()).thenAnswer((_) async => sampleNowPlaying);
    when(() => mockRepo.getPopular()).thenAnswer((_) async => samplePopular);
    when(() => mockRepo.getTopRated()).thenAnswer((_) async => sampleTopRated);
    when(() => mockRepo.getUpcoming()).thenAnswer((_) async => sampleUpcoming);
    when(() => mockRepo.getGenres()).thenAnswer((_) async => sampleGenres);
    when(
      () => mockRepo.getMovieDetails(any()),
    ).thenAnswer((_) async => sampleMovieDetails);
    when(
      () => mockRepo.getMovieImages(any()),
    ).thenAnswer((_) async => sampleMovieImages);
    when(
      () => mockRepo.getMovieVideos(any()),
    ).thenAnswer((_) async => sampleMovieVideos);
  });

  testWidgets('69FILM home screen displays branding, social sections, and catalog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(ReelPlayApp(repository: mockRepo));
    await tester.pumpAndSettle();

    expect(find.text('69FILM'), findsOneWidget);
    expect(find.text('INTERSTELLAR ODYSSEY'), findsOneWidget);
    expect(find.text('Popular this week'), findsWidgets);
    expect(find.text('Rated by'), findsOneWidget);
    expect(find.text('Add to watchlist'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Lists'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('My box'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text("Friend's box"),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text("Friend's box"), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recent activity'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recent activity'), findsOneWidget);
    expect(find.text('Latest rating'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Popular'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('Now Playing'), findsOneWidget);
    expect(find.text('Popular'), findsOneWidget);
    expect(find.text('Neon Horizon'), findsWidgets);
  });

  testWidgets('Add to watchlist updates My box tab and hero state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(ReelPlayApp(repository: mockRepo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add to watchlist'));
    await tester.pumpAndSettle();

    expect(find.text('In watchlist'), findsOneWidget);

    await tester.tap(find.text('My box'));
    await tester.pumpAndSettle();

    expect(find.text('Saved to Watchlist'), findsOneWidget);
    expect(find.text('Interstellar Odyssey'), findsWidgets);
  });

  testWidgets('Tapping hero title navigates to MovieDetailScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(ReelPlayApp(repository: mockRepo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('INTERSTELLAR ODYSSEY'));
    await tester.pumpAndSettle();

    expect(find.text('Watch Trailer'), findsOneWidget);
    expect(find.text('Synopsis'), findsOneWidget);
    expect(find.text('"Beyond the stars lies destiny."'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('ReelPlay Studios'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ReelPlay Studios'), findsOneWidget);
  });

  testWidgets('HomeScreen shows ErrorView and retries on tap', (
    WidgetTester tester,
  ) async {
    var shouldFail = true;
    when(() => mockRepo.getNowPlaying()).thenAnswer((_) async {
      if (shouldFail) {
        throw const TmdbException('Network unavailable');
      }
      return sampleNowPlaying;
    });

    await tester.pumpWidget(ReelPlayApp(repository: mockRepo));
    await tester.pumpAndSettle();

    expect(find.text('Something Went Wrong'), findsOneWidget);
    expect(find.text('Network unavailable'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.text('69FILM'), findsOneWidget);
    expect(find.text('INTERSTELLAR ODYSSEY'), findsOneWidget);
  });

  testWidgets('Search tab searches and renders movie results', (
    WidgetTester tester,
  ) async {
    when(() => mockRepo.searchMovies('neon')).thenAnswer((_) async => samplePopular);
    when(() => mockRepo.searchMovies('none')).thenAnswer(
      (_) async => pop.Popular(page: 1, results: const [], totalPages: 1, totalResults: 0),
    );

    await tester.pumpWidget(ReelPlayApp(repository: mockRepo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Discover & Search'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'neon');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(find.text('Neon Horizon'), findsWidgets);
  });

  testWidgets('Category tabs, Reviews sheet, and "+" quick log modal work', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(ReelPlayApp(repository: mockRepo));
    await tester.pumpAndSettle();

    // Open Reviews modal from hero button
    await tester.tap(find.text('Reviews').first);
    await tester.pumpAndSettle();
    expect(find.text('Add your review'), findsOneWidget);
    await tester.tap(find.text('Post Review'));
    await tester.pumpAndSettle();

    // Switch category tabs (Lists, Journal, Today)
    await tester.tap(find.text('Lists'));
    await tester.pumpAndSettle();
    expect(find.text('Action'), findsOneWidget);

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.textContaining('SPOTLIGHT'), findsWidgets);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();

    // Open center "+" quick log sheet
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Log a Film to 69FILM'), findsOneWidget);
    await tester.tap(find.text('Save Log'));
    await tester.pumpAndSettle();

    // Open Activity tab
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Your Recent Logs'), findsOneWidget);
  });
}
