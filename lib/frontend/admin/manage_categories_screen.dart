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
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _CategoryFormDialog(repository: _repository, category: category),
    );
    if (saved != true || !mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) setState(() {});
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

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({required this.repository, required this.category});

  final ServiceRepository repository;
  final ServiceCategoryModel? category;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late bool _active;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _name = TextEditingController(text: category?.name ?? '');
    _description = TextEditingController(text: category?.description ?? '');
    _active = category?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    await widget.repository.saveCategory(
      ServiceCategoryModel(
        id: widget.category?.id,
        name: _name.text.trim(),
        description: _description.text.trim(),
        isActive: _active,
        createdAt: widget.category?.createdAt ?? now,
        updatedAt: now,
      ),
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.category == null ? 'Tambah Kategori' : 'Edit Kategori',
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: _name,
                label: 'Nama kategori',
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _description,
                label: 'Deskripsi',
                maxLines: 2,
              ),
              SwitchListTile(
                value: _active,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _active = value),
                title: const Text('Kategori aktif'),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
