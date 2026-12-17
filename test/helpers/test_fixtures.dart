import 'package:reelplay/model/movie.dart' as ml;
import 'package:reelplay/model/movie_images.dart';
import 'package:reelplay/model/movie_videos.dart' as mv;
import 'package:reelplay/model/movies_details.dart' as md;
import 'package:reelplay/model/now_playing.dart' as np;
import 'package:reelplay/model/popular.dart' as pop;
import 'package:reelplay/model/top_rated.dart' as tr;
import 'package:reelplay/model/upcoming.dart' as up;

final sampleNowPlaying = np.NowPlaying(
  dates: np.Dates(
    maximum: DateTime(2026, 12, 1),
    minimum: DateTime(2026, 11, 1),
  ),
  page: 1,
  totalPages: 2,
  totalResults: 20,
  results: [
    np.Result(
      adult: false,
      backdropPath: '',
      genreIds: const [28, 878],
      id: 101,
      title: 'Interstellar Odyssey',
      originalLanguage: 'en',
      originalTitle: 'Interstellar Odyssey',
      overview: 'A thrilling journey across galaxies.',
      popularity: 120.5,
      posterPath: '',
      releaseDate: DateTime(2026, 11, 15),
      softcore: false,
      video: false,
      voteAverage: 8.6,
      voteCount: 1500,
    ),
  ],
);

final samplePopular = pop.Popular(
  page: 1,
  totalPages: 2,
  totalResults: 20,
  results: [
    pop.Result(
      adult: false,
      backdropPath: '',
      genreIds: const [28],
      id: 102,
      title: 'Neon Horizon',
      originalLanguage: 'en',
      originalTitle: 'Neon Horizon',
      overview: 'Cyberpunk action in Neo Tokyo.',
      popularity: 200.0,
      posterPath: '',
      releaseDate: DateTime(2026, 10, 1),
      softcore: false,
      video: false,
      voteAverage: 8.1,
      voteCount: 980,
    ),
  ],
);

final sampleTopRated = tr.TopRated(
  page: 1,
  totalPages: 1,
  totalResults: 1,
  results: [
    tr.Result(
      adult: false,
      backdropPath: '',
      genreIds: const [18],
      id: 103,
      title: 'The Grand Cinema',
      originalLanguage: 'en',
      originalTitle: 'The Grand Cinema',
      overview: 'A timeless masterpiece.',
      popularity: 95.0,
      posterPath: '',
      releaseDate: DateTime(1994, 9, 23),
      softcore: false,
      video: false,
      voteAverage: 9.3,
      voteCount: 25000,
    ),
  ],
);

final sampleUpcoming = up.Upcoming(
  dates: up.Dates(
    maximum: DateTime(2027, 1, 15),
    minimum: DateTime(2026, 12, 1),
  ),
  page: 1,
  totalPages: 1,
  totalResults: 1,
  results: [
    up.Result(
      adult: false,
      backdropPath: '',
      genreIds: const [12],
      id: 104,
      title: 'Chronos Awakening',
      originalLanguage: up.OriginalLanguage.EN,
      originalTitle: 'Chronos Awakening',
      overview: 'Time bends for no one.',
      popularity: 80.0,
      posterPath: '',
      releaseDate: DateTime(2026, 12, 20),
      softcore: false,
      video: false,
      voteAverage: 7.9,
      voteCount: 120,
    ),
  ],
);

final sampleGenres = ml.MovieList(
  genres: [
    ml.Genre(id: 28, name: 'Action'),
    ml.Genre(id: 878, name: 'Sci-Fi'),
  ],
);

final sampleMovieDetails = md.MoviesDetails(
  adult: false,
  backdropPath: '',
  belongsToCollection: null,
  budget: 165000000,
  genres: [md.Genre(id: 28, name: 'Action'), md.Genre(id: 878, name: 'Sci-Fi')],
  homepage: 'https://example.com',
  id: 101,
  imdbId: 'tt1234567',
  originCountry: const ['US'],
  originalLanguage: 'en',
  originalTitle: 'Interstellar Odyssey',
  overview: 'A thrilling journey across galaxies.',
  popularity: 120.5,
  posterPath: '',
  productionCompanies: [
    md.ProductionCompany(
      id: 1,
      logoPath: '',
      name: 'ReelPlay Studios',
      originCountry: 'US',
    ),
  ],
  productionCountries: [
    md.ProductionCountry(iso31661: 'US', name: 'United States of America'),
  ],
  releaseDate: DateTime(2026, 11, 15),
  revenue: 677000000,
  runtime: 148,
  softcore: false,
  spokenLanguages: [
    md.SpokenLanguage(englishName: 'English', iso6391: 'en', name: 'English'),
  ],
  status: 'Released',
  tagline: 'Beyond the stars lies destiny.',
  title: 'Interstellar Odyssey',
  video: false,
  voteAverage: 8.6,
  voteCount: 1500,
);

final sampleMovieImages = MoviesImages(
  id: 101,
  backdrops: [
    Backdrop(
      aspectRatio: 1.77,
      height: 1080,
      iso31661: 'US',
      iso6391: 'en',
      filePath: '',
      voteAverage: 5.5,
      voteCount: 10,
      width: 1920,
    ),
  ],
  logos: const [],
  posters: const [],
);

final sampleMovieVideos = mv.MovieVideos(
  id: 101,
  results: [
    mv.Result(
      iso6391: mv.Iso6391.EN,
      iso31661: mv.Iso31661.US,
      name: 'Official Trailer',
      key: 'dQw4w9WgXcQ',
      site: mv.Site.YOU_TUBE,
      size: 1080,
      type: mv.Type.TRAILER,
      official: true,
      id: 'vid1',
      publishedAt: DateTime(2026, 10, 1),
    ),
  ],
);
