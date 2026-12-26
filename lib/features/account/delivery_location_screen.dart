import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/error_presenter.dart';
import '../../core/settings/app_settings_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../shop_verification/shop_verification_screen.dart';
import 'data/address_api.dart';
import 'data/address_providers.dart';
import 'models/account_models.dart';
import 'outside_route.dart';

/// Saves the customer's current GPS position to one of their addresses.
class DeliveryLocationScreen extends ConsumerStatefulWidget {
  const DeliveryLocationScreen({
    super.key,
    this.addressId,
    this.skippable = false,
  });

  final String? addressId;

  /// Shows "Skip for now", used right after sign-up.
  final bool skippable;

  factory DeliveryLocationScreen.fromArgs(Object? args) {
    if (args is Map) {
      return DeliveryLocationScreen(
        addressId: args['addressId'] as String?,
        skippable: args['skippable'] == true,
      );
    }
    return const DeliveryLocationScreen();
  }

  @override
  ConsumerState<DeliveryLocationScreen> createState() =>
      _DeliveryLocationScreenState();
}

class _DeliveryLocationScreenState
    extends ConsumerState<DeliveryLocationScreen> {
  List<SavedAddress>? _addresses;
  String? _addressId;
  String? _loadError;

  ShopLocation? _location;
  String? _locationError;
  ShopDeviceFix _fix = ShopDeviceFix.none;
  bool _locating = false;
  bool _saving = false;

  /// Route request state of the selected address.
  AddressLocation? _status;

  /// Nothing about the delivery area is shown while this is off.
  bool _areaEnforced = false;

  ShopVerificationDevice get _device =>
      ref.read(shopVerificationDeviceProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Asks the server again, so a cached value does not decide.
  Future<bool> _refreshAreaEnforced() async {
    try {
      final settings = await ref
          .read(appSettingsControllerProvider.notifier)
          .load();
      return settings.deliveryAreaEnforced;
    } catch (_) {
      if (!mounted) return false;
      return ref.read(appSettingsProvider)?.deliveryAreaEnforced ?? false;
    }
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final addresses = await ref.read(addressApiProvider).list();
      if (!mounted) return;
      final wanted = _addressId ?? widget.addressId;
      final selected =
          addresses.where((a) => a.id == wanted).firstOrNull ??
          addresses.where((a) => a.isDefault).firstOrNull ??
          addresses.firstOrNull;
      setState(() {
        _addresses = addresses;
        _addressId = selected?.id;
      });
      await _loadStatus();
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = presentApiError(error));
    }
  }

  Future<void> _loadStatus() async {
    final id = _addressId;
    if (id == null) return;
    final enforced = await _refreshAreaEnforced();
    if (!mounted) return;
    setState(() => _areaEnforced = enforced);
    if (!enforced) return;
    try {
      final status = await ref.read(addressApiProvider).getLocation(id);
      if (mounted && id == _addressId) setState(() => _status = status);
    } catch (_) {
      // Only informative: saving a location still works without it.
    }
  }

  void _selectAddress(String? id) {
    setState(() {
      _addressId = id;
      _status = null;
    });
    _loadStatus();
  }

  Future<void> _addAddress() async {
    await Navigator.of(context).pushNamed(AppRoutes.addressForm);
    if (mounted) await _load();
  }

  Future<void> _getLocation() async {
    setState(() {
      _locating = true;
      _location = null;
      _locationError = null;
      _fix = ShopDeviceFix.none;
    });
    try {
      final location = await _device.currentLocation();
      if (!mounted) return;
      final String? problem;
      if (location.isMocked &&
          defaultTargetPlatform == TargetPlatform.android) {
        problem =
            'Mock location detected. Turn off mock location apps and retry.';
      } else if (location.accuracy > kMaxGpsAccuracyMeters) {
        problem =
            'Location is only accurate to ${location.accuracy.round()} m. '
            'It must be within ${kMaxGpsAccuracyMeters.round()} m. Turn on '
            'precise location, move near a door or outside, and retry.';
      } else {
        problem = null;
      }
      setState(() {
        _locationError = problem;
        _location = problem == null ? location : null;
      });
    } on ShopDeviceException catch (error) {
      if (!mounted) return;
      setState(() {
        // The shared permission message is worded for shop verification.
        _locationError = error.message.replaceFirst(
          'to verify your shop',
          'to set your delivery location',
        );
        _fix = error.fix;
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _locationError = 'Could not get your location. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _save() async {
    final id = _addressId;
    final location = _location;
    if (id == null || location == null) return;

    setState(() => _saving = true);
    try {
      final saved = await ref
          .read(addressApiProvider)
          .saveLocation(
            id,
            latitude: location.latitude,
            longitude: location.longitude,
            accuracy: location.accuracy,
            capturedAt: location.capturedAt,
          );
      if (!mounted) return;
      final enforced = await _refreshAreaEnforced();
      if (!mounted) return;
      if (enforced &&
          const {'outside', 'pending', 'rejected'}.contains(saved.areaStatus)) {
        setState(() {
          _areaEnforced = true;
          _saving = false;
          _status = saved;
        });
        final choice = await showOutsideRouteDialog(
          context,
          api: ref.read(addressApiProvider),
          addressId: id,
          location: saved,
        );
        if (!mounted) return;
        if (choice == OutsideRouteChoice.changeLocation) {
          setState(() => _location = null);
          await _loadStatus();
          return;
        }
      } else {
        AppToast.success(context, title: 'Delivery location saved');
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppToast.error(
        context,
        title: 'Could not save',
        message: presentApiError(error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'My delivery location'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            ..._content(context),
            if (widget.skippable) ...[
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Skip for now'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context) {
    final addresses = _addresses;
    if (_loadError != null) {
      return [
        Text(_loadError!, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.lg),
        AppButton(label: 'Try again', onPressed: _load),
      ];
    }
    if (addresses == null) {
      return const [Center(child: CircularProgressIndicator())];
    }
    if (addresses.isEmpty) {
      return [
        const Text('Add a delivery address first, then set its location.'),
        const SizedBox(height: AppSpacing.lg),
        AppButton(label: 'Add Address', onPressed: _addAddress),
      ];
    }

    final location = _location;
    final busy = _locating || _saving;
    return [
      const Text(
        'Stand where your orders should be delivered, then add your location.',
      ),
      const SizedBox(height: AppSpacing.lg),
      DropdownButtonFormField<String>(
        initialValue: _addressId,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Address'),
        items: [
          for (final address in addresses)
            DropdownMenuItem(
              value: address.id,
              child: Text(
                '${address.label} · ${address.street}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: busy ? null : _selectAddress,
      ),
      const SizedBox(height: AppSpacing.lg),
      if (_areaEnforced && _status?.requestLabel != null) ...[
        RouteRequestStatus(_status!),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (location != null) ...[
        Text('Location found (accurate to ${location.accuracy.round()} m)'),
        const SizedBox(height: AppSpacing.sm),
      ],
      AppButton(
        label: location == null ? 'Use current location' : 'Update location',
        icon: Icons.my_location,
        variant: AppButtonVariant.secondary,
        isLoading: _locating,
        onPressed: busy ? null : _getLocation,
      ),
      if (_locationError != null) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(
          _locationError!,
          style: AppTypography.caption(color: AppPalette.of(context).danger),
        ),
        if (_fix != ShopDeviceFix.none)
          TextButton(
            onPressed: () => _device.openSettings(_fix),
            child: const Text('Open settings'),
          ),
      ],
      const SizedBox(height: AppSpacing.xl),
      AppButton(
        label: 'Confirm and save',
        variant: AppButtonVariant.brandFilled,
        isLoading: _saving,
        onPressed: busy || location == null ? null : _save,
      ),
    ];
  }
}
