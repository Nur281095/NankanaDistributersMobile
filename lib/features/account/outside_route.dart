import 'package:flutter/material.dart';

import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import 'data/address_api.dart';

/// How the "Outside our delivery route" popup was left.
enum OutsideRouteChoice { changeLocation, closed }

/// Pending, Approved or Not approved, with the admin's note.
class RouteRequestStatus extends StatelessWidget {
  const RouteRequestStatus(this.location, {super.key});

  final AddressLocation location;

  @override
  Widget build(BuildContext context) {
    final label = location.requestLabel;
    if (label == null) return const SizedBox.shrink();
    final note = location.adminNote;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Route request: $label',
          style: AppTypography.bodySemibold(
            color: AppPalette.of(context).textInk,
          ),
        ),
        if (note != null) Text('Admin note: $note'),
      ],
    );
  }
}

Future<OutsideRouteChoice> showOutsideRouteDialog(
  BuildContext context, {
  required AddressApi api,
  required String addressId,
  AddressLocation? location,
}) async {
  // A pending or decided request cannot be sent again for the same pin.
  final canRequest = location?.requestLabel == null;
  final action = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Outside our delivery route'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "We don't deliver to your area yet. "
            'Send us a request to add this route.',
          ),
          if (!canRequest) ...[
            const SizedBox(height: AppSpacing.lg),
            RouteRequestStatus(location!),
          ],
        ],
      ),
      actions: [
        if (canRequest)
          TextButton(
            onPressed: () => Navigator.of(context).pop('request'),
            child: const Text('Request this route'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop('change'),
          child: const Text('Change location'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );
  if (action == 'request' && context.mounted) {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => _RouteRequestSheet(
        api: api,
        addressId: addressId,
        revision: location?.locationRevision,
      ),
    );
  }
  return action == 'change'
      ? OutsideRouteChoice.changeLocation
      : OutsideRouteChoice.closed;
}

class _RouteRequestSheet extends StatefulWidget {
  const _RouteRequestSheet({
    required this.api,
    required this.addressId,
    this.revision,
  });

  final AddressApi api;
  final String addressId;
  final int? revision;

  @override
  State<_RouteRequestSheet> createState() => _RouteRequestSheetState();
}

class _RouteRequestSheetState extends State<_RouteRequestSheet> {
  final _note = TextEditingController();
  bool _sending = false;
  String? _error;
  AddressLocation? _sent;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    // A second tap can arrive before the button rebuilds as disabled.
    if (_sending || _sent != null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final revision =
          widget.revision ??
          (await widget.api.getLocation(widget.addressId)).locationRevision;
      if (revision == null) {
        throw const FormatException('Missing location revision');
      }
      final sent = await widget.api.requestCoverage(
        widget.addressId,
        locationRevision: revision,
        note: _note.text,
      );
      if (mounted) setState(() => _sent = sent);
    } catch (error) {
      if (mounted) setState(() => _error = presentApiError(error));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sent = _sent;
    return PopScope(
      canPop: !_sending,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (sent != null) ...[
                RouteRequestStatus(sent),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Done',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ] else ...[
                TextField(
                  controller: _note,
                  enabled: !_sending,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                  ),
                ),
                if (_error != null)
                  Text(
                    _error!,
                    style: AppTypography.caption(
                      color: AppPalette.of(context).danger,
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Send request',
                  variant: AppButtonVariant.brandFilled,
                  isLoading: _sending,
                  onPressed: _sending ? null : _send,
                ),
                TextButton(
                  onPressed: _sending
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
