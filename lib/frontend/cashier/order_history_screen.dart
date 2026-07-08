import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../backend/repositories/order_repository.dart';
import '../../backend/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../shared/widgets/empty_state.dart';
import '../shared/widgets/status_badge.dart';
import 'order_detail_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key, this.showAppBar = false});

  final bool showAppBar;

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final _orders = OrderRepository();
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    final isAdmin = context.watch<AuthService>().isAdmin;
    final body = Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Cari invoice atau pelanggan',
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, Object?>>>(
            future: _orders.orderRowsWithNames(
              cashierId: isAdmin ? null : user?.id,
            ),
            builder: (context, snapshot) {
              final keyword = _search.text.toLowerCase();
              final rows = (snapshot.data ?? []).where((row) {
                if (keyword.isEmpty) return true;
                return '${row['invoice_number']} ${row['customer_name']}'
                    .toLowerCase()
                    .contains(keyword);
              }).toList();
              if (rows.isEmpty)
                return const EmptyState(title: 'Riwayat kosong');
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                      '${row['customer_name'] ?? '-'} - ${row['status'] ?? '-'}',
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.rupiah(
                            row['grand_total'] as num? ?? 0,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        StatusBadge(
                          label: row['payment_status'] as String? ?? '-',
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
    if (!widget.showAppBar) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Order')),
      body: SafeArea(child: body),
    );
  }
}
