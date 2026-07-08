import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

class SeedData {
  static String hashPassword(String password) {
    const salt = 'laundrykasir-pro-local';
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }

  static Future<void> insert(Database db) async {
    final now = DateTime.now().toIso8601String();
    await db.insert('users', {
      'name': 'Administrator',
      'username': 'admin',
      'password_hash': hashPassword('admin123'),
      'role': 'admin',
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });
    await db.insert('users', {
      'name': 'Kasir Demo',
      'username': 'kasir',
      'password_hash': hashPassword('kasir123'),
      'role': 'cashier',
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });

    final categories = [
      'Baju Kemeja / Baju Kantor',
      'Baju Kaos Biasa',
      'Pakaian Dalam',
      'Jas / Jaket',
      'Cuci Sepatu',
      'Celana',
      'Sprei / Bed Cover',
      'Handuk',
      'Layanan Setrika',
      'Layanan Express',
    ];
    final categoryIds = <String, int>{};
    for (final category in categories) {
      final id = await db.insert('service_categories', {
        'name': category,
        'description': '',
        'is_active': 1,
        'created_at': now,
        'updated_at': now,
      });
      categoryIds[category] = id;
    }

    final services = [
      ['Baju Kemeja / Baju Kantor', 'Cuci Kemeja Kantor', 'pcs', 7000, 48],
      ['Baju Kaos Biasa', 'Cuci Kaos Biasa', 'pcs', 5000, 48],
      ['Pakaian Dalam', 'Cuci Pakaian Dalam', 'pcs', 3000, 48],
      ['Jas / Jaket', 'Cuci Jas', 'pcs', 25000, 72],
      ['Jas / Jaket', 'Cuci Jaket', 'pcs', 20000, 72],
      ['Cuci Sepatu', 'Cuci Sepatu Basic', 'pasang', 30000, 72],
      ['Cuci Sepatu', 'Cuci Sepatu Premium', 'pasang', 50000, 96],
      ['Celana', 'Cuci Celana', 'pcs', 6000, 48],
      ['Sprei / Bed Cover', 'Cuci Sprei', 'pcs', 15000, 72],
      ['Sprei / Bed Cover', 'Cuci Bed Cover', 'pcs', 30000, 96],
      ['Layanan Setrika', 'Setrika Saja', 'kg', 6000, 24],
      ['Layanan Express', 'Laundry Kiloan Reguler', 'kg', 8000, 48],
      ['Layanan Express', 'Laundry Kiloan Express', 'kg', 12000, 12],
    ];
    for (final service in services) {
      await db.insert('services', {
        'category_id': categoryIds[service[0] as String],
        'name': service[1],
        'unit': service[2],
        'price': service[3],
        'estimated_hours': service[4],
        'is_active': 1,
        'created_at': now,
        'updated_at': now,
      });
    }

    final settings = {
      'store_name': 'LaundryKasir Pro',
      'store_address': 'Jl. Contoh Laundry No. 10, Bekasi',
      'store_phone': '0812-0000-0000',
      'store_email': '',
      'invoice_note':
          'Barang yang tidak diambil lebih dari 30 hari di luar tanggung jawab laundry.',
      'tax_enabled': 'false',
      'tax_percent': '0',
      'default_discount': '0',
      'invoice_prefix': 'INV',
      'default_estimation_hours': '48',
    };
    for (final entry in settings.entries) {
      await db.insert('settings', {
        'key': entry.key,
        'value': entry.value,
        'updated_at': now,
      });
    }
  }
}
