import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../models/auth_response_model.dart';
import '../sources/auth_api.dart';

class AuthRepositoryImpl implements IAuthRepository {
  AuthRepositoryImpl({
    required AuthApi api,
    required SecureStorage secureStorage,
  })  : _api = api,
        _secureStorage = secureStorage;

  final AuthApi _api;
  final SecureStorage _secureStorage;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _api.login(email: email, password: password);
      if (res.accessToken.isEmpty) {
        throw const ServerFailure('Login response did not include a token');
      }
      await _secureStorage.saveAccessToken(res.accessToken);
      if (res.refreshToken != null && res.refreshToken!.isNotEmpty) {
        await _secureStorage.saveRefreshToken(res.refreshToken!);
      }
      final user = res.user ?? AuthResponseModel.userFromJwt(res.accessToken);
      return user ?? AuthUser(id: '', email: email);
    } on UnauthorizedException {
      throw const UnauthorizedFailure('Invalid email or password');
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } on ServerException catch (e) {
      throw ServerFailure(e.message, statusCode: e.statusCode);
    }
  }

  @override
  Future<void> logout() => _secureStorage.clear();

  @override
  Future<bool> isLoggedIn() => _secureStorage.hasAccessToken();

  @override
  Future<AuthUser?> currentUser() async {
    final token = await _secureStorage.readAccessToken();
    if (token == null || token.isEmpty) return null;
    return AuthResponseModel.userFromJwt(token);
  }
}
