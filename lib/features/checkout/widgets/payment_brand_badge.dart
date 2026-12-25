import 'package:flutter/material.dart';

import '../models/checkout_models.dart';

/// Compact JazzCash / Easypaisa brand mark (colored pill, no truncation).
class PaymentBrandBadge extends StatelessWidget {
  const PaymentBrandBadge({super.key, required this.method, this.height = 24});

  final PaymentMethod method;
  final double height;

  static const Color jazzCashRed = Color(0xFFC8102E);
  static const Color easypaisaGreen = Color(0xFF00A651);

  @override
  Widget build(BuildContext context) {
    if (method == PaymentMethod.cod) {
      return const SizedBox.shrink();
    }

    final isJazz = method == PaymentMethod.jazzcash;
    final bg = isJazz ? jazzCashRed : easypaisaGreen;
    final label = isJazz ? 'JazzCash' : 'easypaisa';

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: height <= 22 ? 9.5 : 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: isJazz ? 0.2 : 0.15,
          height: 1,
        ),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}
