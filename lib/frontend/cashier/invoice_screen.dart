import 'package:flutter/material.dart';

import '../../backend/models/customer_model.dart';
import '../../backend/models/laundry_order_model.dart';
import '../../backend/models/user_model.dart';
import '../../backend/repositories/customer_repository.dart';
import '../../backend/repositories/order_repository.dart';
import '../../backend/repositories/setting_repository.dart';
import '../../backend/repositories/user_repository.dart';
import '../shared/widgets/app_button.dart';
import '../shared/widgets/invoice_preview.dart';
import 'payment_screen.dart';

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  final _orders = OrderRepository();
  final _customers = CustomerRepository();
  final _users = UserRepository();
  final _settings = SettingRepository();

  Future<
    ({
      LaundryOrderModel order,
      CustomerModel? customer,
      UserModel? cashier,
      Map<String, String> settings,
    })
  >
  _load() async {
    final order = await _orders.findById(widget.orderId);
    if (order == null) throw Exception('Order tidak ditemukan');
    return (
      order: order,
      customer: await _customers.findById(order.customerId),
      cashier: await _users.findById(order.cashierId),
      settings: await _settings.allAsMap(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice Preview')),
      body: SafeArea(
        child:
            FutureBuilder<
              ({
                LaundryOrderModel order,
                CustomerModel? customer,
                UserModel? cashier,
                Map<String, String> settings,
              })
            >(
              future: _load(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final data = snapshot.data!;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    InvoicePreview(
                      order: data.order,
                      customer: data.customer,
                      cashier: data.cashier,
                      settings: data.settings,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Kembali'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Invoice siap untuk screenshot/print.',
                                    ),
                                  ),
                                ),
                            icon: const Icon(Icons.print_outlined),
                            label: const Text('Print'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      label: data.order.paymentStatus == 'Lunas'
                          ? 'Pembayaran Lunas'
                          : 'Catat Pembayaran',
                      icon: Icons.payments_outlined,
                      onPressed: data.order.paymentStatus == 'Lunas'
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
            ),
      ),
    );
  }
}
