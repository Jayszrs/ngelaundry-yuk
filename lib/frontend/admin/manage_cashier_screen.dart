import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../backend/models/user_model.dart';
import '../../backend/repositories/audit_log_repository.dart';
import '../../backend/repositories/user_repository.dart';
import '../../backend/services/auth_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../shared/navigation/admin_navigation.dart';
import '../shared/widgets/app_text_field.dart';
import '../shared/widgets/status_badge.dart';

class ManageCashierScreen extends StatefulWidget {
  const ManageCashierScreen({super.key});

  @override
  State<ManageCashierScreen> createState() => _ManageCashierScreenState();
}

class _ManageCashierScreenState extends State<ManageCashierScreen> {
  final _repository = UserRepository();

  Future<void> _openForm([UserModel? cashier]) async {
    final name = TextEditingController(text: cashier?.name ?? '');
    final username = TextEditingController(text: cashier?.username ?? '');
    final password = TextEditingController();
    var active = cashier?.isActive ?? true;
    var role = AppConstants.operationalRoles.contains(cashier?.role)
        ? cashier!.role
        : AppConstants.cashierRole;
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(cashier == null ? 'Tambah User' : 'Edit User'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: name,
                    label: 'Nama',
                    validator: (v) =>
                        (v ?? '').isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: username,
                    label: 'Username',
                    validator: (v) =>
                        (v ?? '').isEmpty ? 'Username wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: password,
                    label: cashier == null
                        ? 'Password'
                        : 'Password baru opsional',
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: role,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: AppConstants.operationalRoles
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(
                              AppConstants.roleLabels[value] ?? value,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setDialogState(() => role = value);
                    },
                  ),
                  SwitchListTile(
                    value: active,
                    onChanged: (value) => setDialogState(() => active = value),
                    title: const Text('Akun aktif'),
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
                await _repository.saveCashier(
                  id: cashier?.id,
                  name: name.text,
                  username: username.text,
                  role: role,
                  password: password.text.isEmpty ? null : password.text,
                  isActive: active,
                );
                await AuditLogRepository().log(
                  context.read<AuthService>().currentUser,
                  cashier == null ? 'Membuat user' : 'Mengubah user',
                  username.text,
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
    username.dispose();
    password.dispose();
    if (saved == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Kelola User',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      child: FutureBuilder<List<UserModel>>(
        future: _repository.allCashiers(),
        builder: (context, snapshot) {
          final cashiers = snapshot.data ?? [];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cashiers.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final cashier = cashiers[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(
                  cashier.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '@${cashier.username} - ${AppConstants.roleLabels[cashier.role] ?? cashier.role}',
                  style: const TextStyle(color: AppColors.mutedText),
                ),
                trailing: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(label: cashier.isActive ? 'Aktif' : 'Nonaktif'),
                    IconButton(
                      onPressed: () => _openForm(cashier),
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
