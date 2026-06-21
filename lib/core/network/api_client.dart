import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../constants/app_constants.dart';
import '../error/exceptions.dart';
import '../storage/secure_storage.dart';
import 'token_interceptor.dart';

/// Wraps a configured [Dio] instance and exposes typed helpers that translate
/// transport errors into the app's [Exception] hierarchy.
class ApiClient {
  ApiClient({
    required SecureStorage secureStorage,
    required Future<void> Function() onSessionExpired,
  }) {
    final options = BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      contentType: 'application/json',
      headers: {'Accept': 'application/json'},
    );

    _dio = Dio(options);
    // A bare Dio (no auth interceptor) used for token refresh + retries.
    final refreshDio = Dio(options);

    _dio.interceptors.add(
      TokenInterceptor(
        secureStorage: secureStorage,
        refreshDio: refreshDio,
        onSessionExpired: onSessionExpired,
      ),
    );

    assert(() {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: false,
          compact: true,
        ),
      );
      return true;
    }());
  }

  late final Dio _dio;

  Dio get raw => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _guard(() => _dio.get<T>(path, queryParameters: query));

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? query,
  }) =>
      _guard(() => _dio.post<T>(path, data: data, queryParameters: query));

  Future<Response<T>> put<T>(String path, {dynamic data}) =>
      _guard(() => _dio.put<T>(path, data: data));

  Future<Response<T>> delete<T>(String path, {dynamic data}) =>
      _guard(() => _dio.delete<T>(path, data: data));

  Future<Response<T>> _guard<T>(Future<Response<T>> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Exception _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException('Connection timed out');
      case DioExceptionType.connectionError:
        return NetworkException();
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code == 401 || code == 403) {
          return UnauthorizedException(_extractMessage(e) ?? 'Unauthorized');
        }
        return ServerException(
          _extractMessage(e) ?? 'Request failed',
          statusCode: code,
        );
      case DioExceptionType.cancel:
        return NetworkException('Request cancelled');
      default:
        return ServerException(e.message ?? 'Unexpected error');
    }
  }

  String? _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      // ASP.NET ProblemDetails / ModelState shapes.
      if (data['detail'] is String) return data['detail'] as String;
      if (data['title'] is String) return data['title'] as String;
      if (data['message'] is String) return data['message'] as String;
      if (data['errors'] is Map) {
        final errors = (data['errors'] as Map).values
            .expand((v) => v is List ? v : [v])
            .map((v) => v.toString())
            .toList();
        if (errors.isNotEmpty) return errors.join('\n');
      }
    }
    if (data is String && data.isNotEmpty) return data;
    return null;
  }
}
