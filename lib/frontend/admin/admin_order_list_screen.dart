import 'package:flutter/material.dart';

import '../../backend/repositories/order_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../cashier/order_detail_screen.dart';
import '../shared/navigation/admin_navigation.dart';
import '../shared/widgets/empty_state.dart';
import '../shared/widgets/status_badge.dart';

class AdminOrderListScreen extends StatefulWidget {
  const AdminOrderListScreen({super.key});

  @override
  State<AdminOrderListScreen> createState() => _AdminOrderListScreenState();
}

class _AdminOrderListScreenState extends State<AdminOrderListScreen> {
  final _repository = OrderRepository();

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Semua Transaksi',
      child: FutureBuilder<List<Map<String, Object?>>>(
        future: _repository.orderRowsWithNames(),
        builder: (context, snapshot) {
          final rows = snapshot.data ?? [];
          if (rows.isEmpty)
            return const EmptyState(title: 'Belum ada transaksi');
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final row = rows[index];
              return ListTile(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          OrderDetailScreen(orderId: row['id'] as int),
                    ),
                  );
                  setState(() {});
                },
                title: Text(
                  row['invoice_number'] as String? ?? '-',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${row['customer_name'] ?? '-'} - ${row['customer_user_id'] == null ? 'Input kasir' : 'User App'} - Kasir: ${row['cashier_name'] ?? '-'}',
                  style: const TextStyle(color: AppColors.mutedText),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.rupiah(row['grand_total'] as num? ?? 0),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    StatusBadge(label: row['status'] as String? ?? '-'),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
