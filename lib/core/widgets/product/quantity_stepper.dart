import 'package:nankana_distributers_mobile/core/theme/app_palette.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Minus / quantity / plus control shown on product cards and cart rows.
///
/// When [onIncrement] / [onDecrement] return a [Future], a small spinner
/// replaces the quantity until the future completes (cart API sync).
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.height = AppSpacing.controlHeight,
    this.isBusy = false,
  });

  final int quantity;
  final FutureOr<void> Function()? onDecrement;
  final FutureOr<void> Function()? onIncrement;
  final double height;

  /// Optional external busy flag (e.g. parent already tracking sync).
  final bool isBusy;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  bool _localBusy = false;

  bool get _busy => widget.isBusy || _localBusy;

  Future<void> _run(FutureOr<void> Function()? action) async {
    if (action == null || _busy) return;
    setState(() => _localBusy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _localBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _busy;
    final spinnerSize = (widget.height * 0.45).clamp(12.0, 18.0);

    return SizedBox(
      height: widget.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).surface,
          border: Border.all(color: AppPalette.of(context).borderDefault),
          borderRadius: AppRadius.xsRadius,
        ),
        child: Row(
          children: [
            _StepperButton(
              icon: Icons.remove,
              onTap: busy ? null : () => _run(widget.onDecrement),
              enabled: !busy && widget.onDecrement != null,
              isLeading: true,
              size: widget.height,
            ),
            Expanded(
              child: Center(
                child: busy
                    ? SizedBox(
                        width: spinnerSize,
                        height: spinnerSize,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppPalette.of(
                            context,
                          ).brandDark.withValues(alpha: 0.85),
                        ),
                      )
                    : Text(
                        '${widget.quantity}',
                        style: AppTypography.bodySemibold(
                          color: AppPalette.of(context).textPrimary,
                        ),
                      ),
              ),
            ),
            _StepperButton(
              icon: Icons.add,
              onTap: busy ? null : () => _run(widget.onIncrement),
              enabled: !busy && widget.onIncrement != null,
              isLeading: false,
              size: widget.height,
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
    required this.enabled,
    required this.isLeading,
    required this.size,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool enabled;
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
                ? BorderSide(color: AppPalette.of(context).borderDefault)
                : BorderSide.none,
            left: !isLeading
                ? BorderSide(color: AppPalette.of(context).borderDefault)
                : BorderSide.none,
          ),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Icon(
            icon,
            size: 14,
            color: enabled
                ? AppPalette.of(context).textPrimary
                : AppPalette.of(context).textTertiary,
          ),
        ),
      ),
    );
  }
}
