import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';
import '../../core/models/user.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/phone_validation.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../auth/data/auth_controller.dart';
import '../auth/widgets/auth_text_field.dart';
import 'data/account_mock_data.dart';
import 'data/address_providers.dart';

/// Add / Edit Address — Figma Phase 7.
class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key, this.addressId});

  final String? addressId;

  factory AddressFormScreen.fromArgs(Object? args) {
    if (args is Map) {
      final id = args['addressId'] as String?;
      return AddressFormScreen(addressId: id);
    }
    return const AddressFormScreen();
  }

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  late final TextEditingController _label;
  late final TextEditingController _contactName;
  late final TextEditingController _phone;
  late final TextEditingController _street;
  late final TextEditingController _area;
  String? _city = AccountMockData.serviceCity;
  bool _isDefault = false;
  bool _loadingExisting = false;
  bool _saving = false;

  bool _contactNameError = false;
  bool _phoneError = false;
  bool _streetError = false;
  bool _cityError = false;
  bool _areaError = false;

  bool get _isEditing => widget.addressId != null;

  @override
  void initState() {
    super.initState();
    _label = TextEditingController();
    _contactName = TextEditingController();
    _phone = TextEditingController();
    _street = TextEditingController();
    _area = TextEditingController();
    if (_isEditing) {
      _loadingExisting = true;
      _loadExisting();
    } else {
      _prefillFromProfile();
    }
  }

  /// Prefill contact name / phone from the signed-in profile on Add Address.
  Future<void> _prefillFromProfile() async {
    final session = ref.read(sessionControllerProvider);
    if (!session.isAuthenticated) return;

    User? user = session.user;
    if (user == null) {
      try {
        user = await ref.read(authControllerProvider).refreshProfile();
      } catch (_) {
        return;
      }
    }
    if (!mounted) return;

    // Don't overwrite if the user already typed something.
    if (_contactName.text.trim().isEmpty && user.name.trim().isNotEmpty) {
      _contactName.text = user.name.trim();
    }
    if (_phone.text.trim().isEmpty && user.phone.trim().isNotEmpty) {
      _phone.text = user.phone.trim();
    }
  }

  Future<void> _loadExisting() async {
    try {
      final address = await ref
          .read(addressApiProvider)
          .getById(widget.addressId!);
      if (!mounted) return;
      setState(() {
        _label.text = address.label == 'Address' ? '' : address.label;
        _contactName.text = address.contactName;
        _phone.text = address.phone;
        _street.text = address.street;
        _area.text = address.area;
        _city = AccountMockData.serviceCity;
        _isDefault = address.isDefault;
        _loadingExisting = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadingExisting = false);
      AppToast.error(
        context,
        title: 'Address unavailable',
        message: presentApiError(error),
      );
      Navigator.of(context).maybePop();
    }
  }

  @override
  void dispose() {
    _label.dispose();
    _contactName.dispose();
    _phone.dispose();
    _street.dispose();
    _area.dispose();
    super.dispose();
  }

  bool _validate() {
    final contactInvalid = _contactName.text.trim().isEmpty;
    final phoneInvalid = !isValidPakistanPhone(_phone.text);
    final streetInvalid = _street.text.trim().isEmpty;
    final cityInvalid = _city == null || _city!.isEmpty;
    final areaInvalid = _area.text.trim().isEmpty;

    setState(() {
      _contactNameError = contactInvalid;
      _phoneError = phoneInvalid;
      _streetError = streetInvalid;
      _cityError = cityInvalid;
      _areaError = areaInvalid;
    });

    return !contactInvalid &&
        !phoneInvalid &&
        !streetInvalid &&
        !cityInvalid &&
        !areaInvalid;
  }

  Future<void> _save() async {
    if (!_validate()) {
      AppToast.error(
        context,
        title: 'Missing details',
        message: 'Please fill all required fields marked with *.',
      );
      return;
    }

    setState(() => _saving = true);
    final api = ref.read(addressApiProvider);
    try {
      if (_isEditing) {
        await api.update(
          widget.addressId!,
          label: _label.text,
          name: _contactName.text,
          phone: _phone.text,
          address: _street.text,
          city: _city,
          area: _area.text,
          isDefault: _isDefault,
        );
      } else {
        await api.create(
          label: _label.text,
          name: _contactName.text,
          phone: _phone.text,
          address: _street.text,
          city: _city,
          area: _area.text,
          isDefault: _isDefault,
        );
      }
      if (!mounted) return;
      AppToast.success(
        context,
        title: _isEditing ? 'Address updated' : 'Address saved',
        message: _isEditing
            ? 'Your changes have been saved.'
            : 'The new address is now available at checkout.',
      );
      Navigator.of(context).maybePop(true);
    } catch (error) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Could not save',
        message: presentApiError(error),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingExisting) {
      return Scaffold(
        appBar: AppBackTopBar(
          title: _isEditing ? 'Edit Address' : 'Add Address',
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: AppBackTopBar(title: _isEditing ? 'Edit Address' : 'Add Address'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppPalette.of(context).surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppPalette.of(context).borderDefault),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthTextField(
                  label: 'Label',
                  controller: _label,
                  leadingIcon: Icons.label_outline,
                  hintText: 'e.g. Main Shop (optional)',
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Contact Name',
                  controller: _contactName,
                  leadingIcon: Icons.person_outline,
                  requiredMark: true,
                  hasError: _contactNameError,
                  onChanged: (_) {
                    if (_contactNameError) {
                      setState(() => _contactNameError = false);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Phone',
                  controller: _phone,
                  leadingIcon: Icons.phone_android,
                  requiredMark: true,
                  hasError: _phoneError,
                  keyboardType: TextInputType.phone,
                  hintText: '03XXXXXXXXX',
                  onChanged: (_) {
                    if (_phoneError) setState(() => _phoneError = false);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Street Address',
                  controller: _street,
                  leadingIcon: Icons.home_outlined,
                  requiredMark: true,
                  hasError: _streetError,
                  maxLines: 3,
                  minLines: 2,
                  hintText: 'Shop / house #, street, landmark',
                  onChanged: (_) {
                    if (_streetError) setState(() => _streetError = false);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                _CityDropdownField(
                  value: _city,
                  hasError: _cityError,
                  onChanged: (value) => setState(() {
                    _city = value;
                    _cityError = false;
                  }),
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Area',
                  controller: _area,
                  leadingIcon: Icons.map_outlined,
                  requiredMark: true,
                  hasError: _areaError,
                  hintText: 'e.g. Anarkali',
                  onChanged: (_) {
                    if (_areaError) setState(() => _areaError = false);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                Divider(color: AppPalette.of(context).borderLight),
                SwitchListTile(
                  value: _isDefault,
                  onChanged: (value) => setState(() => _isDefault = value),
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppPalette.of(context).brandDark,
                  title: Text(
                    'Set as default address',
                    style: AppTypography.bodySemibold(
                      color: AppPalette.of(context).textInk,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    'Used automatically at checkout.',
                    style: AppTypography.caption(
                      color: AppPalette.of(context).textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (_isEditing &&
              ref.watch(
                sessionControllerProvider.select(
                  (s) => s.user?.isCustomer == true,
                ),
              )) ...[
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'My delivery location',
              icon: Icons.my_location,
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.deliveryLocation,
                arguments: {'addressId': widget.addressId},
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Save Address',
            icon: Icons.check,
            variant: AppButtonVariant.primary,
            isLoading: _saving,
            onPressed: _saving ? null : _save,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _CityDropdownField extends StatelessWidget {
  const _CityDropdownField({
    required this.value,
    required this.onChanged,
    required this.hasError,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? AppPalette.of(context).danger
        : AppPalette.of(context).borderDefault;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTypography.bodySemibold(
              color: AppPalette.of(context).textInk,
            ),
            children: [
              TextSpan(text: 'City'),
              TextSpan(
                text: ' *',
                style: TextStyle(color: AppPalette.of(context).danger),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          width: double.infinity,
          child: DropdownButtonFormField<String>(
            initialValue: value,
            isExpanded: true,
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: AppPalette.of(context).textSecondary,
            ),
            style: AppTypography.input(color: AppPalette.of(context).textInk),
            decoration: InputDecoration(
              hintText: 'Select city',
              hintStyle: AppTypography.input(
                color: AppPalette.of(
                  context,
                ).textTertiary.withValues(alpha: 0.7),
              ),
              filled: true,
              fillColor: AppPalette.of(context).surface,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 14,
              ),
              prefixIcon: Icon(
                Icons.location_city_outlined,
                size: 18,
                color: AppPalette.of(context).textSecondary,
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 44),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: BorderSide(
                  color: hasError
                      ? AppPalette.of(context).danger
                      : AppPalette.of(context).brandPrimary,
                  width: hasError ? 1 : 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: AppRadius.smRadius,
                borderSide: BorderSide(color: AppPalette.of(context).danger),
              ),
            ),
            items: [
              for (final city in AccountMockData.cities)
                DropdownMenuItem(
                  value: city,
                  child: Text(
                    city,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
