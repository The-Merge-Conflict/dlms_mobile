import 'dart:convert';

import '../../../../shared/models/json_helpers.dart';
import 'auth_user_model.dart';

/// Parsed response of POST /auth/login.
class AuthResponseModel {
  const AuthResponseModel({
    required this.accessToken,
    this.refreshToken,
    this.user,
  });

  final String accessToken;
  final String? refreshToken;
  final AuthUserModel? user;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final token =
        readString(json, ['token', 'accessToken', 'access_token', 'jwt']) ?? '';

    AuthUserModel? user;
    final userJson = json['user'] ?? json['User'];
    if (userJson is Map) {
      user = AuthUserModel.fromJson(
          userJson.map((k, v) => MapEntry(k.toString(), v)));
    } else {
      // Some APIs return user fields at the top level.
      user = AuthUserModel.fromJson(json);
    }

    return AuthResponseModel(
      accessToken: token,
      refreshToken:
          readString(json, ['refreshToken', 'refresh_token', 'RefreshToken']),
      user: user,
    );
  }

  /// Decodes the JWT payload to recover basic claims when no user object is
  /// returned by the API.
  static AuthUserModel? userFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final map = jsonDecode(payload) as Map<String, dynamic>;
      const idKeys = [
        'sub',
        'nameid',
        'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier',
      ];
      const emailKeys = [
        'email',
        'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress',
      ];
      const roleKeys = [
        'role',
        'http://schemas.microsoft.com/ws/2008/06/identity/claims/role',
      ];
      String? pick(List<String> keys) {
        for (final k in keys) {
          if (map[k] != null) return map[k].toString();
        }
        return null;
      }

      final roleRaw = map[roleKeys[0]] ?? map[roleKeys[1]];
      final roles = roleRaw is List
          ? roleRaw.map((e) => e.toString()).toList()
          : (roleRaw != null ? [roleRaw.toString()] : <String>[]);

      return AuthUserModel(
        id: pick(idKeys) ?? '',
        email: pick(emailKeys) ?? '',
        userName: map['name']?.toString() ??
            map['unique_name']?.toString(),
        roles: roles,
      );
    } catch (_) {
      return null;
    }
  }
}
