import '../../../../shared/models/json_helpers.dart';
import '../../domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.email,
    super.userName,
    super.roles,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: readString(json, ['id', 'Id', 'userId', 'sub']) ?? '',
      email: readString(json, ['email', 'Email', 'userName', 'UserName']) ?? '',
      userName:
          readString(json, ['userName', 'UserName', 'name', 'fullName']),
      roles: readStringList(json, ['roles', 'Roles', 'role']),
    );
  }
}
