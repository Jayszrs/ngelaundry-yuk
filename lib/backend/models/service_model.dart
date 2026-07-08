class ServiceModel {
  const ServiceModel({
    this.id,
    required this.categoryId,
    required this.name,
    required this.unit,
    required this.price,
    this.estimatedHours = 48,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int categoryId;
  final String name;
  final String unit;
  final double price;
  final int estimatedHours;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ServiceModel.fromMap(Map<String, Object?> map) => ServiceModel(
    id: map['id'] as int?,
    categoryId: map['category_id'] as int? ?? 0,
    name: map['name'] as String? ?? '',
    unit: map['unit'] as String? ?? 'pcs',
    price: (map['price'] as num? ?? 0).toDouble(),
    estimatedHours: map['estimated_hours'] as int? ?? 48,
    isActive: (map['is_active'] as int? ?? 1) == 1,
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    updatedAt:
        DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'category_id': categoryId,
    'name': name,
    'unit': unit,
    'price': price,
    'estimated_hours': estimatedHours,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}
