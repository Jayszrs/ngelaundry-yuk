import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'database_tables.dart';
import 'seed_data.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const _databaseName = 'laundry_kasir_pro.db';
  static const _databaseVersion = 4;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute(DatabaseTables.users);
        await db.execute(DatabaseTables.customers);
        await db.execute(DatabaseTables.serviceCategories);
        await db.execute(DatabaseTables.services);
        await db.execute(DatabaseTables.laundryOrders);
        await db.execute(DatabaseTables.orderItems);
        await db.execute(DatabaseTables.payments);
        await db.execute(DatabaseTables.settings);
        await db.execute(DatabaseTables.auditLogs);
        await SeedData.insert(db);
        await SeedData.insertDummyHomeOrders(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await SeedData.insertDefaultUser(db);
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE customers ADD COLUMN user_id INTEGER');
          await db.update(
            'settings',
            {
              'value': 'LaundryUK',
              'updated_at': DateTime.now().toIso8601String(),
            },
            where: 'key = ?',
            whereArgs: ['store_name'],
          );
        }
        if (oldVersion < 4) {
          await SeedData.insertDummyHomeOrders(db);
        }
      },
    );
    return _database!;
  }
}
