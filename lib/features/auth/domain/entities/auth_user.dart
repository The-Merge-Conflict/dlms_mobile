import 'package:equatable/equatable.dart';

/// Authenticated user as used by the presentation layer.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.email,
    this.userName,
    this.roles = const [],
  });

  final String id;
  final String email;
  final String? userName;
  final List<String> roles;

  String get displayName =>
      (userName != null && userName!.isNotEmpty) ? userName! : email;

  bool get isAdmin => roles.any((r) => r.toLowerCase() == 'admin');
  bool get isEditor =>
      isAdmin || roles.any((r) => r.toLowerCase() == 'editor');

  @override
  List<Object?> get props => [id, email, userName, roles];
}
