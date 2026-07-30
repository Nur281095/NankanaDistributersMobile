import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/feedback/app_toast.dart';
import 'data/home_mock_data.dart';
import 'models/home_models.dart';
import 'widgets/home_empty_state.dart';
import 'widgets/home_guest_content.dart';
import 'widgets/home_loading_skeleton.dart';
import 'widgets/home_section_header.dart';
import 'widgets/home_sections.dart';

/// Home feed tab — Figma `1:594` / `1:669` / `1:806` / `1:861`.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.isGuest = false,
    this.initialState = HomeFeedState.loading,
    this.onBrowseCatalog,
  });

  final bool isGuest;
  final HomeFeedState initialState;
  final VoidCallback? onBrowseCatalog;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  late HomeFeedState _state;

  /// Local cart quantities keyed by product id (Phase 2 UI mock).
  final Map<String, int> _quantities = {};

  @override
  void initState() {
    super.initState();
    _state = widget.initialState;
    if (!widget.isGuest && _state == HomeFeedState.loading) {
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() => _state = HomeFeedState.populated);
      });
    }
  }

  void setFeedState(HomeFeedState state) {
    setState(() => _state = state);
  }

  Future<void> _refresh() async {
    setState(() => _state = HomeFeedState.loading);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _state = HomeFeedState.populated);
  }

  void _increment(HomeProduct product) {
    setState(() {
      _quantities[product.id] = (_quantities[product.id] ?? 0) + 1;
    });
  }

  void _decrement(HomeProduct product) {
    final current = _quantities[product.id] ?? 0;
    if (current <= 0) return;
    setState(() {
      final next = current - 1;
      if (next == 0) {
        _quantities.remove(product.id);
      } else {
        _quantities[product.id] = next;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isGuest) {
      return HomeGuestContent(onBrowseCatalog: widget.onBrowseCatalog);
    }

    return switch (_state) {
      HomeFeedState.loading => const HomeLoadingSkeleton(),
      HomeFeedState.empty => HomeEmptyState(
          onBrowseCatalog: widget.onBrowseCatalog,
        ),
      HomeFeedState.populated => RefreshIndicator(
          color: AppColors.brandPrimary,
          onRefresh: _refresh,
          child: _PopulatedFeed(
            onBrowseCatalog: widget.onBrowseCatalog,
            quantities: _quantities,
            onIncrement: _increment,
            onDecrement: _decrement,
          ),
        ),
    };
  }
}

class _PopulatedFeed extends StatelessWidget {
  const _PopulatedFeed({
    this.onBrowseCatalog,
    required this.quantities,
    required this.onIncrement,
    required this.onDecrement,
  });

  final VoidCallback? onBrowseCatalog;
  final Map<String, int> quantities;
  final void Function(HomeProduct product) onIncrement;
  final void Function(HomeProduct product) onDecrement;

  @override
  Widget build(BuildContext context) {
    final sections = HomeMockData.populatedSections();

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
      itemCount: sections.length,
      itemBuilder: (context, index) {
        final section = sections[index];
        return Padding(
          padding: EdgeInsets.only(
            top: index == 0 ? 0 : AppSpacing.xl,
          ),
          child: _buildSection(context, section),
        );
      },
    );
  }

  Widget _buildSection(BuildContext context, HomeSection section) {
    switch (section.type) {
      case HomeSectionType.slider:
        return HomeSliderSection(slides: section.slides);
      case HomeSectionType.banner:
        return HomeBannerSection(
          imageAsset: section.bannerAsset!,
          onTap: () => AppToast.warning(
            context,
            title: 'Offer',
            message: 'Offers coming soon.',
          ),
        );
      case HomeSectionType.productCollection:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeSectionHeader(
              title: section.title ?? '',
              actionLabel: section.seeAllLabel,
              onAction: onBrowseCatalog,
            ),
            const SizedBox(height: AppSpacing.lg),
            HomeProductRail(
              products: section.products,
              quantities: quantities,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
            ),
          ],
        );
    }
  }
}
