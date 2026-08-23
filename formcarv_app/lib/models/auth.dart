import '../core/auth/token_store.dart';

class UserResponse {
  const UserResponse({
    required this.id,
    required this.username,
    required this.displayName,
    this.email,
    this.emailVerified = false,
    this.phoneE164,
    this.phoneVerified = false,
    this.goal,
    this.gender,
    this.birthYear,
    this.heightCm,
    this.trainingExperience,
    this.weeklyTrainingDays,
    this.profileCompleted = false,
  });

  final int id;
  final String username;
  final String displayName;
  final String? email;
  final bool emailVerified;
  final String? phoneE164;
  final bool phoneVerified;
  final String? goal;
  final String? gender;
  final int? birthYear;
  final int? heightCm;
  final String? trainingExperience;
  final int? weeklyTrainingDays;
  final bool profileCompleted;

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    return UserResponse(
      id: (json['id'] as num).toInt(),
      username: json['username'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      email: json['email'] as String?,
      emailVerified: json['emailVerified'] as bool? ?? false,
      phoneE164: json['phoneE164'] as String?,
      phoneVerified: json['phoneVerified'] as bool? ?? false,
      goal: json['goal'] as String?,
      gender: json['gender'] as String?,
      birthYear: (json['birthYear'] as num?)?.toInt(),
      heightCm: (json['heightCm'] as num?)?.toInt(),
      trainingExperience: json['trainingExperience'] as String?,
      weeklyTrainingDays: (json['weeklyTrainingDays'] as num?)?.toInt(),
      profileCompleted: json['profileCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'displayName': displayName,
    'email': email,
    'emailVerified': emailVerified,
    'phoneE164': phoneE164,
    'phoneVerified': phoneVerified,
    'goal': goal,
    'gender': gender,
    'birthYear': birthYear,
    'heightCm': heightCm,
    'trainingExperience': trainingExperience,
    'weeklyTrainingDays': weeklyTrainingDays,
    'profileCompleted': profileCompleted,
  };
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
