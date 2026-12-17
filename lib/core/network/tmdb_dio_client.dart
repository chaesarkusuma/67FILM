import 'package:dio/dio.dart';
import '../config/env_config.dart';
import '../constants/tmdb_endpoints.dart';

class TmdbException implements Exception {
  final String message;
  final int? statusCode;

  const TmdbException(this.message, {this.statusCode});

  @override
  String toString() => 'TmdbException($statusCode): $message';
}

class TmdbDioClient {
  final Dio dio;

  TmdbDioClient({Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: TmdbEndpoints.baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          ) {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = EnvConfig.tmdbReadAccessToken;
          final apiKey = EnvConfig.tmdbApiKey;

          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else if (apiKey.isNotEmpty) {
            options.queryParameters['api_key'] = apiKey;
          }

          options.queryParameters.putIfAbsent('language', () => 'en-US');
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      }
      throw const TmdbException('Unexpected response format from TMDB.');
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  TmdbException _mapDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String message = 'Network error occurred. Please try again.';

    if (data is Map<String, dynamic> && data['status_message'] is String) {
      message = data['status_message'] as String;
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      message = 'Connection timed out. Please check your internet connection.';
    } else if (e.type == DioExceptionType.connectionError) {
      message = 'No internet connection. Please check your network.';
    } else if (statusCode == 401) {
      message = 'Unauthorized: Check your TMDB credentials in .env.';
    } else if (statusCode == 404) {
      message = 'Requested movie resource was not found.';
    }

    return TmdbException(message, statusCode: statusCode);
  }
}
