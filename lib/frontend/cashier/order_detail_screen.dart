import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../backend/models/laundry_order_model.dart';
import '../../backend/repositories/audit_log_repository.dart';
import '../../backend/repositories/customer_repository.dart';
import '../../backend/repositories/order_repository.dart';
import '../../backend/services/auth_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../shared/widgets/app_button.dart';
import '../shared/widgets/app_card.dart';
import '../shared/widgets/status_badge.dart';
import 'invoice_screen.dart';
import 'payment_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final _orders = OrderRepository();
  final _customers = CustomerRepository();

  Future<void> _updateStatus(LaundryOrderModel order, String status) async {
    await _orders.updateStatus(order.id!, status);
    await AuditLogRepository().log(
      context.read<AuthService>().currentUser,
      'Mengubah status order',
      '${order.invoiceNumber} menjadi $status',
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Order')),
      body: SafeArea(
        child: FutureBuilder<LaundryOrderModel?>(
          future: _orders.findById(widget.orderId),
          builder: (context, snapshot) {
            final order = snapshot.data;
            if (order == null)
              return const Center(child: CircularProgressIndicator());
            return FutureBuilder(
              future: _customers.findById(order.customerId),
              builder: (context, customerSnapshot) {
                final customer = customerSnapshot.data;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  order.invoiceNumber,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              StatusBadge(label: order.paymentStatus),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            customer?.name ?? '-',
                            style: const TextStyle(color: AppColors.mutedText),
                          ),
                          if ((customer?.phone ?? '').isNotEmpty)
                            Text(
                              'HP: ${customer!.phone}',
                              style: const TextStyle(
                                color: AppColors.mutedText,
                              ),
                            ),
                          if ((customer?.address ?? '').isNotEmpty)
                            Text(
                              'Alamat: ${customer!.address}',
                              style: const TextStyle(
                                color: AppColors.mutedText,
                              ),
                            ),
                          Text(
                            'Dibuat: ${DateFormatter.dateTime(order.createdAt)}',
                            style: const TextStyle(color: AppColors.mutedText),
                          ),
                          Text(
                            'Estimasi: ${DateFormatter.dateTime(order.dueAt)}',
                            style: const TextStyle(color: AppColors.mutedText),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: order.status,
                      decoration: const InputDecoration(
                        labelText: 'Status laundry',
                      ),
                      items: AppConstants.orderStatuses
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) _updateStatus(order, value);
                      },
                    ),
                    const SizedBox(height: 12),
                    if (order.notes.isNotEmpty) ...[
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Catatan jemput',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Text(order.notes),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Item',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          ...order.items.map(
                            (item) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(item.serviceName),
                              subtitle: Text(
                                '${item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 1)} ${item.unit} x ${CurrencyFormatter.rupiah(item.unitPrice)}',
                              ),
                              trailing: Text(
                                CurrencyFormatter.rupiah(item.subtotal),
                              ),
                            ),
                          ),
                          const Divider(),
                          _Row(
                            'Subtotal',
                            CurrencyFormatter.rupiah(order.subtotal),
                          ),
                          _Row(
                            'Diskon',
                            CurrencyFormatter.rupiah(order.discountTotal),
                          ),
                          _Row(
                            'Pajak',
                            CurrencyFormatter.rupiah(order.taxTotal),
                          ),
                          _Row(
                            'Grand total',
                            CurrencyFormatter.rupiah(order.grandTotal),
                            bold: true,
                          ),
                          _Row(
                            'Dibayar',
                            CurrencyFormatter.rupiah(order.paidAmount),
                          ),
                          _Row(
                            'Sisa',
                            CurrencyFormatter.rupiah(order.remainingAmount),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppButton(
                      label: 'Lihat Invoice',
                      icon: Icons.receipt_long_outlined,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              InvoiceScreen(orderId: widget.orderId),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      label: 'Catat Pembayaran',
                      icon: Icons.payments_outlined,
                      onPressed: order.paymentStatus == 'Lunas'
                          ? null
                          : () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PaymentScreen(orderId: widget.orderId),
                                ),
                              );
                              setState(() {});
                            },
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
