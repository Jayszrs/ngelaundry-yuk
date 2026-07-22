import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final color = switch (label) {
      'Lunas' || 'Selesai' || 'Siap Diambil' => AppColors.successGreen,
      'Menunggu Jemput' => AppColors.primaryBlue,
      'DP' ||
      'Proses Cuci' ||
      'Proses Kering' ||
      'Proses Setrika' => AppColors.warningOrange,
      'Dibatalkan' || 'Refund' => AppColors.dangerRed,
      _ => AppColors.darkBlue,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
