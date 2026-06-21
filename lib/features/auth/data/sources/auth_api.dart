import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/auth_response_model.dart';

/// Remote data source for authentication endpoints.
class AuthApi {
  AuthApi(this._client);
  final ApiClient _client;

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.post<dynamic>(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );
    final body = res.data;
    final map = body is Map
        ? body.map((k, v) => MapEntry(k.toString(), v))
        : <String, dynamic>{};
    return AuthResponseModel.fromJson(map);
  }
}
