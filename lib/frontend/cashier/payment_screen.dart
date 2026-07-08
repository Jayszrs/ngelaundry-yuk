import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../backend/repositories/audit_log_repository.dart';
import '../../backend/repositories/order_repository.dart';
import '../../backend/services/auth_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../shared/widgets/app_button.dart';
import '../shared/widgets/app_text_field.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _orders = OrderRepository();
  final _amount = TextEditingController();
  final _notes = TextEditingController();
  String _method = AppConstants.paymentMethods.first;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text) ?? -1;
    if (amount < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal pembayaran tidak valid')),
      );
      return;
    }
    setState(() => _saving = true);
    final user = context.read<AuthService>().currentUser!;
    await _orders.applyPayment(
      orderId: widget.orderId,
      amount: amount,
      method: _method,
      createdBy: user.id!,
      notes: _notes.text.trim(),
    );
    await AuditLogRepository().log(
      user,
      'Mencatat pembayaran',
      '${CurrencyFormatter.rupiah(amount)} via $_method',
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: SafeArea(
        child: FutureBuilder(
          future: _orders.findById(widget.orderId),
          builder: (context, snapshot) {
            final order = snapshot.data;
            if (order == null)
              return const Center(child: CircularProgressIndicator());
            _amount.text = _amount.text.isEmpty
                ? order.remainingAmount.toStringAsFixed(0)
                : _amount.text;
            final paid = double.tryParse(_amount.text) ?? 0;
            final remaining = (order.remainingAmount - paid)
                .clamp(0, double.infinity)
                .toDouble();
            final change = paid > order.remainingAmount
                ? paid - order.remainingAmount
                : 0.0;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  order.invoiceNumber,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Total tagihan: ${CurrencyFormatter.rupiah(order.grandTotal)}',
                  style: const TextStyle(color: AppColors.mutedText),
                ),
                Text(
                  'Sisa tagihan: ${CurrencyFormatter.rupiah(order.remainingAmount)}',
                  style: const TextStyle(color: AppColors.mutedText),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _amount,
                  label: 'Nominal dibayar',
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _method,
                  decoration: const InputDecoration(
                    labelText: 'Metode pembayaran',
                  ),
                  items: AppConstants.paymentMethods
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _method = value ?? _method),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _notes,
                  label: 'Catatan pembayaran',
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Text(
                  'Sisa setelah bayar: ${CurrencyFormatter.rupiah(remaining)}',
                ),
                Text('Kembalian: ${CurrencyFormatter.rupiah(change)}'),
                const SizedBox(height: 20),
                AppButton(
                  label: 'Simpan Pembayaran',
                  icon: Icons.save_outlined,
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
