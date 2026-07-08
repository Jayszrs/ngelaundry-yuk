class OrderItemModel {
  const OrderItemModel({
    this.id,
    this.orderId,
    required this.serviceId,
    required this.categoryName,
    required this.serviceName,
    required this.itemName,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    this.notes = '',
    required this.createdAt,
  });

  final int? id;
  final int? orderId;
  final int serviceId;
  final String categoryName;
  final String serviceName;
  final String itemName;
  final String unit;
  final double quantity;
  final double unitPrice;
  final double subtotal;
  final String notes;
  final DateTime createdAt;

  factory OrderItemModel.fromMap(Map<String, Object?> map) => OrderItemModel(
    id: map['id'] as int?,
    orderId: map['order_id'] as int?,
    serviceId: map['service_id'] as int? ?? 0,
    categoryName: map['category_name'] as String? ?? '',
    serviceName: map['service_name'] as String? ?? '',
    itemName: map['item_name'] as String? ?? '',
    unit: map['unit'] as String? ?? 'pcs',
    quantity: (map['quantity'] as num? ?? 0).toDouble(),
    unitPrice: (map['unit_price'] as num? ?? 0).toDouble(),
    subtotal: (map['subtotal'] as num? ?? 0).toDouble(),
    notes: map['notes'] as String? ?? '',
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'order_id': orderId,
    'service_id': serviceId,
    'category_name': categoryName,
    'service_name': serviceName,
    'item_name': itemName,
    'unit': unit,
    'quantity': quantity,
    'unit_price': unitPrice,
    'subtotal': subtotal,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
  };
}
