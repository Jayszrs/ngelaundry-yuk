import 'package:flutter/material.dart';

import '../../backend/services/report_service.dart';
import '../../core/utils/currency_formatter.dart';
import '../shared/navigation/admin_navigation.dart';
import '../shared/widgets/app_card.dart';

class AdminReportScreen extends StatelessWidget {
  const AdminReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final report = ReportService();
    return AdminScaffold(
      title: 'Laporan',
      child: FutureBuilder<Map<String, Object?>>(
        future: report.dashboardToday(),
        builder: (context, snapshot) {
          final data = snapshot.data ?? {};
          final methods =
              (data['methods'] as List?)?.cast<Map<String, Object?>>() ?? [];
          final services =
              (data['top_services'] as List?)?.cast<Map<String, Object?>>() ??
              [];
          final cashiers =
              (data['top_cashiers'] as List?)?.cast<Map<String, Object?>>() ??
              [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _ReportCard('Total order', '${data['total_order'] ?? 0}'),
                  _ReportCard(
                    'Total omzet',
                    CurrencyFormatter.rupiah(data['omzet'] as num? ?? 0),
                  ),
                  _ReportCard(
                    'Pembayaran masuk',
                    CurrencyFormatter.rupiah(data['paid'] as num? ?? 0),
                  ),
                  _ReportCard('Lunas', '${data['paid_count'] ?? 0}'),
                  _ReportCard('Belum lunas', '${data['unpaid_count'] ?? 0}'),
                ],
              ),
              const SizedBox(height: 18),
              _Section(
                title: 'Metode pembayaran',
                rows: methods,
                titleKey: 'method',
                valueKey: 'total',
                currency: true,
              ),
              _Section(
                title: 'Layanan terlaris',
                rows: services,
                titleKey: 'service_name',
                valueKey: 'qty',
              ),
              _Section(
                title: 'Kasir aktif',
                rows: cashiers,
                titleKey: 'name',
                valueKey: 'total',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width > 700
          ? 210
          : (MediaQuery.sizeOf(context).width - 44) / 2,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.rows,
    required this.titleKey,
    required this.valueKey,
    this.currency = false,
  });
  final String title;
  final List<Map<String, Object?>> rows;
  final String titleKey;
  final String valueKey;
  final bool currency;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (rows.isEmpty) const Text('Belum ada data'),
          ...rows.map(
            (row) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text('${row[titleKey] ?? '-'}'),
              trailing: Text(
                currency
                    ? CurrencyFormatter.rupiah(row[valueKey] as num? ?? 0)
                    : '${row[valueKey] ?? 0}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
