import '../../backend/models/customer_model.dart';
import '../database/app_database.dart';

class CustomerRepository {
  Future<List<CustomerModel>> search([String query = '']) async {
    final db = await AppDatabase.instance.database;
    final q = '%${query.trim()}%';
    final rows = await db.query(
      'customers',
      where: query.trim().isEmpty ? null : 'name LIKE ? OR phone LIKE ?',
      whereArgs: query.trim().isEmpty ? null : [q, q],
      orderBy: 'created_at DESC',
    );
    return rows.map(CustomerModel.fromMap).toList();
  }

  Future<CustomerModel?> findById(int id) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CustomerModel.fromMap(rows.first);
  }

  Future<CustomerModel?> findByUserId(int userId) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'customers',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CustomerModel.fromMap(rows.first);
  }

  Future<int> save(CustomerModel customer) async {
    final db = await AppDatabase.instance.database;
    if (customer.id == null) {
      return db.insert('customers', customer.toMap()..remove('id'));
    }
    await db.update(
      'customers',
      customer.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
    return customer.id!;
  }
}
