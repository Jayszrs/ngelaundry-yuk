class PaymentModel {
  const PaymentModel({
    this.id,
    required this.orderId,
    required this.amount,
    required this.method,
    required this.paymentStatus,
    required this.paidAt,
    required this.createdBy,
    this.notes = '',
  });

  final int? id;
  final int orderId;
  final double amount;
  final String method;
  final String paymentStatus;
  final DateTime paidAt;
  final int createdBy;
  final String notes;

  factory PaymentModel.fromMap(Map<String, Object?> map) => PaymentModel(
    id: map['id'] as int?,
    orderId: map['order_id'] as int? ?? 0,
    amount: (map['amount'] as num? ?? 0).toDouble(),
    method: map['method'] as String? ?? 'Cash',
    paymentStatus: map['payment_status'] as String? ?? 'Belum Dibayar',
    paidAt:
        DateTime.tryParse(map['paid_at'] as String? ?? '') ?? DateTime.now(),
    createdBy: map['created_by'] as int? ?? 0,
    notes: map['notes'] as String? ?? '',
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'order_id': orderId,
    'amount': amount,
    'method': method,
    'payment_status': paymentStatus,
    'paid_at': paidAt.toIso8601String(),
    'created_by': createdBy,
    'notes': notes,
  };
}
