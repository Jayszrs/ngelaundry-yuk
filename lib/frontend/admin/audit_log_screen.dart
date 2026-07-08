import 'package:flutter/material.dart';

import '../../backend/models/audit_log_model.dart';
import '../../backend/repositories/audit_log_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../shared/navigation/admin_navigation.dart';
import '../shared/widgets/empty_state.dart';

class AuditLogScreen extends StatelessWidget {
  const AuditLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = AuditLogRepository();
    return AdminScaffold(
      title: 'Audit Log',
      child: FutureBuilder<List<AuditLogModel>>(
        future: repository.all(),
        builder: (context, snapshot) {
          final logs = snapshot.data ?? [];
          if (logs.isEmpty)
            return const EmptyState(title: 'Belum ada aktivitas');
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final log = logs[index];
              return ListTile(
                leading: const Icon(Icons.history_outlined),
                title: Text(
                  log.action,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${log.description}\n${log.username} - ${DateFormatter.dateTime(log.createdAt)}',
                  style: const TextStyle(color: AppColors.mutedText),
                ),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}
