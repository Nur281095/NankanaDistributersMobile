import 'package:nankana_distributers_mobile/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Loads either a network URL (`http…`) or a bundled asset path.
class AppImage extends StatelessWidget {
  const AppImage(
    this.source, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.placeholder,
  });

  final String source;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;
  final Widget? placeholder;

  bool get _isNetwork =>
      source.startsWith('http://') || source.startsWith('https://');

  Widget _fallback(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child:
        placeholder ??
        ColoredBox(
          color: AppPalette.of(context).surfaceMuted,
          child: Center(
            child: Icon(
              Icons.image_outlined,
              color: AppPalette.of(
                context,
              ).brandPrimary.withValues(alpha: 0.35),
            ),
          ),
        ),
  );

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) return _fallback(context);

    if (_isNetwork) {
      return Image.network(
        source,
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
        errorBuilder: (_, _, _) => _fallback(context),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            width: width,
            height: height,
            child: ColoredBox(
              color: AppPalette.of(context).surfaceMuted,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppPalette.of(
                      context,
                    ).brandPrimary.withValues(alpha: 0.5),
                    value: progress.expectedTotalBytes != null
                        ? progress.cumulativeBytesLoaded /
                              progress.expectedTotalBytes!
                        : null,
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    return Image.asset(
      source,
      fit: fit,
      width: width,
      height: height,
      alignment: alignment,
      errorBuilder: (_, _, _) => _fallback(context),
    );
  }
}
