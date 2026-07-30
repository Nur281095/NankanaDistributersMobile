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
    this.height = AppSpacing.controlHeight,
  });

  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.borderDefault),
          borderRadius: AppRadius.xsRadius,
        ),
        child: Row(
          children: [
            _StepperButton(
              icon: Icons.remove,
              onTap: onDecrement,
              isLeading: true,
              size: height,
            ),
            Expanded(
              child: Center(
                child: Text('$quantity', style: AppTypography.bodySemibold()),
              ),
            ),
            _StepperButton(
              icon: Icons.add,
              onTap: onIncrement,
              isLeading: false,
              size: height,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.onTap,
    required this.isLeading,
    required this.size,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool isLeading;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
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
          child: Icon(
            icon,
            size: 14,
            color: onTap == null
                ? AppColors.textTertiary
                : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
