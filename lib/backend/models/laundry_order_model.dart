import 'order_item_model.dart';

class LaundryOrderModel {
  const LaundryOrderModel({
    this.id,
    required this.invoiceNumber,
    required this.customerId,
    required this.cashierId,
    this.status = 'Diterima',
    this.paymentStatus = 'Belum Dibayar',
    required this.subtotal,
    this.discountType = 'nominal',
    this.discountValue = 0,
    this.discountTotal = 0,
    this.taxPercent = 0,
    this.taxTotal = 0,
    required this.grandTotal,
    this.paidAmount = 0,
    this.changeAmount = 0,
    this.remainingAmount = 0,
    this.paymentMethod = 'Cash',
    this.notes = '',
    required this.createdAt,
    required this.dueAt,
    this.completedAt,
    required this.updatedAt,
    this.items = const [],
  });

  final int? id;
  final String invoiceNumber;
  final int customerId;
  final int cashierId;
  final String status;
  final String paymentStatus;
  final double subtotal;
  final String discountType;
  final double discountValue;
  final double discountTotal;
  final double taxPercent;
  final double taxTotal;
  final double grandTotal;
  final double paidAmount;
  final double changeAmount;
  final double remainingAmount;
  final String paymentMethod;
  final String notes;
  final DateTime createdAt;
  final DateTime dueAt;
  final DateTime? completedAt;
  final DateTime updatedAt;
  final List<OrderItemModel> items;

  factory LaundryOrderModel.fromMap(
    Map<String, Object?> map, {
    List<OrderItemModel> items = const [],
  }) => LaundryOrderModel(
    id: map['id'] as int?,
    invoiceNumber: map['invoice_number'] as String? ?? '',
    customerId: map['customer_id'] as int? ?? 0,
    cashierId: map['cashier_id'] as int? ?? 0,
    status: map['status'] as String? ?? 'Diterima',
    paymentStatus: map['payment_status'] as String? ?? 'Belum Dibayar',
    subtotal: (map['subtotal'] as num? ?? 0).toDouble(),
    discountType: map['discount_type'] as String? ?? 'nominal',
    discountValue: (map['discount_value'] as num? ?? 0).toDouble(),
    discountTotal: (map['discount_total'] as num? ?? 0).toDouble(),
    taxPercent: (map['tax_percent'] as num? ?? 0).toDouble(),
    taxTotal: (map['tax_total'] as num? ?? 0).toDouble(),
    grandTotal: (map['grand_total'] as num? ?? 0).toDouble(),
    paidAmount: (map['paid_amount'] as num? ?? 0).toDouble(),
    changeAmount: (map['change_amount'] as num? ?? 0).toDouble(),
    remainingAmount: (map['remaining_amount'] as num? ?? 0).toDouble(),
    paymentMethod: map['payment_method'] as String? ?? 'Cash',
    notes: map['notes'] as String? ?? '',
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    dueAt: DateTime.tryParse(map['due_at'] as String? ?? '') ?? DateTime.now(),
    completedAt: DateTime.tryParse(map['completed_at'] as String? ?? ''),
    updatedAt:
        DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
    items: items,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'invoice_number': invoiceNumber,
    'customer_id': customerId,
    'cashier_id': cashierId,
    'status': status,
    'payment_status': paymentStatus,
    'subtotal': subtotal,
    'discount_type': discountType,
    'discount_value': discountValue,
    'discount_total': discountTotal,
    'tax_percent': taxPercent,
    'tax_total': taxTotal,
    'grand_total': grandTotal,
    'paid_amount': paidAmount,
    'change_amount': changeAmount,
    'remaining_amount': remainingAmount,
    'payment_method': paymentMethod,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'due_at': dueAt.toIso8601String(),
    'completed_at': completedAt?.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}
