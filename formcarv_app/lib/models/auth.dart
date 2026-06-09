import '../core/auth/token_store.dart';

class UserResponse {
  const UserResponse({
    required this.id,
    required this.username,
    required this.displayName,
  });

  final int id;
  final String username;
  final String displayName;

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    return UserResponse(
      id: (json['id'] as num).toInt(),
      username: json['username'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
    );
  }
}

class AuthResponse {
  const AuthResponse({required this.token, required this.user});

  final AuthToken token;
  final UserResponse user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: AuthToken(
        tokenName: json['tokenName'] as String? ?? 'Authorization',
        tokenPrefix: json['tokenPrefix'] as String?,
        tokenValue: json['tokenValue'] as String? ?? '',
      ),
      user: UserResponse.fromJson(json['user'] as Map<String, dynamic>? ?? {}),
    );
  }
}
