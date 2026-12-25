import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../models/order_models.dart';

/// Small pill chip for a [FulfillmentStatus] or [PaymentChipStatus]. Never
/// forces a narrow fixed width — sizes to its label so brand/status text
/// never clips.
class OrderChip extends StatelessWidget {
  const OrderChip.fulfillment(FulfillmentStatus status, {super.key})
    : _label = null,
      _fulfillment = status,
      _payment = null;

  const OrderChip.payment(PaymentChipStatus status, {super.key})
    : _label = null,
      _fulfillment = null,
      _payment = status;

  final String? _label;
  final FulfillmentStatus? _fulfillment;
  final PaymentChipStatus? _payment;

  _ChipColors _colors(BuildContext context) {
    if (_fulfillment != null) {
      return switch (_fulfillment) {
        FulfillmentStatus.received => _ChipColors(
          bg: AppPalette.of(context).statusReceivedBg,
          fg: AppPalette.of(context).statusReceivedText,
        ),
        FulfillmentStatus.packed => _ChipColors(
          bg: AppPalette.of(context).statusPackedBg,
          fg: AppPalette.of(context).statusPackedText,
        ),
        FulfillmentStatus.onWay => _ChipColors(
          bg: AppPalette.of(context).statusOnWayBg,
          fg: AppPalette.of(context).statusOnWayText,
        ),
        FulfillmentStatus.delivered => _ChipColors(
          bg: AppPalette.of(context).successBg,
          fg: AppPalette.of(context).success,
        ),
        FulfillmentStatus.cancelled => _ChipColors(
          bg: AppPalette.of(context).dangerBgSoft,
          fg: AppPalette.of(context).danger,
        ),
        FulfillmentStatus.outOfStock => _ChipColors(
          bg: AppPalette.of(context).warningBg,
          fg: AppPalette.of(context).warningText,
        ),
      };
    }

    return switch (_payment) {
      PaymentChipStatus.paid => _ChipColors(
        bg: AppPalette.of(context).statusPaidBg,
        fg: AppPalette.of(context).statusPaidText,
      ),
      PaymentChipStatus.pending => _ChipColors(
        bg: AppPalette.of(context).statusPendingChipBg,
        fg: AppPalette.of(context).textSecondary,
      ),
      PaymentChipStatus.codPending => _ChipColors(
        bg: AppPalette.of(context).warningBg,
        fg: AppPalette.of(context).warningText,
      ),
      PaymentChipStatus.failed => _ChipColors(
        bg: AppPalette.of(context).dangerBgSoft,
        fg: AppPalette.of(context).danger,
      ),
      PaymentChipStatus.refunded => _ChipColors(
        bg: AppPalette.of(context).statusReceivedBg,
        fg: AppPalette.of(context).statusReceivedText,
      ),
      null => _ChipColors(
        bg: AppPalette.of(context).statusPendingChipBg,
        fg: AppPalette.of(context).textSecondary,
      ),
    };
  }

  String get _text => _label ?? _fulfillment?.label ?? _payment?.label ?? '';

  @override
  Widget build(BuildContext context) {
    final colors = _colors(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: AppRadius.pillRadius,
      ),
      child: Text(
        _text,
        softWrap: false,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.caption(
          color: colors.fg,
        ).copyWith(fontWeight: FontWeight.w600, height: 1.2),
      ),
    );
  }
}

class _ChipColors {
  const _ChipColors({required this.bg, required this.fg});

  final Color bg;
  final Color fg;
}
