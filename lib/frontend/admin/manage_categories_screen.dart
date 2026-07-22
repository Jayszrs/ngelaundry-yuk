import 'package:flutter/material.dart';

import '../../backend/models/service_category_model.dart';
import '../../backend/repositories/service_repository.dart';
import '../shared/navigation/admin_navigation.dart';
import '../shared/widgets/app_text_field.dart';
import '../shared/widgets/status_badge.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  final _repository = ServiceRepository();

  Future<void> _openForm(ServiceCategoryModel? category) async {
    final name = TextEditingController(text: category?.name ?? '');
    final description = TextEditingController(
      text: category?.description ?? '',
    );
    var active = category?.isActive ?? true;
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(category == null ? 'Tambah Kategori' : 'Edit Kategori'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: name,
                    label: 'Nama kategori',
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Nama wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: description,
                    label: 'Deskripsi',
                    maxLines: 2,
                  ),
                  SwitchListTile(
                    value: active,
                    onChanged: (value) => setDialogState(() => active = value),
                    title: const Text('Kategori aktif'),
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
                await _repository.saveCategory(
                  ServiceCategoryModel(
                    id: category?.id,
                    name: name.text.trim(),
                    description: description.text.trim(),
                    isActive: active,
                    createdAt: category?.createdAt ?? now,
                    updatedAt: now,
                  ),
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
    description.dispose();
    if (saved == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Kategori Laundry',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      child: FutureBuilder<List<ServiceCategoryModel>>(
        future: _repository.categories(),
        builder: (context, snapshot) {
          final categories = snapshot.data ?? [];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final category = categories[index];
              return ListTile(
                title: Text(
                  category.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(category.description),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    StatusBadge(
                      label: category.isActive ? 'Aktif' : 'Nonaktif',
                    ),
                    IconButton(
                      onPressed: () => _openForm(category),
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
