import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../models/checkout_models.dart';

/// 3-step checkout progress (Delivery → Payment → Review).
/// Steps are equal-width columns across the full content width.
class CheckoutStepper extends StatelessWidget {
  const CheckoutStepper({
    super.key,
    required this.current,
    this.labels = const ['Delivery', 'Payment', 'Review'],
  });

  final CheckoutStep current;
  final List<String> labels;

  static const double _circleSize = 32;
  static const int _stepCount = 3;

  int get _index => current.index;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final segment = width / _stepCount;
          // Connectors run from the center of step i-1 to the center of step i.
          final lineLeft = segment / 2;
          final lineRight = segment / 2;

          return Stack(
            children: [
              Positioned(
                left: lineLeft,
                right: lineRight,
                top: (_circleSize - 2) / 2,
                child: Row(
                  children: [
                    for (var i = 1; i < _stepCount; i++) ...[
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i <= _index
                              ? AppPalette.of(context).brandDark
                              : AppPalette.of(context).borderDefault,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < _stepCount; i++)
                    Expanded(
                      child: _StepNode(
                        index: i,
                        label: labels[i],
                        state: i < _index
                            ? _StepState.done
                            : (i == _index
                                  ? _StepState.active
                                  : _StepState.upcoming),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

enum _StepState { done, active, upcoming }

class _StepNode extends StatelessWidget {
  const _StepNode({
    required this.index,
    required this.label,
    required this.state,
  });

  final int index;
  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final active = state != _StepState.upcoming;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: CheckoutStepper._circleSize,
          height: CheckoutStepper._circleSize,
          decoration: BoxDecoration(
            color: active
                ? AppColors.brandDark
                : AppPalette.of(context).surface,
            shape: BoxShape.circle,
            border: state == _StepState.upcoming
                ? Border.all(
                    color: AppPalette.of(context).borderDefault,
                    width: 2,
                  )
                : null,
            boxShadow: state == _StepState.active
                ? [
                    BoxShadow(
                      color: AppPalette.of(
                        context,
                      ).brandDark.withValues(alpha: 0.2),
                      blurRadius: 0,
                      spreadRadius: 4,
                    ),
                  ]
                : AppShadows.soft,
          ),
          alignment: Alignment.center,
          child: state == _StepState.done
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : Text(
                  '${index + 1}',
                  style: AppTypography.bodySemibold(
                    color: active
                        ? Colors.white
                        : AppPalette.of(context).textTertiary,
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style:
              AppTypography.caption(
                color: active
                    ? AppPalette.of(context).brandDark
                    : AppPalette.of(context).textSecondary,
              ).copyWith(
                fontWeight: state == _StepState.active
                    ? FontWeight.w700
                    : FontWeight.w500,
                letterSpacing: 0.48,
              ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
