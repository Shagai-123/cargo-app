enum UserRole { customer, admin }

/// Нууц үгийн hash-ийг энд хадгалахгүй, зөвхөн data давхаргад ашиглана.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

  final int id;
  final String name;
  final String phone;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
        id: map['id'] as int,
        name: map['name'] as String,
        phone: map['phone'] as String,
        role: UserRole.values.byName(map['role'] as String),
      );
}
