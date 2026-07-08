import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../backend/repositories/order_repository.dart';
import '../../backend/services/auth_service.dart';
import '../../backend/services/report_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../shared/navigation/admin_navigation.dart';
import '../shared/widgets/app_card.dart';
import 'admin_order_list_screen.dart';
import 'admin_report_screen.dart';
import 'admin_setting_screen.dart';
import 'audit_log_screen.dart';
import 'manage_cashier_screen.dart';
import 'manage_categories_screen.dart';
import 'manage_services_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _report = ReportService();
  final _orders = OrderRepository();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    return AdminScaffold(
      title: 'Dashboard Admin',
      child: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Halo, ${user?.name ?? 'Admin'}',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pantau transaksi, kasir, layanan, dan laporan laundry.',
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
                    _StatCard(
                      label: 'Omzet hari ini',
                      value: CurrencyFormatter.rupiah(
                        data['paid'] as num? ?? 0,
                      ),
                      icon: Icons.payments_outlined,
                    ),
                    _StatCard(
                      label: 'Order hari ini',
                      value: '${data['total_order'] ?? 0}',
                      icon: Icons.receipt_long_outlined,
                    ),
                    _StatCard(
                      label: 'Belum selesai',
                      value: '${data['open_orders'] ?? 0}',
                      icon: Icons.pending_actions_outlined,
                    ),
                    _StatCard(
                      label: 'Siap diambil',
                      value: '${data['ready_orders'] ?? 0}',
                      icon: Icons.inventory_2_outlined,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
              childAspectRatio: 1.45,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _Shortcut(
                  'Kelola Kasir',
                  Icons.people_alt_outlined,
                  const ManageCashierScreen(),
                ),
                _Shortcut(
                  'Kelola Layanan',
                  Icons.local_laundry_service_outlined,
                  const ManageServicesScreen(),
                ),
                _Shortcut(
                  'Kategori',
                  Icons.category_outlined,
                  const ManageCategoriesScreen(),
                ),
                _Shortcut(
                  'Semua Transaksi',
                  Icons.receipt_outlined,
                  const AdminOrderListScreen(),
                ),
                _Shortcut(
                  'Laporan',
                  Icons.bar_chart_outlined,
                  const AdminReportScreen(),
                ),
                _Shortcut(
                  'Pengaturan',
                  Icons.settings_outlined,
                  const AdminSettingScreen(),
                ),
                _Shortcut(
                  'Audit Log',
                  Icons.history_outlined,
                  const AuditLogScreen(),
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
              future: _orders.orderRowsWithNames(),
              builder: (context, snapshot) {
                final rows = (snapshot.data ?? []).take(5).toList();
                if (rows.isEmpty)
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Belum ada transaksi.'),
                  );
                return Column(
                  children: rows.map((row) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(row['invoice_number'] as String? ?? '-'),
                      subtitle: Text(
                        '${row['customer_name'] ?? '-'} - ${row['status'] ?? '-'}',
                      ),
                      trailing: Text(
                        CurrencyFormatter.rupiah(
                          row['grand_total'] as num? ?? 0,
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width > 700
          ? 220
          : (MediaQuery.sizeOf(context).width - 44) / 2,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.darkBlue),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(label, style: const TextStyle(color: AppColors.mutedText)),
          ],
        ),
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(this.label, this.icon, this.screen);

  final String label;
  final IconData icon;
  final Widget screen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primaryBlue, size: 30),
            const SizedBox(height: 10),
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
