import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_typography.dart';

/// Order/shipment status shown in "Section 4: Feedback & Indicators".
enum OrderStatus { delivered, pendingProcessing, cancelled }

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final spec = _spec();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: spec.background,
        border: Border.all(color: spec.border),
        borderRadius: AppRadius.xsRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(spec.icon, size: 12, color: spec.foreground),
            const SizedBox(width: 4),
            Text(spec.label, style: AppTypography.caption(color: spec.foreground)),
          ],
        ),
      ),
    );
  }

  _StatusSpec _spec() {
    switch (status) {
      case OrderStatus.delivered:
        return const _StatusSpec(
          label: 'Delivered',
          icon: Icons.check_circle,
          foreground: AppColors.success,
          background: AppColors.successBg,
          border: AppColors.successBorder,
        );
      case OrderStatus.pendingProcessing:
        return const _StatusSpec(
          label: 'Pending Processing',
          icon: Icons.pending,
          foreground: AppColors.warningText,
          background: AppColors.warningBg,
          border: AppColors.warningBorder,
        );
      case OrderStatus.cancelled:
        return const _StatusSpec(
          label: 'Cancelled',
          icon: Icons.cancel,
          foreground: AppColors.danger,
          background: AppColors.dangerBgSoft,
          border: AppColors.dangerBorderSoft,
        );
    }
  }
}

class _StatusSpec {
  const _StatusSpec({
    required this.label,
    required this.icon,
    required this.foreground,
    required this.background,
    required this.border,
  });

  final String label;
  final IconData icon;
  final Color foreground;
  final Color background;
  final Color border;
}
