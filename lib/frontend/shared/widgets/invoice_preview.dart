import 'package:flutter/material.dart';

import '../../../backend/models/customer_model.dart';
import '../../../backend/models/laundry_order_model.dart';
import '../../../backend/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import 'app_card.dart';
import 'status_badge.dart';

class InvoicePreview extends StatelessWidget {
  const InvoicePreview({
    super.key,
    required this.order,
    required this.customer,
    required this.cashier,
    required this.settings,
  });

  final LaundryOrderModel order;
  final CustomerModel? customer;
  final UserModel? cashier;
  final Map<String, String> settings;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.local_laundry_service,
                color: AppColors.primaryBlue,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settings['store_name'] ?? 'LaundryKasir Pro',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      settings['store_address'] ?? '',
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                    Text(
                      settings['store_phone'] ?? '',
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              StatusBadge(label: order.paymentStatus),
            ],
          ),
          const Divider(height: 28),
          _Line('Invoice', order.invoiceNumber),
          _Line('Tanggal', DateFormatter.dateTime(order.createdAt)),
          _Line('Estimasi selesai', DateFormatter.dateTime(order.dueAt)),
          _Line('Kasir', cashier?.name ?? '-'),
          _Line('Pelanggan', customer?.name ?? '-'),
          if ((customer?.phone ?? '').isNotEmpty)
            _Line('No. HP', customer!.phone),
          const SizedBox(height: 14),
          Text(
            'Item Laundry',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.serviceName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 1)} ${item.unit} x ${CurrencyFormatter.rupiah(item.unitPrice)}',
                          style: const TextStyle(color: AppColors.mutedText),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.rupiah(item.subtotal),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 26),
          _Line('Subtotal', CurrencyFormatter.rupiah(order.subtotal)),
          _Line('Diskon', CurrencyFormatter.rupiah(order.discountTotal)),
          _Line('Pajak', CurrencyFormatter.rupiah(order.taxTotal)),
          _Line(
            'Grand total',
            CurrencyFormatter.rupiah(order.grandTotal),
            bold: true,
          ),
          _Line('Dibayar', CurrencyFormatter.rupiah(order.paidAmount)),
          _Line(
            order.remainingAmount > 0 ? 'Sisa bayar' : 'Kembalian',
            CurrencyFormatter.rupiah(
              order.remainingAmount > 0
                  ? order.remainingAmount
                  : order.changeAmount,
            ),
          ),
          if (order.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Catatan: ${order.notes}'),
          ],
          const SizedBox(height: 18),
          Center(
            child: Text(
              settings['invoice_note'] ??
                  'Terima kasih telah menggunakan layanan kami',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mutedText),
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.mutedText),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
