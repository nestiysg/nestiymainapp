// User Response Model
class UserResponse {
  final String id;
  final String email;
  final String fullName;
  final String? profileImage;
  final DateTime createdAt;

  UserResponse({
    required this.id,
    required this.email,
    required this.fullName,
    this.profileImage,
    required this.createdAt,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) => UserResponse(
        id: json['id'] ?? '',
        email: json['email'] ?? '',
        fullName: json['fullName'] ?? '',
        profileImage: json['profileImage'],
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'fullName': fullName,
        'profileImage': profileImage,
        'createdAt': createdAt.toIso8601String(),
      };
}

// Auth Response Model
class AuthResponse {
  final UserResponse user;
  final String token;
  final String refreshToken;

  AuthResponse({
    required this.user,
    required this.token,
    required this.refreshToken,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        user: UserResponse.fromJson(json['user'] ?? {}),
        token: json['token'] ?? '',
        refreshToken: json['refreshToken'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        'token': token,
        'refreshToken': refreshToken,
      };
}
