import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

class SeedData {
  static String hashPassword(String password) {
    const salt = 'laundrykasir-pro-local';
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }

  static Future<void> insertDefaultUser(Database db) async {
    final now = DateTime.now().toIso8601String();
    await db.insert('users', {
      'name': 'User Demo',
      'username': 'user',
      'password_hash': hashPassword('user123'),
      'role': 'user',
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static Future<void> insertDummyHomeOrders(Database db) async {
    final now = DateTime.now();
    final nowText = now.toIso8601String();
    final cashierId = await _firstUserIdByRole(db, 'cashier') ?? 2;
    final services = await db.query('services', where: 'is_active = 1');
    if (services.isEmpty) return;

    final dummyRows = [
      _DummyHomeOrder(
        invoice: 'DUMMY-HOME-001',
        username: 'user_alya',
        name: 'Alya Putri',
        phone: '0812-1100-0001',
        address: 'Jl. Melati 7 No. 12, Bekasi',
        serviceName: 'Laundry Kiloan Reguler',
        quantity: 4,
        status: 'Menunggu Jemput',
        paymentStatus: 'Belum Dibayar',
        createdAt: now.subtract(const Duration(hours: 2)),
        dueAt: now.add(const Duration(hours: 46)),
      ),
      _DummyHomeOrder(
        invoice: 'DUMMY-HOME-002',
        username: 'user_bima',
        name: 'Bima Saputra',
        phone: '0812-1100-0002',
        address: 'Perumahan Gardenia Blok C3, Bekasi',
        serviceName: 'Cuci Kemeja Kantor',
        quantity: 6,
        status: 'Diterima',
        paymentStatus: 'DP',
        paidAmount: 20000,
        createdAt: now.subtract(const Duration(hours: 5)),
        dueAt: now.add(const Duration(hours: 43)),
      ),
      _DummyHomeOrder(
        invoice: 'DUMMY-HOME-003',
        username: 'user_citra',
        name: 'Citra Lestari',
        phone: '0812-1100-0003',
        address: 'Jl. Anggrek Raya No. 8, Tambun',
        serviceName: 'Cuci Bed Cover',
        quantity: 2,
        status: 'Proses Cuci',
        paymentStatus: 'Belum Dibayar',
        createdAt: now.subtract(const Duration(hours: 8)),
        dueAt: now.add(const Duration(hours: 88)),
      ),
      _DummyHomeOrder(
        invoice: 'DUMMY-HOME-004',
        username: 'user_dimas',
        name: 'Dimas Pratama',
        phone: '0812-1100-0004',
        address: 'Apartemen Sentra Timur Tower B Lt. 10',
        serviceName: 'Setrika Saja',
        quantity: 5,
        status: 'Siap Diambil',
        paymentStatus: 'Lunas',
        paidAmount: 30000,
        createdAt: now.subtract(const Duration(hours: 12)),
        dueAt: now.subtract(const Duration(hours: 1)),
      ),
      _DummyHomeOrder(
        invoice: 'DUMMY-HOME-005',
        username: 'user_eka',
        name: 'Eka Maharani',
        phone: '0812-1100-0005',
        address: 'Jl. Kenanga Indah No. 21, Bekasi',
        serviceName: 'Cuci Sepatu Premium',
        quantity: 1,
        status: 'Selesai',
        paymentStatus: 'Lunas',
        paidAmount: 50000,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        dueAt: now.subtract(const Duration(hours: 4)),
        completedAt: now.subtract(const Duration(hours: 2)),
      ),
    ];

    for (final row in dummyRows) {
      final existingOrder = await db.query(
        'laundry_orders',
        columns: ['id'],
        where: 'invoice_number = ?',
        whereArgs: [row.invoice],
        limit: 1,
      );
      if (existingOrder.isNotEmpty) continue;

      final userId = await db.insert('users', {
        'name': row.name,
        'username': row.username,
        'password_hash': hashPassword('user123'),
        'role': 'user',
        'is_active': 1,
        'created_at': nowText,
        'updated_at': nowText,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      final resolvedUserId = userId == 0
          ? await _userIdByUsername(db, row.username)
          : userId;

      final customerId = await db.insert('customers', {
        'user_id': resolvedUserId,
        'name': row.name,
        'phone': row.phone,
        'address': row.address,
        'notes': 'Pelanggan dummy dari aplikasi user',
        'created_at': nowText,
        'updated_at': nowText,
      });

      final service = _serviceByName(services, row.serviceName);
      final categoryName = await _categoryNameById(
        db,
        service['category_id'] as int? ?? 0,
      );
      final subtotal =
          ((service['price'] as num? ?? 0).toDouble()) *
          row.quantity.toDouble();
      final paidAmount = row.paidAmount.clamp(0, subtotal).toDouble();
      final remainingAmount = (subtotal - paidAmount).toDouble();
      final orderId = await db.insert('laundry_orders', {
        'invoice_number': row.invoice,
        'customer_id': customerId,
        'cashier_id': cashierId,
        'status': row.status,
        'payment_status': row.paymentStatus,
        'subtotal': subtotal,
        'discount_type': 'nominal',
        'discount_value': 0,
        'discount_total': 0,
        'tax_percent': 0,
        'tax_total': 0,
        'grand_total': subtotal,
        'paid_amount': paidAmount,
        'change_amount': 0,
        'remaining_amount': remainingAmount,
        'payment_method': paidAmount > 0 ? 'Transfer' : 'Cash',
        'notes':
            'Pesanan dari rumah\nAlamat jemput: ${row.address}\nCatatan user: Data dummy terintegrasi',
        'created_at': row.createdAt.toIso8601String(),
        'due_at': row.dueAt.toIso8601String(),
        'completed_at': row.completedAt?.toIso8601String(),
        'updated_at': nowText,
      });

      await db.insert('order_items', {
        'order_id': orderId,
        'service_id': service['id'],
        'category_name': categoryName,
        'service_name': service['name'],
        'item_name': service['name'],
        'unit': service['unit'],
        'quantity': row.quantity,
        'unit_price': service['price'],
        'subtotal': subtotal,
        'notes': 'Input dari user rumah',
        'created_at': row.createdAt.toIso8601String(),
      });

      if (paidAmount > 0) {
        await db.insert('payments', {
          'order_id': orderId,
          'amount': paidAmount,
          'method': 'Transfer',
          'payment_status': row.paymentStatus,
          'paid_at': row.createdAt
              .add(const Duration(minutes: 20))
              .toIso8601String(),
          'created_by': cashierId,
          'notes': 'Pembayaran dummy',
        });
      }
    }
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
    await insertDefaultUser(db);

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
      'store_name': 'LaundryUK',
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

  static Future<int?> _firstUserIdByRole(Database db, String role) async {
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'role = ? AND is_active = 1',
      whereArgs: [role],
      orderBy: 'id ASC',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['id'] as int?;
  }

  static Future<int> _userIdByUsername(Database db, String username) async {
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    return rows.first['id'] as int;
  }

  static Map<String, Object?> _serviceByName(
    List<Map<String, Object?>> services,
    String name,
  ) {
    for (final service in services) {
      if (service['name'] == name) return service;
    }
    return services.first;
  }

  static Future<String> _categoryNameById(Database db, int id) async {
    final rows = await db.query(
      'service_categories',
      columns: ['name'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return 'Laundry';
    return rows.first['name'] as String? ?? 'Laundry';
  }
}

class _DummyHomeOrder {
  const _DummyHomeOrder({
    required this.invoice,
    required this.username,
    required this.name,
    required this.phone,
    required this.address,
    required this.serviceName,
    required this.quantity,
    required this.status,
    required this.paymentStatus,
    this.paidAmount = 0,
    required this.createdAt,
    required this.dueAt,
    this.completedAt,
  });

  final String invoice;
  final String username;
  final String name;
  final String phone;
  final String address;
  final String serviceName;
  final num quantity;
  final String status;
  final String paymentStatus;
  final num paidAmount;
  final DateTime createdAt;
  final DateTime dueAt;
  final DateTime? completedAt;
}
