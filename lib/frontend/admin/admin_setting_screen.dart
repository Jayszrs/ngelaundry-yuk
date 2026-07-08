import 'package:flutter/material.dart';

import '../../backend/repositories/setting_repository.dart';
import '../shared/navigation/admin_navigation.dart';
import '../shared/widgets/app_button.dart';
import '../shared/widgets/app_text_field.dart';

class AdminSettingScreen extends StatefulWidget {
  const AdminSettingScreen({super.key});

  @override
  State<AdminSettingScreen> createState() => _AdminSettingScreenState();
}

class _AdminSettingScreenState extends State<AdminSettingScreen> {
  final _repository = SettingRepository();
  final _controllers = <String, TextEditingController>{};
  bool _taxEnabled = false;
  bool _loaded = false;

  Future<void> _load() async {
    if (_loaded) return;
    final data = await _repository.allAsMap();
    for (final key in [
      'store_name',
      'store_address',
      'store_phone',
      'store_email',
      'invoice_note',
      'tax_percent',
      'default_discount',
      'invoice_prefix',
      'default_estimation_hours',
    ]) {
      _controllers[key] = TextEditingController(text: data[key] ?? '');
    }
    _taxEnabled = data['tax_enabled'] == 'true';
    _loaded = true;
  }

  Future<void> _save() async {
    await _repository.saveMany({
      for (final entry in _controllers.entries) entry.key: entry.value.text,
      'tax_enabled': _taxEnabled.toString(),
    });
    if (mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pengaturan tersimpan')));
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Pengaturan Toko',
      child: FutureBuilder<void>(
        future: _load(),
        builder: (context, snapshot) {
          if (!_loaded) return const Center(child: CircularProgressIndicator());
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppTextField(
                controller: _controllers['store_name']!,
                label: 'Nama laundry',
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _controllers['store_address']!,
                label: 'Alamat',
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _controllers['store_phone']!,
                label: 'Nomor telepon',
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _controllers['store_email']!,
                label: 'Email',
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _controllers['invoice_note']!,
                label: 'Catatan invoice',
                maxLines: 3,
              ),
              SwitchListTile(
                value: _taxEnabled,
                onChanged: (value) => setState(() => _taxEnabled = value),
                title: const Text('Pajak aktif'),
                contentPadding: EdgeInsets.zero,
              ),
              AppTextField(
                controller: _controllers['tax_percent']!,
                label: 'Persentase pajak',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _controllers['default_discount']!,
                label: 'Diskon default',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _controllers['invoice_prefix']!,
                label: 'Prefix invoice',
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _controllers['default_estimation_hours']!,
                label: 'Estimasi default jam',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Simpan Pengaturan',
                icon: Icons.save_outlined,
                onPressed: _save,
              ),
            ],
          );
        },
      ),
    );
  }
}
