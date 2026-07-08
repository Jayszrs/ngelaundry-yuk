import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../database/app_database.dart';
import '../database/seed_data.dart';
import '../models/user_model.dart';

class AuthRepository {
  String hashPassword(String password) => SeedData.hashPassword(password);

  Future<UserModel?> login(String username, String password) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username.trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final user = UserModel.fromMap(rows.first);
    final inputHash = sha256
        .convert(utf8.encode('laundrykasir-pro-local:$password'))
        .toString();
    if (!user.isActive || user.passwordHash != inputHash) return null;
    return user;
  }
}
