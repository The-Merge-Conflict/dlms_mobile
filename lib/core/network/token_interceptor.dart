import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../network/api_endpoints.dart';
import '../storage/secure_storage.dart';

/// Injects the JWT access token on every request, and transparently attempts
/// a single refresh on a 401 before logging the user out.
class TokenInterceptor extends QueuedInterceptorsWrapper {
  TokenInterceptor({
    required SecureStorage secureStorage,
    required Dio refreshDio,
    required this.onSessionExpired,
  })  : _secureStorage = secureStorage,
        _refreshDio = refreshDio;

  final SecureStorage _secureStorage;
  final Dio _refreshDio;
  final Future<void> Function() onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final is401 = err.response?.statusCode == 401;
    final isRetry = err.requestOptions.extra['__retried__'] == true;
    final isAuthCall =
        err.requestOptions.path.contains(ApiEndpoints.login) ||
            err.requestOptions.path.contains(ApiEndpoints.refresh);

    if (is401 && !isRetry && !isAuthCall) {
      final refreshed = await _tryRefresh();
      if (refreshed) {
        try {
          final token = await _secureStorage.readAccessToken();
          final opts = err.requestOptions;
          opts.extra['__retried__'] = true;
          opts.headers['Authorization'] = 'Bearer $token';
          final response = await _refreshDio.fetch<dynamic>(opts);
          return handler.resolve(response);
        } catch (_) {
          await onSessionExpired();
          return handler.next(err);
        }
      }
      await onSessionExpired();
    }
    handler.next(err);
  }

  Future<bool> _tryRefresh() async {
    try {
      final refreshToken = await _secureStorage.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return false;
      final res = await _refreshDio.post<Map<String, dynamic>>(
        '${AppConstants.baseUrl}${ApiEndpoints.refresh}',
        data: {'refreshToken': refreshToken},
      );
      final data = res.data ?? const {};
      final newAccess = (data['token'] ?? data['accessToken']) as String?;
      final newRefresh = (data['refreshToken']) as String?;
      if (newAccess == null || newAccess.isEmpty) return false;
      await _secureStorage.saveAccessToken(newAccess);
      if (newRefresh != null && newRefresh.isNotEmpty) {
        await _secureStorage.saveRefreshToken(newRefresh);
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
