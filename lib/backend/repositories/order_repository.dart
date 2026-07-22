import '../database/app_database.dart';
import '../models/laundry_order_model.dart';
import '../models/order_item_model.dart';

class OrderRepository {
  Future<int> countOrdersForDate(DateTime date) async {
    final db = await AppDatabase.instance.database;
    final start = DateTime(date.year, date.month, date.day).toIso8601String();
    final end = DateTime(date.year, date.month, date.day + 1).toIso8601String();
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM laundry_orders WHERE created_at >= ? AND created_at < ?',
      [start, end],
    );
    return (rows.first['total'] as int?) ?? 0;
  }

  Future<int> create(LaundryOrderModel order) async {
    final db = await AppDatabase.instance.database;
    return db.transaction((txn) async {
      final orderId = await txn.insert(
        'laundry_orders',
        order.toMap()..remove('id'),
      );
      for (final item in order.items) {
        await txn.insert('order_items', {
          ...item.toMap()..remove('id'),
          'order_id': orderId,
        });
      }
      return orderId;
    });
  }

  Future<List<LaundryOrderModel>> all({
    int? cashierId,
    int? customerId,
    int limit = 100,
  }) async {
    final db = await AppDatabase.instance.database;
    final clauses = <String>[];
    final args = <Object?>[];
    if (cashierId != null) {
      clauses.add('cashier_id = ?');
      args.add(cashierId);
    }
    if (customerId != null) {
      clauses.add('customer_id = ?');
      args.add(customerId);
    }
    final rows = await db.query(
      'laundry_orders',
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(LaundryOrderModel.fromMap).toList();
  }

  Future<LaundryOrderModel?> findById(int id) async {
    final db = await AppDatabase.instance.database;
    final orderRows = await db.query(
      'laundry_orders',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (orderRows.isEmpty) return null;
    final itemRows = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [id],
    );
    return LaundryOrderModel.fromMap(
      orderRows.first,
      items: itemRows.map(OrderItemModel.fromMap).toList(),
    );
  }

  Future<void> updateStatus(int id, String status) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'laundry_orders',
      {
        'status': status,
        'completed_at': status == 'Selesai'
            ? DateTime.now().toIso8601String()
            : null,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> applyPayment({
    required int orderId,
    required double amount,
    required String method,
    required int createdBy,
    String notes = '',
  }) async {
    final db = await AppDatabase.instance.database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'laundry_orders',
        where: 'id = ?',
        whereArgs: [orderId],
        limit: 1,
      );
      if (rows.isEmpty) return;
      final order = LaundryOrderModel.fromMap(rows.first);
      final totalPaid = order.paidAmount + amount;
      final change = totalPaid > order.grandTotal
          ? totalPaid - order.grandTotal
          : 0.0;
      final remaining = (order.grandTotal - totalPaid)
          .clamp(0, double.infinity)
          .toDouble();
      final status = totalPaid <= 0
          ? 'Belum Dibayar'
          : (remaining > 0 ? 'DP' : 'Lunas');
      await txn.insert('payments', {
        'order_id': orderId,
        'amount': amount,
        'method': method,
        'payment_status': status,
        'paid_at': DateTime.now().toIso8601String(),
        'created_by': createdBy,
        'notes': notes,
      });
      await txn.update(
        'laundry_orders',
        {
          'paid_amount': totalPaid,
          'change_amount': change,
          'remaining_amount': remaining,
          'payment_method': method,
          'payment_status': status,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [orderId],
      );
    });
  }

  Future<List<Map<String, Object?>>> orderRowsWithNames({
    int? cashierId,
    int? customerUserId,
  }) async {
    final db = await AppDatabase.instance.database;
    final clauses = <String>[];
    final args = <Object?>[];
    if (cashierId != null) {
      clauses.add('o.cashier_id = ?');
      args.add(cashierId);
    }
    if (customerUserId != null) {
      clauses.add('c.user_id = ?');
      args.add(customerUserId);
    }
    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    return db.rawQuery('''
SELECT o.*,
       c.name AS customer_name,
       c.user_id AS customer_user_id,
       u.name AS cashier_name
FROM laundry_orders o
LEFT JOIN customers c ON c.id = o.customer_id
LEFT JOIN users u ON u.id = o.cashier_id
$where
ORDER BY o.created_at DESC
''', args.isEmpty ? null : args);
  }
}
