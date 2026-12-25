import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailing,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.bodySemibold(
                color: AppPalette.of(context).textInk,
              ).copyWith(fontSize: 18, height: 24 / 18),
            ),
          ),
          ?trailing,
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                actionLabel!,
                style: AppTypography.bodySemibold(
                  color: AppPalette.of(context).brandDark,
                ).copyWith(fontSize: 14, letterSpacing: 0.28),
              ),
            ),
        ],
      ),
    );
  }
}
