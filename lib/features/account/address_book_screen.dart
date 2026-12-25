import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'data/address_providers.dart';
import 'models/account_models.dart';
import 'widgets/address_card.dart';

/// Address Book — Figma Phase 7. Full screen with its own back button.
class AddressBookScreen extends ConsumerStatefulWidget {
  const AddressBookScreen({super.key, this.empty = false});

  /// QA preview of the empty state (skips API load).
  final bool empty;

  factory AddressBookScreen.fromArgs(Object? args) {
    if (args is Map) {
      return AddressBookScreen(empty: args['empty'] == true);
    }
    return const AddressBookScreen();
  }

  @override
  ConsumerState<AddressBookScreen> createState() => _AddressBookScreenState();
}

class _AddressBookScreenState extends ConsumerState<AddressBookScreen> {
  List<SavedAddress> _addresses = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.empty) {
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final addresses = await ref.read(addressApiProvider).list();
      if (!mounted) return;
      setState(() {
        _addresses = addresses;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = presentApiError(error);
      });
    }
  }

  Future<void> _addAddress() async {
    await Navigator.of(context).pushNamed(AppRoutes.addressForm);
    if (!mounted || widget.empty) return;
    await _load();
  }

  Future<void> _editAddress(SavedAddress address) async {
    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.addressForm, arguments: {'addressId': address.id});
    if (!mounted || widget.empty) return;
    await _load();
  }

  Future<void> _deleteAddress(SavedAddress address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _DeleteAddressDialog(address: address),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref.read(addressApiProvider).delete(address.id);
      if (!mounted) return;
      setState(() {
        _addresses = _addresses.where((a) => a.id != address.id).toList();
      });
      AppToast.success(
        context,
        title: 'Address removed',
        message: '${address.label} has been removed from your address book.',
      );
    } catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Could not delete',
        message: presentApiError(error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'My Addresses'),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyRegular(
                              color: AppPalette.of(context).textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppButton(label: 'Retry', onPressed: _load),
                        ],
                      ),
                    ),
                  )
                : _addresses.isEmpty
                ? _EmptyAddresses(onAdd: _addAddress)
                : RefreshIndicator(
                    color: AppPalette.of(context).brandPrimary,
                    onRefresh: _load,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: _addresses.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final address = _addresses[index];
                        return AddressCard(
                          address: address,
                          onEdit: () => _editAddress(address),
                          onDelete: address.isDefault
                              ? null
                              : () => _deleteAddress(address),
                        );
                      },
                    ),
                  ),
          ),
          if (ref.watch(
            sessionControllerProvider.select((s) => s.user?.isCustomer == true),
          ))
            TextButton.icon(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.deliveryLocation),
              icon: const Icon(Icons.my_location),
              label: const Text('My delivery location'),
            ),
          _AddAddressBar(onAdd: _addAddress),
        ],
      ),
    );
  }
}

class _AddAddressBar extends StatelessWidget {
  const _AddAddressBar({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).pageBackgroundCool,
        border: Border(
          top: BorderSide(color: AppPalette.of(context).borderDefault),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AppButton(
            label: 'Add Address',
            icon: Icons.add,
            onPressed: onAdd,
          ),
        ),
      ),
    );
  }
}

class _EmptyAddresses extends StatelessWidget {
  const _EmptyAddresses({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 48,
              color: AppPalette.of(context).textTertiary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No saved addresses',
              style: AppTypography.h4(color: AppPalette.of(context).textInk),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Add a delivery address to speed up checkout.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(label: 'Add Address', onPressed: onAdd),
          ],
        ),
      ),
    );
  }
}

class _DeleteAddressDialog extends StatelessWidget {
  const _DeleteAddressDialog({required this.address});

  final SavedAddress address;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete address?'),
      content: Text(
        'Remove ${address.label} from your address book?',
        style: AppTypography.bodyRegular(
          color: AppPalette.of(context).textSecondary,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            'Delete',
            style: AppTypography.bodySemibold(
              color: AppPalette.of(context).danger,
            ),
          ),
        ),
      ],
    );
  }
}
