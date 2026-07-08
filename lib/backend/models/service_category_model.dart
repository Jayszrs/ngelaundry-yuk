class ServiceCategoryModel {
  const ServiceCategoryModel({
    this.id,
    required this.name,
    this.description = '',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String name;
  final String description;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ServiceCategoryModel.fromMap(
    Map<String, Object?> map,
  ) => ServiceCategoryModel(
    id: map['id'] as int?,
    name: map['name'] as String? ?? '',
    description: map['description'] as String? ?? '',
    isActive: (map['is_active'] as int? ?? 1) == 1,
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    updatedAt:
        DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}
