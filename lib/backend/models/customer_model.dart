class CustomerModel {
  const CustomerModel({
    this.id,
    this.userId,
    required this.name,
    this.phone = '',
    this.address = '',
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int? userId;
  final String name;
  final String phone;
  final String address;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory CustomerModel.fromMap(Map<String, Object?> map) => CustomerModel(
    id: map['id'] as int?,
    userId: map['user_id'] as int?,
    name: map['name'] as String? ?? '',
    phone: map['phone'] as String? ?? '',
    address: map['address'] as String? ?? '',
    notes: map['notes'] as String? ?? '',
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    updatedAt:
        DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'user_id': userId,
    'name': name,
    'phone': phone,
    'address': address,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}
