import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../backend/repositories/order_repository.dart';
import '../../backend/services/auth_service.dart';
import '../../backend/services/report_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../shared/widgets/app_card.dart';
import 'create_order_screen.dart';
import 'customer_form_screen.dart';
import 'order_detail_screen.dart';
import 'order_history_screen.dart';

class CashierDashboardScreen extends StatefulWidget {
  const CashierDashboardScreen({super.key});

  @override
  State<CashierDashboardScreen> createState() => _CashierDashboardScreenState();
}

class _CashierDashboardScreenState extends State<CashierDashboardScreen> {
  final _report = ReportService();
  final _orders = OrderRepository();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Halo, ${user?.name ?? 'Kasir'}',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pantau request jemput, buat order, dan proses pembayaran hari ini.',
            style: TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 16),
          FutureBuilder<Map<String, Object?>>(
            future: _report.dashboardToday(),
            builder: (context, snapshot) {
              final data = snapshot.data ?? {};
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _MiniStat(
                    'Order masuk',
                    '${data['total_order'] ?? 0}',
                    Icons.receipt_outlined,
                  ),
                  _MiniStat(
                    'Siap diambil',
                    '${data['ready_orders'] ?? 0}',
                    Icons.inventory_2_outlined,
                  ),
                  _MiniStat(
                    'Belum selesai',
                    '${data['open_orders'] ?? 0}',
                    Icons.pending_actions_outlined,
                  ),
                  _MiniStat(
                    'Pembayaran',
                    CurrencyFormatter.rupiah(data['paid'] as num? ?? 0),
                    Icons.payments_outlined,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.55,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _Action(
                'Buat Order',
                Icons.add_business_outlined,
                const CreateOrderScreen(showAppBar: true),
              ),
              _Action(
                'Request Jemput',
                Icons.local_shipping_outlined,
                const OrderHistoryScreen(showAppBar: true),
              ),
              _Action(
                'Tambah Pelanggan',
                Icons.person_add_alt,
                const CustomerFormScreen(),
              ),
              _Action(
                'Riwayat Order',
                Icons.receipt_long_outlined,
                const OrderHistoryScreen(showAppBar: true),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Order terbaru',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          FutureBuilder<List<Map<String, Object?>>>(
            future: _orders.orderRowsWithNames(cashierId: user?.id),
            builder: (context, snapshot) {
              final rows = (snapshot.data ?? []).take(6).toList();
              if (rows.isEmpty)
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Belum ada order.'),
                );
              return Column(
                children: rows.map((row) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            OrderDetailScreen(orderId: row['id'] as int),
                      ),
                    ),
                    title: Text(row['invoice_number'] as String? ?? '-'),
                    subtitle: Text(
                      '${row['customer_name'] ?? '-'} - ${row['status'] ?? '-'}',
                    ),
                    trailing: Text(
                      CurrencyFormatter.rupiah(row['grand_total'] as num? ?? 0),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value, this.icon);
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.sizeOf(context).width - 44) / 2,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.darkBlue),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.label, this.icon, this.screen);
  final String label;
  final IconData icon;
  final Widget screen;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: InkWell(
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primaryBlue),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
