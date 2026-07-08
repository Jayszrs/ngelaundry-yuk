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
import '../../backend/services/auth_service.dart';
import '../../backend/services/invoice_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../shared/widgets/app_button.dart';
import '../shared/widgets/app_card.dart';
import '../shared/widgets/app_text_field.dart';
import 'customer_list_screen.dart';
import 'invoice_screen.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key, this.showAppBar = false});

  final bool showAppBar;

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _customerRepository = CustomerRepository();
  final _serviceRepository = ServiceRepository();
  final _orderRepository = OrderRepository();
  final _settingsRepository = SettingRepository();
  final _notes = TextEditingController();
  final _discount = TextEditingController(text: '0');

  List<CustomerModel> _customers = [];
  List<ServiceCategoryModel> _categories = [];
  List<ServiceModel> _services = [];
  final List<_OrderLine> _lines = [];
  int? _customerId;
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
    _notes.dispose();
    _discount.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final customers = await _customerRepository.search();
    final categories = await _serviceRepository.categories(activeOnly: true);
    final services = await _serviceRepository.services(activeOnly: true);
    final settings = await _settingsRepository.allAsMap();
    if (!mounted) return;
    setState(() {
      _customers = customers;
      _categories = categories;
      _services = services;
      _customerId =
          _customerId ?? (customers.isNotEmpty ? customers.first.id : null);
      _taxEnabled = settings['tax_enabled'] == 'true';
      _taxPercent = double.tryParse(settings['tax_percent'] ?? '0') ?? 0;
      if (_lines.isEmpty && services.isNotEmpty && categories.isNotEmpty) {
        _lines.add(
          _OrderLine(service: services.first, category: categories.first),
        );
      }
      _loading = false;
    });
  }

  double get _subtotal => _lines.fold(0, (sum, line) => sum + line.subtotal);
  double get _discountTotal =>
      (double.tryParse(_discount.text) ?? 0).clamp(0, _subtotal).toDouble();
  double get _taxTotal =>
      _taxEnabled ? ((_subtotal - _discountTotal) * _taxPercent / 100) : 0;
  double get _grandTotal => _subtotal - _discountTotal + _taxTotal;

  Future<void> _pickCustomer() async {
    final id = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => const CustomerListScreen(pickMode: true),
      ),
    );
    if (id != null) {
      await _load();
      setState(() => _customerId = id);
    }
  }

  void _addLine() {
    if (_services.isEmpty || _categories.isEmpty) return;
    setState(
      () => _lines.add(
        _OrderLine(service: _services.first, category: _categories.first),
      ),
    );
  }

  Future<void> _save() async {
    if (_customerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih pelanggan terlebih dahulu')),
      );
      return;
    }
    if (_lines.isEmpty || _lines.any((line) => line.quantity <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order minimal punya 1 item dengan qty lebih dari 0'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final user = context.read<AuthService>().currentUser!;
      final invoice = await InvoiceService().nextInvoiceNumber();
      final maxHours = _lines
          .map((line) => line.service.estimatedHours)
          .fold<int>(0, (a, b) => a > b ? a : b);
      final now = DateTime.now();
      final order = LaundryOrderModel(
        invoiceNumber: invoice,
        customerId: _customerId!,
        cashierId: user.id!,
        subtotal: _subtotal,
        discountValue: double.tryParse(_discount.text) ?? 0,
        discountTotal: _discountTotal,
        taxPercent: _taxEnabled ? _taxPercent : 0,
        taxTotal: _taxTotal,
        grandTotal: _grandTotal,
        remainingAmount: _grandTotal,
        notes: _notes.text.trim(),
        createdAt: now,
        dueAt: now.add(Duration(hours: maxHours == 0 ? 48 : maxHours)),
        updatedAt: now,
        items: _lines.map((line) => line.toItem()).toList(),
      );
      final id = await _orderRepository.create(order);
      await AuditLogRepository().log(user, 'Membuat order', invoice);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => InvoiceScreen(orderId: id)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pelanggan',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      value: _customerId,
                      decoration: const InputDecoration(
                        labelText: 'Pilih pelanggan',
                      ),
                      items: _customers
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _customerId = value),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _pickCustomer,
                      icon: const Icon(Icons.person_add_alt),
                      label: const Text('Pilih / Tambah Pelanggan'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Item Laundry',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _addLine,
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: 'Tambah item',
                  ),
                ],
              ),
              ..._lines.asMap().entries.map(
                (entry) => _lineCard(entry.key, entry.value),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  children: [
                    AppTextField(
                      controller: _discount,
                      label: 'Diskon nominal',
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _notes,
                      label: 'Catatan order',
                      maxLines: 3,
                    ),
                    const Divider(height: 26),
                    _SummaryLine(
                      'Subtotal',
                      CurrencyFormatter.rupiah(_subtotal),
                    ),
                    _SummaryLine(
                      'Diskon',
                      CurrencyFormatter.rupiah(_discountTotal),
                    ),
                    _SummaryLine('Pajak', CurrencyFormatter.rupiah(_taxTotal)),
                    _SummaryLine(
                      'Grand total',
                      CurrencyFormatter.rupiah(_grandTotal),
                      bold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AppButton(
                label: 'Simpan Order',
                icon: Icons.save_outlined,
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          );
    if (!widget.showAppBar) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Order')),
      body: SafeArea(child: body),
    );
  }

  Widget _lineCard(int index, _OrderLine line) {
    final services = _services
        .where((service) => service.categoryId == line.category.id)
        .toList();
    final selectedService = services.any((s) => s.id == line.service.id)
        ? line.service.id
        : (services.isEmpty ? null : services.first.id);
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Item ${index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                onPressed: _lines.length == 1
                    ? null
                    : () => setState(() => _lines.removeAt(index).dispose()),
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.dangerRed,
                ),
              ),
            ],
          ),
          DropdownButtonFormField<int>(
            value: line.category.id,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: _categories
                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                .toList(),
            onChanged: (value) {
              final category = _categories.firstWhere((c) => c.id == value);
              final service = _services.firstWhere(
                (s) => s.categoryId == category.id,
                orElse: () => _services.first,
              );
              setState(() => line.setCategory(category, service));
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: selectedService,
            decoration: const InputDecoration(labelText: 'Layanan'),
            items: services
                .map(
                  (s) => DropdownMenuItem(
                    value: s.id,
                    child: Text(
                      '${s.name} - ${CurrencyFormatter.rupiah(s.price)}/${s.unit}',
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              final service = _services.firstWhere((s) => s.id == value);
              setState(() => line.setService(service));
            },
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: line.quantityController,
            label: 'Qty / berat (${line.service.unit})',
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: line.notesController,
            label: 'Catatan item',
            maxLines: 2,
          ),
          const SizedBox(height: 10),
          _SummaryLine(
            'Subtotal item',
            CurrencyFormatter.rupiah(line.subtotal),
            bold: true,
          ),
        ],
      ),
    );
  }
}

class _OrderLine {
  _OrderLine({required this.service, required this.category}) {
    quantityController.text = '1';
  }

  ServiceModel service;
  ServiceCategoryModel category;
  final quantityController = TextEditingController();
  final notesController = TextEditingController();

  double get quantity => double.tryParse(quantityController.text) ?? 0;
  double get subtotal => quantity * service.price;

  void setService(ServiceModel value) => service = value;

  void setCategory(ServiceCategoryModel newCategory, ServiceModel newService) {
    category = newCategory;
    service = newService;
  }

  OrderItemModel toItem() => OrderItemModel(
    serviceId: service.id!,
    categoryName: category.name,
    serviceName: service.name,
    itemName: service.name,
    unit: service.unit,
    quantity: quantity,
    unitPrice: service.price,
    subtotal: subtotal,
    notes: notesController.text.trim(),
    createdAt: DateTime.now(),
  );

  void dispose() {
    quantityController.dispose();
    notesController.dispose();
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine(this.label, this.value, {this.bold = false});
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
