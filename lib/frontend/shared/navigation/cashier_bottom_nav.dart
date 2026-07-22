import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../backend/services/auth_service.dart';
import '../../auth/login_screen.dart';
import '../../cashier/cashier_dashboard_screen.dart';
import '../../cashier/create_order_screen.dart';
import '../../cashier/order_history_screen.dart';

class CashierHome extends StatefulWidget {
  const CashierHome({super.key});

  static const routeName = '/cashier';

  @override
  State<CashierHome> createState() => _CashierHomeState();
}

class _CashierHomeState extends State<CashierHome> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const CashierDashboardScreen(),
      const CreateOrderScreen(),
      const OrderHistoryScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir LaundryUK'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await context.read<AuthService>().logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  LoginScreen.routeName,
                  (_) => false,
                );
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_business_outlined),
            label: 'Order',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }
}
