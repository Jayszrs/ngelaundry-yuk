import '../database/app_database.dart';

class ReportRepository {
  Future<Map<String, Object?>> summary({DateTime? start, DateTime? end}) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now();
    final from = start ?? DateTime(now.year, now.month, now.day);
    final to = end ?? from.add(const Duration(days: 1));
    final args = [from.toIso8601String(), to.toIso8601String()];

    final orderSummary = await db.rawQuery('''
SELECT COUNT(*) AS total_order,
       COALESCE(SUM(grand_total), 0) AS omzet,
       COALESCE(SUM(paid_amount), 0) AS paid,
       SUM(CASE WHEN payment_status = 'Lunas' THEN 1 ELSE 0 END) AS paid_count,
       SUM(CASE WHEN payment_status != 'Lunas' THEN 1 ELSE 0 END) AS unpaid_count
FROM laundry_orders
WHERE created_at >= ? AND created_at < ?
''', args);

    final methodRows = await db.rawQuery('''
SELECT method, COALESCE(SUM(amount), 0) AS total
FROM payments
WHERE paid_at >= ? AND paid_at < ?
GROUP BY method
''', args);

    final topServices = await db.rawQuery('''
SELECT service_name, COALESCE(SUM(quantity), 0) AS qty
FROM order_items
WHERE created_at >= ? AND created_at < ?
GROUP BY service_name
ORDER BY qty DESC
LIMIT 5
''', args);

    final topCashiers = await db.rawQuery('''
SELECT u.name, COUNT(o.id) AS total
FROM laundry_orders o
LEFT JOIN users u ON u.id = o.cashier_id
WHERE o.created_at >= ? AND o.created_at < ?
GROUP BY u.name
ORDER BY total DESC
LIMIT 5
''', args);

    final openOrders = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM laundry_orders WHERE status NOT IN ('Selesai', 'Dibatalkan')",
    );
    final readyOrders = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM laundry_orders WHERE status = 'Siap Diambil'",
    );

    return {
      ...orderSummary.first,
      'methods': methodRows,
      'top_services': topServices,
      'top_cashiers': topCashiers,
      'open_orders': openOrders.first['total'] ?? 0,
      'ready_orders': readyOrders.first['total'] ?? 0,
    };
  }
}
