import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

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

  Future<UserModel> registerUser({
    required String name,
    required String username,
    required String password,
  }) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now().toIso8601String();
    final id = await db.insert('users', {
      'name': name.trim(),
      'username': username.trim(),
      'password_hash': hashPassword(password),
      'role': 'user',
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.abort);
    final user = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return UserModel.fromMap(user.first);
  }
}
