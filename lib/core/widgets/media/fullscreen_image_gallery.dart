import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import 'app_image.dart';

/// Full-screen product image viewer with pinch / double-tap zoom and paging.
abstract final class FullscreenImageGallery {
  static Future<void> open(
    BuildContext context, {
    required List<String> images,
    int initialIndex = 0,
  }) {
    final sources = images.where((s) => s.trim().isNotEmpty).toList();
    if (sources.isEmpty) return Future.value();

    final index = initialIndex.clamp(0, sources.length - 1);
    return Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        opaque: true,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: _FullscreenImageGalleryPage(
              images: sources,
              initialIndex: index,
            ),
          );
        },
      ),
    );
  }
}

class _FullscreenImageGalleryPage extends StatefulWidget {
  const _FullscreenImageGalleryPage({
    required this.images,
    required this.initialIndex,
  });

  final List<String> images;
  final int initialIndex;

  @override
  State<_FullscreenImageGalleryPage> createState() =>
      _FullscreenImageGalleryPageState();
}

class _FullscreenImageGalleryPageState
    extends State<_FullscreenImageGalleryPage> {
  late final PageController _pageController;
  late int _index;
  final Map<int, TransformationController> _transforms = {};
  bool _pagingEnabled = true;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _pageController = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final controller in _transforms.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TransformationController _controllerFor(int index) {
    return _transforms.putIfAbsent(index, TransformationController.new);
  }

  void _onPageChanged(int index) {
    final previous = _transforms[_index];
    previous?.value = Matrix4.identity();
    setState(() {
      _index = index;
      _pagingEnabled = true;
    });
  }

  void _syncPagingEnabled(TransformationController controller) {
    final scale = controller.value.getMaxScaleOnAxis();
    final enabled = scale <= 1.01;
    if (enabled != _pagingEnabled) {
      setState(() => _pagingEnabled = enabled);
    }
  }

  void _toggleZoom(int index, TapDownDetails details, Size size) {
    final controller = _controllerFor(index);
    final isZoomed = controller.value.getMaxScaleOnAxis() > 1.01;
    if (isZoomed) {
      controller.value = Matrix4.identity();
      setState(() => _pagingEnabled = true);
      return;
    }

    final position = details.localPosition;
    final x = -position.dx * 1.5 + size.width / 2;
    final y = -position.dy * 1.5 + size.height / 2;
    controller.value = Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(2.5, 2.5, 1, 1);
    setState(() => _pagingEnabled = false);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              physics: _pagingEnabled
                  ? const PageScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                final transform = _controllerFor(index);
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final size = Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    return GestureDetector(
                      onDoubleTapDown: (details) =>
                          _toggleZoom(index, details, size),
                      onDoubleTap: () {},
                      child: InteractiveViewer(
                        transformationController: transform,
                        minScale: 1,
                        maxScale: 4,
                        clipBehavior: Clip.none,
                        onInteractionUpdate: (_) =>
                            _syncPagingEnabled(transform),
                        onInteractionEnd: (_) =>
                            _syncPagingEnabled(transform),
                        child: Center(
                          child: AppImage(
                            widget.images[index],
                            fit: BoxFit.contain,
                            width: constraints.maxWidth,
                            height: constraints.maxHeight,
                            placeholder: const ColoredBox(
                              color: Colors.black,
                              child: Center(
                                child: Icon(
                                  Icons.inventory_2_outlined,
                                  size: 48,
                                  color: Colors.white54,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            Positioned(
              top: topInset + AppSpacing.sm,
              left: AppSpacing.sm,
              right: AppSpacing.sm,
              child: Row(
                children: [
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black45,
                      foregroundColor: Colors.white,
                    ),
                    iconSize: AppSpacing.backIconSize,
                    icon: const Icon(Icons.close_rounded),
                    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  if (widget.images.length > 1)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs + 2,
                        ),
                        child: Text(
                          '${_index + 1} / ${widget.images.length}',
                          style: AppTypography.caption(color: Colors.white)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (widget.images.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.lg,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.images.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _index
                              ? Colors.white
                              : Colors.white38,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
