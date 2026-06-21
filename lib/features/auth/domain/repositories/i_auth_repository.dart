import '../entities/auth_user.dart';

abstract class IAuthRepository {
  /// Logs in and persists tokens. Returns the authenticated user.
  Future<AuthUser> login({required String email, required String password});

  /// Clears stored tokens.
  Future<void> logout();

  /// Whether a (non-empty) access token is stored.
  Future<bool> isLoggedIn();

  /// Best-effort load of the current user from a stored token, if available.
  Future<AuthUser?> currentUser();
}
