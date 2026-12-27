import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/skeleton_loader.dart';
import '../../core/widgets/media/app_image.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'models.dart';
import 'providers.dart';

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(loyaltySummaryProvider);
    ref.invalidate(loyaltyRewardsProvider);
    ref.invalidate(loyaltyHistoryProvider);
    final key = ref.read(loyaltySessionKeyProvider);
    if (key == null) return;
    try {
      await ref.read(loyaltySummaryProvider(key).future);
    } catch (_) {
      // Shown by the screen itself.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(loyaltyProvider);
    final summary = state.value;

    final Widget body;
    if (summary != null && (summary.isActive || summary.needsVerification)) {
      body = RefreshIndicator(
        color: AppPalette.of(context).brandPrimary,
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _BalanceSection(summary: summary),
            const SizedBox(height: AppSpacing.xl),
            if (summary.isActive)
              const _GiftsSection()
            else
              AppButton(
                label: 'Verify your shop',
                icon: Icons.storefront_outlined,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.shopVerification),
              ),
            const SizedBox(height: AppSpacing.xl),
            const _HistorySection(),
          ],
        ),
      );
    } else if (state.isLoading) {
      body = const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: _LoadingRows(),
      );
    } else if (state.hasError) {
      body = Center(
        child: _Retry(
          message: presentApiError(state.error!),
          onRetry: () => ref.invalidate(loyaltySummaryProvider),
        ),
      );
    } else {
      body = const Center(child: Text('Rewards are not available.'));
    }

    return Scaffold(
      appBar: const AppBackTopBar(title: 'Rewards'),
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      body: body,
    );
  }
}

class _BalanceSection extends StatelessWidget {
  const _BalanceSection({required this.summary});

  final LoyaltySummary summary;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final secondary = AppTypography.bodyRegular(color: palette.textSecondary);
    final active = summary.isActive;
    final gift = active ? summary.nextGift : null;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Your balance', style: secondary),
            Text(
              '${summary.balance} points',
              style: AppTypography.h3(color: palette.textInk),
            ),
            if (active)
              Text('Redeem at checkout under Use points.', style: secondary),
            if (active && summary.rupeesPerPoint > 0)
              Text(
                'Earn 1 point for every Rs ${summary.rupeesPerPoint} of items.',
                style: secondary,
              ),
            if (active && summary.minRedeem > 0)
              Text(
                'You can redeem from ${summary.minRedeem} points.',
                style: secondary,
              ),
            if (gift != null && gift.points > 0) ...[
              const SizedBox(height: AppSpacing.lg),
              LinearProgressIndicator(
                value: (summary.balance / gift.points).clamp(0.0, 1.0),
                minHeight: 8,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${gift.points - summary.balance} more points for ${gift.name}',
                style: secondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GiftsSection extends ConsumerWidget {
  const _GiftsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewards = ref.watch(loyaltyRewardsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Heading('Gifts'),
        rewards.when(
          loading: () => const _LoadingRows(),
          error: (error, _) => _Retry(
            message: presentApiError(error),
            onRetry: () => ref.invalidate(loyaltyRewardsProvider),
          ),
          data: (items) => items.isEmpty
              ? const Text('No gifts available yet.')
              : Column(
                  children: [
                    for (final reward in items)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: AppImage(
                          reward.imageUrl,
                          width: 48,
                          height: 48,
                        ),
                        title: Text(reward.name),
                        trailing: Text('${reward.points} points'),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _HistorySection extends ConsumerWidget {
  const _HistorySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(loyaltyHistoryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Heading('History'),
        history.when(
          loading: () => const _LoadingRows(),
          error: (error, _) => _Retry(
            message: presentApiError(error),
            onRetry: () => ref.invalidate(loyaltyHistoryProvider),
          ),
          data: (data) => data.entries.isEmpty
              ? const Text('No points activity yet.')
              : Column(
                  children: [
                    for (final entry in data.entries) _EntryTile(entry: entry),
                    if (data.loadMoreError != null)
                      Text(presentApiError(data.loadMoreError!)),
                    if (data.loadingMore)
                      const LinearProgressIndicator()
                    else if (data.hasMore)
                      TextButton(
                        onPressed: () => ref
                            .read(loyaltyHistoryProvider.notifier)
                            .loadMore(),
                        child: Text(
                          data.loadMoreError == null
                              ? 'Load more'
                              : 'Try again',
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final LoyaltyEntry entry;

  @override
  Widget build(BuildContext context) {
    final date = entry.createdAt;
    final details = [
      if (entry.note case final note? when note.isNotEmpty)
        note
      else if (entry.orderNumber != null)
        'Order ${entry.orderNumber}',
      if (date != null)
        MaterialLocalizations.of(context).formatMediumDate(date),
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(entry.label),
      subtitle: details.isEmpty ? null : Text(details.join(' · ')),
      trailing: Text(
        entry.points > 0 ? '+${entry.points}' : '${entry.points}',
        style: AppTypography.bodySemibold(
          color: AppPalette.of(context).textInk,
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: AppTypography.h4(color: AppPalette.of(context).textInk),
      ),
    );
  }
}

class _LoadingRows extends StatelessWidget {
  const _LoadingRows();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListItemSkeleton(),
        SizedBox(height: AppSpacing.sm),
        ListItemSkeleton(),
      ],
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Try again',
            icon: Icons.refresh,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
