import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../database/app_database.dart';
import '../database/seed_data.dart';
import '../models/user_model.dart';

class UserRepository {
  Future<List<UserModel>> allCashiers() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'users',
      where:
          'role IN (${AppConstants.operationalRoles.map((_) => '?').join(', ')})',
      whereArgs: AppConstants.operationalRoles,
      orderBy: 'created_at DESC',
    );
    return rows.map(UserModel.fromMap).toList();
  }

  Future<UserModel?> findById(int id) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<int?> firstActiveCashierId() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'role = ? AND is_active = 1',
      whereArgs: [AppConstants.cashierRole],
      orderBy: 'id ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['id'] as int?;
  }

  Future<int> saveCashier({
    int? id,
    required String name,
    required String username,
    String role = AppConstants.cashierRole,
    String? password,
    bool isActive = true,
  }) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now().toIso8601String();
    final data = {
      'name': name.trim(),
      'username': username.trim(),
      'role': role,
      'is_active': isActive ? 1 : 0,
      'updated_at': now,
    };
    if (password != null && password.isNotEmpty) {
      data['password_hash'] = SeedData.hashPassword(password);
    }
    if (id == null) {
      data['created_at'] = now;
      data.putIfAbsent(
        'password_hash',
        () => SeedData.hashPassword('kasir123'),
      );
      return db.insert(
        'users',
        data,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    }
    await db.update('users', data, where: 'id = ?', whereArgs: [id]);
    return id;
  }

  Future<void> setActive(int id, bool isActive) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'users',
      {
        'is_active': isActive ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
