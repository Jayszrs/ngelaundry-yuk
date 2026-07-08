class UserModel {
  const UserModel({
    this.id,
    required this.name,
    required this.username,
    required this.passwordHash,
    required this.role,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String name;
  final String username;
  final String passwordHash;
  final String role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory UserModel.fromMap(Map<String, Object?> map) => UserModel(
    id: map['id'] as int?,
    name: map['name'] as String? ?? '',
    username: map['username'] as String? ?? '',
    passwordHash: map['password_hash'] as String? ?? '',
    role: map['role'] as String? ?? 'cashier',
    isActive: (map['is_active'] as int? ?? 1) == 1,
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    updatedAt:
        DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'username': username,
    'password_hash': passwordHash,
    'role': role,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}
