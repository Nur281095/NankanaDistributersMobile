import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'data/notifications_providers.dart';

class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  ConsumerState<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends ConsumerState<NotificationPreferencesScreen> {
  bool? _enabled;
  bool _busy = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_update());
  }

  Future<void> _update([bool? enabled]) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final api = ref.read(notificationsApiProvider);
    try {
      final preference = enabled == null
          ? await api.offerNotificationsEnabled()
          : await api.setOfferNotificationsEnabled(enabled);
      if (mounted) setState(() => _enabled = preference);
    } catch (error) {
      if (mounted) setState(() => _error = presentApiError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBackTopBar(title: 'Notification Preferences'),
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (_enabled case final bool enabled)
            SwitchListTile.adaptive(
              value: enabled,
              title: const Text('Offer notifications'),
              subtitle: const Text(
                'Get notified when new offers become available.',
              ),
              onChanged: _busy ? null : _update,
            ),
          if (_busy) const LinearProgressIndicator(),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(_error!, textAlign: TextAlign.center),
            if (_enabled == null)
              TextButton(onPressed: _update, child: const Text('Try again')),
          ],
        ],
      ),
    );
  }
}
