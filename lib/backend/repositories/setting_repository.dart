import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/setting_model.dart';

class SettingRepository {
  Future<Map<String, String>> allAsMap() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('settings', orderBy: 'key ASC');
    return {
      for (final setting in rows.map(SettingModel.fromMap))
        setting.key: setting.value,
    };
  }

  Future<String> get(String key, {String fallback = ''}) async {
    final map = await allAsMap();
    return map[key] ?? fallback;
  }

  Future<void> saveMany(Map<String, String> settings) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    for (final entry in settings.entries) {
      batch.insert('settings', {
        'key': entry.key,
        'value': entry.value,
        'updated_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }
}
