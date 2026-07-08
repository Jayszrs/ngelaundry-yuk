import 'package:flutter/material.dart';

import '../../backend/models/customer_model.dart';
import '../../backend/repositories/customer_repository.dart';
import '../../core/theme/app_colors.dart';
import '../shared/widgets/empty_state.dart';
import 'customer_form_screen.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key, this.pickMode = false});

  final bool pickMode;

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final _repository = CustomerRepository();
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openForm([CustomerModel? customer]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CustomerFormScreen(customer: customer)),
    );
    if (widget.pickMode && result is int && mounted) {
      Navigator.pop(context, result);
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pickMode ? 'Pilih Pelanggan' : 'Daftar Pelanggan'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Tambah'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText: 'Cari nama atau nomor HP',
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<CustomerModel>>(
                future: _repository.search(_search.text),
                builder: (context, snapshot) {
                  final customers = snapshot.data ?? [];
                  if (customers.isEmpty)
                    return const EmptyState(title: 'Pelanggan belum ada');
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: customers.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final customer = customers[index];
                      return ListTile(
                        onTap: widget.pickMode
                            ? () => Navigator.pop(context, customer.id)
                            : () => _openForm(customer),
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline),
                        ),
                        title: Text(
                          customer.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          customer.phone.isEmpty
                              ? customer.address
                              : customer.phone,
                          style: const TextStyle(color: AppColors.mutedText),
                        ),
                        trailing: widget.pickMode
                            ? const Icon(Icons.chevron_right)
                            : const Icon(Icons.edit_outlined),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
