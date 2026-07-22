import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../backend/models/customer_model.dart';
import '../../backend/models/laundry_order_model.dart';
import '../../backend/models/order_item_model.dart';
import '../../backend/models/service_category_model.dart';
import '../../backend/models/service_model.dart';
import '../../backend/repositories/audit_log_repository.dart';
import '../../backend/repositories/customer_repository.dart';
import '../../backend/repositories/order_repository.dart';
import '../../backend/repositories/service_repository.dart';
import '../../backend/repositories/setting_repository.dart';
import '../../backend/repositories/user_repository.dart';
import '../../backend/services/auth_service.dart';
import '../../backend/services/invoice_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/validators.dart';
import '../auth/login_screen.dart';
import '../shared/widgets/app_button.dart';
import '../shared/widgets/app_card.dart';
import '../shared/widgets/app_text_field.dart';
import '../shared/widgets/brand_logo.dart';
import '../shared/widgets/empty_state.dart';
import '../shared/widgets/status_badge.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customers = CustomerRepository();
  final _orders = OrderRepository();
  final _services = ServiceRepository();
  final _settings = SettingRepository();
  final _users = UserRepository();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _notes = TextEditingController();

  CustomerModel? _customer;
  List<ServiceCategoryModel> _categories = [];
  List<ServiceModel> _serviceRows = [];
  int? _serviceId;
  bool _loading = true;
  bool _saving = false;
  bool _taxEnabled = false;
  double _taxPercent = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final user = context.read<AuthService>().currentUser!;
    final customer = await _customers.findByUserId(user.id!);
    final categories = await _services.categories(activeOnly: true);
    final services = await _services.services(activeOnly: true);
    final settings = await _settings.allAsMap();
    if (!mounted) return;
    setState(() {
      _customer = customer;
      _categories = categories;
      _serviceRows = services;
      _serviceId ??= services.isEmpty ? null : services.first.id;
      _taxEnabled = settings['tax_enabled'] == 'true';
      _taxPercent = double.tryParse(settings['tax_percent'] ?? '0') ?? 0;
      _name.text = customer?.name ?? user.name;
      _phone.text = customer?.phone ?? '';
      _address.text = customer?.address ?? '';
      _loading = false;
    });
  }

  ServiceModel? get _selectedService {
    if (_serviceId == null) return null;
    for (final service in _serviceRows) {
      if (service.id == _serviceId) return service;
    }
    return null;
  }

  double get _qty => double.tryParse(_quantity.text) ?? 0;
  double get _subtotal => (_selectedService?.price ?? 0) * _qty;
  double get _taxTotal => _taxEnabled ? (_subtotal * _taxPercent / 100) : 0;
  double get _grandTotal => _subtotal + _taxTotal;

  Future<void> _createPickupOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final service = _selectedService;
    if (service == null || _qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih layanan dan isi qty yang valid')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final user = context.read<AuthService>().currentUser!;
      final now = DateTime.now();
      final customer = CustomerModel(
        id: _customer?.id,
        userId: user.id,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        address: _address.text.trim(),
        notes: 'Akun user: ${user.username}',
        createdAt: _customer?.createdAt ?? now,
        updatedAt: now,
      );
      final customerId = await _customers.save(customer);
      final cashierId = await _users.firstActiveCashierId() ?? user.id!;
      final category = _categories.firstWhere(
        (row) => row.id == service.categoryId,
        orElse: () => ServiceCategoryModel(
          id: service.categoryId,
          name: 'Laundry',
          createdAt: now,
          updatedAt: now,
        ),
      );
      final invoice = await InvoiceService().nextInvoiceNumber();
      final pickupNotes = [
        'Pesanan dari rumah',
        'Alamat jemput: ${_address.text.trim()}',
        if (_notes.text.trim().isNotEmpty)
          'Catatan user: ${_notes.text.trim()}',
      ].join('\n');
      final order = LaundryOrderModel(
        invoiceNumber: invoice,
        customerId: customerId,
        cashierId: cashierId,
        status: 'Menunggu Jemput',
        subtotal: _subtotal,
        taxPercent: _taxEnabled ? _taxPercent : 0,
        taxTotal: _taxTotal,
        grandTotal: _grandTotal,
        remainingAmount: _grandTotal,
        notes: pickupNotes,
        createdAt: now,
        dueAt: now.add(Duration(hours: service.estimatedHours)),
        updatedAt: now,
        items: [
          OrderItemModel(
            serviceId: service.id!,
            categoryName: category.name,
            serviceName: service.name,
            itemName: service.name,
            unit: service.unit,
            quantity: _qty,
            unitPrice: service.price,
            subtotal: _subtotal,
            notes: _notes.text.trim(),
            createdAt: now,
          ),
        ],
      );
      await _orders.create(order);
      await AuditLogRepository().log(user, 'Membuat pesanan rumah', invoice);
      if (!mounted) return;
      setState(() {
        _customer = customer;
        _notes.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan jemput berhasil dibuat')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    await context.read<AuthService>().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      LoginScreen.routeName,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laundry dari Rumah'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () async => setState(() {}),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Center(child: BrandLogo(width: 220)),
                          const SizedBox(height: 12),
                          Text(
                            'Halo, ${user?.name ?? 'User'}',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Buat pesanan jemput dan pantau estimasi selesai dari sini.',
                            style: TextStyle(color: AppColors.mutedText),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppCard(child: _orderForm()),
                    const SizedBox(height: 18),
                    Text(
                      'Status laundry kamu',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _OrderList(orders: _orders, userId: user!.id!),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _orderForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pesan jemput',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _name,
            label: 'Nama penerima',
            validator: (value) => Validators.required(value, 'Nama'),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _phone,
            label: 'No. HP / WhatsApp',
            keyboardType: TextInputType.phone,
            validator: (value) => Validators.required(value, 'No. HP'),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _address,
            label: 'Alamat jemput',
            maxLines: 2,
            validator: (value) => Validators.required(value, 'Alamat'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: _serviceId,
            decoration: const InputDecoration(labelText: 'Layanan'),
            items: _serviceRows
                .map(
                  (service) => DropdownMenuItem(
                    value: service.id,
                    child: Text(
                      '${service.name} - ${CurrencyFormatter.rupiah(service.price)}/${service.unit}',
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _serviceId = value),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _quantity,
            label: 'Qty / estimasi berat',
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            validator: (value) => Validators.required(value, 'Qty'),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _notes,
            label: 'Catatan pakaian / barang',
            maxLines: 2,
          ),
          const Divider(height: 28),
          _SummaryRow('Estimasi biaya', CurrencyFormatter.rupiah(_grandTotal)),
          if (_selectedService != null)
            _SummaryRow(
              'Estimasi selesai',
              DateFormatter.dateTime(
                DateTime.now().add(
                  Duration(hours: _selectedService!.estimatedHours),
                ),
              ),
            ),
          const SizedBox(height: 14),
          AppButton(
            label: 'Pesan Jemput',
            icon: Icons.local_shipping_outlined,
            isLoading: _saving,
            onPressed: _createPickupOrder,
          ),
        ],
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.orders, required this.userId});

  final OrderRepository orders;
  final int userId;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, Object?>>>(
      future: orders.orderRowsWithNames(customerUserId: userId),
      builder: (context, snapshot) {
        final rows = snapshot.data ?? [];
        if (rows.isEmpty) {
          return const EmptyState(title: 'Belum ada pesanan');
        }
        return Column(
          children: rows.map((row) => _OrderStatusCard(row: row)).toList(),
        );
      },
    );
  }
}

class _OrderStatusCard extends StatelessWidget {
  const _OrderStatusCard({required this.row});

  final Map<String, Object?> row;

  @override
  Widget build(BuildContext context) {
    final dueAt =
        DateTime.tryParse(row['due_at'] as String? ?? '') ?? DateTime.now();
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  row['invoice_number'] as String? ?? '-',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              StatusBadge(label: row['status'] as String? ?? '-'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Selesai sekitar ${DateFormatter.dateTime(dueAt)}',
            style: const TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 8),
          _SummaryRow(
            'Estimasi total',
            CurrencyFormatter.rupiah(row['grand_total'] as num? ?? 0),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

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
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
