class AuditLogModel {
  const AuditLogModel({
    this.id,
    this.userId,
    required this.username,
    required this.role,
    required this.action,
    required this.description,
    required this.createdAt,
  });

  final int? id;
  final int? userId;
  final String username;
  final String role;
  final String action;
  final String description;
  final DateTime createdAt;

  factory AuditLogModel.fromMap(Map<String, Object?> map) => AuditLogModel(
    id: map['id'] as int?,
    userId: map['user_id'] as int?,
    username: map['username'] as String? ?? '',
    role: map['role'] as String? ?? '',
    action: map['action'] as String? ?? '',
    description: map['description'] as String? ?? '',
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'user_id': userId,
    'username': username,
    'role': role,
    'action': action,
    'description': description,
    'created_at': createdAt.toIso8601String(),
  };
}
