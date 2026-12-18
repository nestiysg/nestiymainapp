/// The signed-in nestiy.com account (what `api/auth.php` returns as `user`).
class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.country,
    required this.mustChangePassword,
    this.createdAt,
  });

  final int id;
  final String email;
  final String name;
  final String role;
  final String country;
  final bool mustChangePassword;
  final DateTime? createdAt;

  bool get isAdmin => role == 'admin';
  String get displayName => name.trim().isNotEmpty ? name.trim() : email.split('@').first;

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: (j['id'] as num?)?.toInt() ?? 0,
    email: (j['email'] as String?) ?? '',
    name: (j['name'] as String?) ?? '',
    role: (j['role'] as String?) ?? 'user',
    country: (j['country'] as String?) ?? '',
    mustChangePassword: j['mustChangePassword'] == true,
    createdAt: j['createdAt'] is num ? DateTime.fromMillisecondsSinceEpoch((j['createdAt'] as num).toInt()) : null,
  );
}
