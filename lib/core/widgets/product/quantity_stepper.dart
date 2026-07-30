import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Minus / quantity / plus control shown on product cards and cart rows.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.controlHeight,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderDefault),
        borderRadius: AppRadius.xsRadius,
      ),
      child: Row(
        children: [
          _StepperButton(icon: Icons.remove, onTap: onDecrement, isLeading: true),
          Expanded(
            child: Center(
              child: Text('$quantity', style: AppTypography.bodySemibold()),
            ),
          ),
          _StepperButton(icon: Icons.add, onTap: onIncrement, isLeading: false),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap, required this.isLeading});

  final IconData icon;
  final VoidCallback? onTap;
  final bool isLeading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpacing.controlHeight,
      height: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            right: isLeading
                ? const BorderSide(color: AppColors.borderDefault)
                : BorderSide.none,
            left: !isLeading
                ? const BorderSide(color: AppColors.borderDefault)
                : BorderSide.none,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Icon(icon, size: 14, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
