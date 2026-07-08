import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/service_category_model.dart';
import '../models/service_model.dart';

class ServiceRepository {
  Future<List<ServiceCategoryModel>> categories({
    bool activeOnly = false,
  }) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'service_categories',
      where: activeOnly ? 'is_active = 1' : null,
      orderBy: 'name ASC',
    );
    return rows.map(ServiceCategoryModel.fromMap).toList();
  }

  Future<int> saveCategory(ServiceCategoryModel category) async {
    final db = await AppDatabase.instance.database;
    if (category.id == null) {
      return db.insert('service_categories', category.toMap()..remove('id'));
    }
    await db.update(
      'service_categories',
      category.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [category.id],
    );
    return category.id!;
  }

  Future<List<ServiceModel>> services({bool activeOnly = false}) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'services',
      where: activeOnly ? 'is_active = 1' : null,
      orderBy: 'name ASC',
    );
    return rows.map(ServiceModel.fromMap).toList();
  }

  Future<int> saveService(ServiceModel service) async {
    final db = await AppDatabase.instance.database;
    if (service.id == null) {
      return db.insert(
        'services',
        service.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    }
    await db.update(
      'services',
      service.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [service.id],
    );
    return service.id!;
  }

  Future<void> setServiceActive(int id, bool isActive) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'services',
      {
        'is_active': isActive ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
