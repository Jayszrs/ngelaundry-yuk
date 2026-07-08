import '../database/app_database.dart';
import '../models/audit_log_model.dart';
import '../models/user_model.dart';

class AuditLogRepository {
  Future<void> log(UserModel? user, String action, String description) async {
    final db = await AppDatabase.instance.database;
    await db.insert('audit_logs', {
      'user_id': user?.id,
      'username': user?.username ?? 'system',
      'role': user?.role ?? 'system',
      'action': action,
      'description': description,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<AuditLogModel>> all() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('audit_logs', orderBy: 'created_at DESC');
    return rows.map(AuditLogModel.fromMap).toList();
  }
}
