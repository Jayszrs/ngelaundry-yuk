import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../backend/models/service_model.dart';
import '../../backend/repositories/audit_log_repository.dart';
import '../../backend/repositories/service_repository.dart';
import '../../backend/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../shared/navigation/admin_navigation.dart';
import '../shared/widgets/app_text_field.dart';
import '../shared/widgets/status_badge.dart';

class ManageServicesScreen extends StatefulWidget {
  const ManageServicesScreen({super.key});

  @override
  State<ManageServicesScreen> createState() => _ManageServicesScreenState();
}

class _ManageServicesScreenState extends State<ManageServicesScreen> {
  final _repository = ServiceRepository();

  Future<void> _openForm(ServiceModel? service) async {
    final categories = await _repository.categories(activeOnly: true);
    if (!mounted || categories.isEmpty) return;
    var categoryId = service?.categoryId ?? categories.first.id!;
    final name = TextEditingController(text: service?.name ?? '');
    final unit = TextEditingController(text: service?.unit ?? 'pcs');
    final price = TextEditingController(
      text: service == null ? '' : service.price.toStringAsFixed(0),
    );
    final hours = TextEditingController(
      text: '${service?.estimatedHours ?? 48}',
    );
    var active = service?.isActive ?? true;
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(service == null ? 'Tambah Layanan' : 'Edit Layanan'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: categoryId,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id!,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setDialogState(() => categoryId = value ?? categoryId),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: name,
                    label: 'Nama layanan',
                    validator: (v) =>
                        (v ?? '').isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: unit,
                    label: 'Unit',
                    validator: (v) =>
                        (v ?? '').isEmpty ? 'Unit wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: price,
                    label: 'Harga',
                    keyboardType: TextInputType.number,
                    validator: (v) => (double.tryParse(v ?? '') ?? -1) < 0
                        ? 'Harga tidak valid'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: hours,
                    label: 'Estimasi jam',
                    keyboardType: TextInputType.number,
                  ),
                  SwitchListTile(
                    value: active,
                    onChanged: (value) => setDialogState(() => active = value),
                    title: const Text('Layanan aktif'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final now = DateTime.now();
                await _repository.saveService(
                  ServiceModel(
                    id: service?.id,
                    categoryId: categoryId,
                    name: name.text,
                    unit: unit.text,
                    price: double.tryParse(price.text) ?? 0,
                    estimatedHours: int.tryParse(hours.text) ?? 48,
                    isActive: active,
                    createdAt: service?.createdAt ?? now,
                    updatedAt: now,
                  ),
                );
                await AuditLogRepository().log(
                  context.read<AuthService>().currentUser,
                  'Mengubah layanan',
                  name.text,
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext, true);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    unit.dispose();
    price.dispose();
    hours.dispose();
    if (saved == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Kelola Layanan',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      child: FutureBuilder<List<ServiceModel>>(
        future: _repository.services(),
        builder: (context, snapshot) {
          final services = snapshot.data ?? [];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: services.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final service = services[index];
              return ListTile(
                title: Text(
                  service.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${CurrencyFormatter.rupiah(service.price)} / ${service.unit} - ${service.estimatedHours} jam',
                  style: const TextStyle(color: AppColors.mutedText),
                ),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    StatusBadge(label: service.isActive ? 'Aktif' : 'Nonaktif'),
                    IconButton(
                      onPressed: () => _openForm(service),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
