import 'dart:convert';

import '../database/app_database.dart';

class BackupService {
  Future<String> exportJson() async {
    final db = await AppDatabase.instance.database;
    final data = <String, Object?>{};
    for (final table in [
      'users',
      'customers',
      'service_categories',
      'services',
      'laundry_orders',
      'order_items',
      'payments',
      'settings',
      'audit_logs',
    ]) {
      data[table] = await db.query(table);
    }
    return const JsonEncoder.withIndent('  ').convert(data);
  }
}
