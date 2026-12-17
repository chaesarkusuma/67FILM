import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads TMDB credentials strictly from `.env` via `flutter_dotenv`.
/// Never hardcode API keys or tokens in source code.
class EnvConfig {
  EnvConfig._();

  static String get tmdbReadAccessToken {
    if (!dotenv.isInitialized) return '';
    final primary = dotenv.env['TMDB_READ_ACCES_TOKEN'] ?? '';
    final fallback = dotenv.env['TMDB_READ_ACCESS_TOKEN'] ?? '';
    return (primary.isNotEmpty ? primary : fallback).trim();
  }

  static String get tmdbApiKey {
    if (!dotenv.isInitialized) return '';
    return (dotenv.env['TMDB_API_KEY'] ?? '').trim();
  }

  static bool get hasCredentials =>
      tmdbReadAccessToken.isNotEmpty || tmdbApiKey.isNotEmpty;
}
