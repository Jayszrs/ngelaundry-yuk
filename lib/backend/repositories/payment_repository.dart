import '../database/app_database.dart';
import '../models/payment_model.dart';

class PaymentRepository {
  Future<List<PaymentModel>> byOrder(int orderId) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'payments',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'paid_at DESC',
    );
    return rows.map(PaymentModel.fromMap).toList();
  }
}
