import 'package:flutter/material.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

enum AppToastVariant { error, success, warning }

/// Transient banner that slides down from the top of the screen and
/// auto-dismisses. Use for API / network feedback — not field validation.
abstract final class AppToast {
  static OverlayEntry? _entry;

  static Future<void> show(
    BuildContext context, {
    required String title,
    String? message,
    AppToastVariant variant = AppToastVariant.error,
    Duration visibleDuration = const Duration(milliseconds: 2000),
  }) async {
    _dismiss();

    final overlay = Overlay.of(context, rootOverlay: true);
    final topPadding = MediaQuery.paddingOf(context).top;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _AppToastSlide(
        topPadding: topPadding,
        title: title,
        message: message,
        variant: variant,
        visibleDuration: visibleDuration,
        onDismiss: () {
          entry.remove();
          if (_entry == entry) {
            _entry = null;
          }
        },
      ),
    );

    _entry = entry;
    overlay.insert(entry);
  }

  static void success(
    BuildContext context, {
    required String title,
    String? message,
    Duration visibleDuration = const Duration(milliseconds: 2000),
  }) {
    show(
      context,
      title: title,
      message: message,
      variant: AppToastVariant.success,
      visibleDuration: visibleDuration,
    );
  }

  static void warning(
    BuildContext context, {
    required String title,
    String? message,
    Duration visibleDuration = const Duration(milliseconds: 2000),
  }) {
    show(
      context,
      title: title,
      message: message,
      variant: AppToastVariant.warning,
      visibleDuration: visibleDuration,
    );
  }

  static void error(
    BuildContext context, {
    required String title,
    String? message,
    Duration visibleDuration = const Duration(milliseconds: 2000),
  }) {
    show(
      context,
      title: title,
      message: message,
      variant: AppToastVariant.error,
      visibleDuration: visibleDuration,
    );
  }

  static void _dismiss() {
    _entry?.remove();
    _entry = null;
  }
}

class _AppToastSlide extends StatefulWidget {
  const _AppToastSlide({
    required this.topPadding,
    required this.title,
    required this.message,
    required this.variant,
    required this.visibleDuration,
    required this.onDismiss,
  });

  final double topPadding;
  final String title;
  final String? message;
  final AppToastVariant variant;
  final Duration visibleDuration;
  final VoidCallback onDismiss;

  @override
  State<_AppToastSlide> createState() => _AppToastSlideState();
}

class _AppToastSlideState extends State<_AppToastSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
    Future<void>.delayed(widget.visibleDuration, _hide);
  }

  Future<void> _hide() async {
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismiss();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = _ToastStyle.forVariant(widget.variant, context);

    return Positioned(
      top: widget.topPadding + AppSpacing.sm,
      left: AppSpacing.screenPadding,
      right: AppSpacing.screenPadding,
      child: SlideTransition(
        position: _slide,
        child: Material(
          color: Colors.transparent,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: style.background,
              border: Border.all(color: style.border),
              borderRadius: AppRadius.smRadius,
              boxShadow: AppShadows.soft,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md + 1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(style.icon, size: 20, color: style.foreground),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: AppTypography.bodySemibold(
                            color: style.foreground,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (widget.message != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            widget.message!,
                            style: AppTypography.bodyRegular(
                              color: style.foreground.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastStyle {
  const _ToastStyle({
    required this.background,
    required this.border,
    required this.foreground,
    required this.icon,
  });

  final Color background;
  final Color border;
  final Color foreground;
  final IconData icon;

  static _ToastStyle forVariant(AppToastVariant variant, BuildContext context) {
    return switch (variant) {
      AppToastVariant.error => _ToastStyle(
        background: AppPalette.of(context).errorBannerBg,
        border: AppPalette.of(context).errorBannerBorder,
        foreground: AppPalette.of(context).errorBannerTitle,
        icon: Icons.error_outline,
      ),
      AppToastVariant.success => _ToastStyle(
        background: AppPalette.of(context).alertBannerBg,
        border: AppPalette.of(context).alertBannerBorder,
        foreground: AppPalette.of(context).success,
        icon: Icons.check_circle_outline,
      ),
      AppToastVariant.warning => _ToastStyle(
        background: AppPalette.of(context).warningBg,
        border: AppPalette.of(context).warningBorder,
        foreground: AppPalette.of(context).warningText,
        icon: Icons.warning_amber_outlined,
      ),
    };
  }
}
