import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_routes.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/error_presenter.dart';
import '../../core/settings/app_settings_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/phone_validation.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/media/app_image.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../account/data/address_providers.dart';
import '../account/models/account_models.dart';
import '../auth/widgets/auth_text_field.dart';
import '../cart/cart_controller.dart';
import '../cart/models/cart_models.dart';
import 'data/checkout_api.dart';
import 'data/checkout_mock_data.dart';
import 'data/checkout_providers.dart';
import 'models/checkout_models.dart';
import 'widgets/address_select_card.dart';
import 'widgets/checkout_stepper.dart';
import 'widgets/checkout_sticky_cta.dart';
import 'widgets/payment_method_card.dart';

/// 3-step checkout — Delivery → Payment → Review (Figma Phase 5).
class CheckoutFlowScreen extends ConsumerStatefulWidget {
  const CheckoutFlowScreen({super.key, this.isGuest = false});

  final bool isGuest;

  static CheckoutFlowScreen fromArgs(Object? args) {
    if (args is Map) {
      return CheckoutFlowScreen(isGuest: args['isGuest'] == true);
    }
    return CheckoutFlowScreen(isGuest: args == true);
  }

  @override
  ConsumerState<CheckoutFlowScreen> createState() => _CheckoutFlowScreenState();
}

class _CheckoutFlowScreenState extends ConsumerState<CheckoutFlowScreen> {
  CheckoutStep _step = CheckoutStep.delivery;
  String _selectedAddressId = '';
  PaymentMethod _payment = PaymentMethod.cod;
  bool _placing = false;
  bool _loadingAddresses = false;
  bool _loadingSummary = false;
  String? _addressError;
  List<CheckoutAddress> _addresses = const [];
  CheckoutSummary? _summary;

  final _guest = GuestDeliveryForm();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  bool _attemptedGuestSubmit = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isGuest) {
      _loadingAddresses = true;
      _loadAddresses();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _areaCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  List<PaymentMethod> get _availablePayments {
    // Online initiate requires auth — guests are COD-only.
    if (widget.isGuest) {
      final settings = ref.watch(appSettingsProvider);
      if (settings == null || settings.codEnabled) {
        return const [PaymentMethod.cod];
      }
      return const [];
    }

    final settings = ref.watch(appSettingsProvider);
    if (settings == null) return PaymentMethod.values;
    return [
      if (settings.codEnabled) PaymentMethod.cod,
      if (settings.jazzcashEnabled) PaymentMethod.jazzcash,
      if (settings.easypaisaEnabled) PaymentMethod.easypaisa,
    ];
  }

  Future<void> _loadAddresses() async {
    setState(() {
      _loadingAddresses = true;
      _addressError = null;
    });
    try {
      final saved = await ref.read(addressApiProvider).list();
      if (!mounted) return;
      final mapped = [for (final a in saved) _mapSavedAddress(a)];
      final defaults = mapped.where((a) => a.isDefault).toList();
      final defaultId = defaults.isNotEmpty
          ? defaults.first.id
          : (mapped.isNotEmpty ? mapped.first.id : '');
      setState(() {
        _addresses = mapped;
        if (_selectedAddressId.isEmpty ||
            mapped.every((a) => a.id != _selectedAddressId)) {
          _selectedAddressId = defaultId;
        }
        _loadingAddresses = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingAddresses = false;
        _addressError = presentApiError(error);
      });
    }
  }

  CheckoutAddress _mapSavedAddress(SavedAddress a) {
    return checkoutAddressFromSaved(
      id: a.id,
      label: a.label,
      contactName: a.contactName,
      street: a.street,
      city: a.city,
      area: a.area,
      phone: a.phone,
      isDefault: a.isDefault,
    );
  }

  void _syncGuestFromFields() {
    _guest
      ..fullName = _nameCtrl.text
      ..phone = _phoneCtrl.text
      ..email = _emailCtrl.text
      ..street = _streetCtrl.text
      ..city = _cityCtrl.text
      ..area = _areaCtrl.text;
  }

  bool get _canContinueDelivery {
    if (widget.isGuest) {
      _syncGuestFromFields();
      return _guest.fullName.trim().isNotEmpty &&
          isValidPakistanPhone(_guest.phone) &&
          _guest.street.trim().isNotEmpty;
    }
    return _selectedAddressId.isNotEmpty;
  }

  CheckoutRequest _buildRequest() {
    _syncGuestFromFields();
    final notes = _notesCtrl.text.trim();
    if (widget.isGuest) {
      final cart = CartScope.maybeOf(context);
      final items = [
        for (final line in cart?.items ?? const <CartLine>[])
          if (line.status != CartLineStatus.unavailable)
            CheckoutGuestItem(
              productId: line.productId,
              quantity: line.quantity,
            ),
      ];
      return CheckoutRequest.guest(
        paymentMethod: _payment,
        name: _guest.fullName,
        phone: _guest.phone,
        email: _guest.email,
        address: _guest.street,
        city: _guest.city,
        area: _guest.area,
        notes: notes.isEmpty ? null : notes,
        items: items,
      );
    }
    return CheckoutRequest.authenticated(
      paymentMethod: _payment,
      addressId: _selectedAddressId,
      notes: notes.isEmpty ? null : notes,
    );
  }

  Future<bool> _fetchSummary({required bool advanceToReview}) async {
    setState(() => _loadingSummary = true);
    try {
      final summary = await ref
          .read(checkoutApiProvider)
          .fetchSummary(_buildRequest());
      if (!mounted) return false;
      setState(() {
        _summary = summary;
        _loadingSummary = false;
        if (advanceToReview) {
          _step = CheckoutStep.review;
        }
      });
      return true;
    } catch (error) {
      if (!mounted) return false;
      setState(() => _loadingSummary = false);
      AppToast.error(
        context,
        title: 'Checkout unavailable',
        message: presentApiError(error),
      );
      return false;
    }
  }

  Future<void> _goNext() async {
    switch (_step) {
      case CheckoutStep.delivery:
        if (widget.isGuest) {
          setState(() => _attemptedGuestSubmit = true);
          if (!_canContinueDelivery) {
            AppToast.warning(
              context,
              title: 'Missing details',
              message:
                  'Please fill required delivery fields '
                  '(phone must be 03XXXXXXXXX).',
            );
            return;
          }
        } else if (_selectedAddressId.isEmpty) {
          AppToast.warning(
            context,
            title: 'Select address',
            message: 'Add or select a delivery address to continue.',
          );
          return;
        }
        final methods = _availablePayments;
        if (methods.isNotEmpty && !methods.contains(_payment)) {
          _payment = methods.first;
        }
        setState(() {
          _summary = null;
          _step = CheckoutStep.payment;
        });
        await _fetchSummary(advanceToReview: false);
      case CheckoutStep.payment:
        if (_summary != null) {
          setState(() => _step = CheckoutStep.review);
        } else {
          await _fetchSummary(advanceToReview: true);
        }
      case CheckoutStep.review:
        await _placeOrder();
    }
  }

  void _goBack() {
    switch (_step) {
      case CheckoutStep.delivery:
        Navigator.of(context).maybePop();
      case CheckoutStep.payment:
        setState(() {
          _summary = null;
          _step = CheckoutStep.delivery;
        });
      case CheckoutStep.review:
        setState(() => _step = CheckoutStep.payment);
    }
  }

  Future<void> _onPaymentMethodSelected(PaymentMethod method) async {
    if (method == _payment) return;
    setState(() {
      _payment = method;
      _summary = null;
    });
    await _fetchSummary(advanceToReview: false);
  }

  Future<void> _placeOrder() async {
    setState(() => _placing = true);
    final nav = Navigator.of(context);
    final cart = CartScope.maybeOf(context);
    try {
      final order = await ref
          .read(checkoutApiProvider)
          .placeOrder(_buildRequest());
      if (!mounted) return;

      if (widget.isGuest) {
        await cart?.clear();
      } else {
        await cart?.refresh();
      }

      if (!mounted) return;
      setState(() => _placing = false);

      final orderNumber = order.orderNumber.startsWith('#')
          ? order.orderNumber
          : '#${order.orderNumber}';

      final orderId = int.tryParse(order.id) ?? 0;

      if (_payment.isOnline) {
        await nav.pushNamed(
          AppRoutes.paymentInitiating,
          arguments: {
            'orderNumber': orderNumber,
            'orderId': orderId,
            'paymentMethod': _payment.apiValue,
            'methodLabel': _payment.label,
            'amountLabel': formatRs(order.grandTotal),
            'amount': order.grandTotal,
          },
        );
        return;
      }

      await nav.pushNamedAndRemoveUntil(
        AppRoutes.orderSuccess,
        (route) => route.settings.name == AppRoutes.home || route.isFirst,
        arguments: {
          'orderNumber': orderNumber,
          'orderId': orderId,
          'isGuest': widget.isGuest,
          'isCod': true,
        },
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _placing = false);
      AppToast.error(
        context,
        title: 'Order failed',
        message: presentApiError(error),
      );
      if (error is ApiException) _recoverFromOrderError(error.code);
    }
  }

  /// Takes the user to wherever the rejected order can be fixed.
  void _recoverFromOrderError(String? code) {
    final nav = Navigator.of(context);
    switch (code) {
      case 'login_required':
        unawaited(nav.pushNamed(AppRoutes.login));
      case 'shop_verification_required':
        if (ref.read(appSettingsProvider)?.shopVerificationRequired != true) {
          return;
        }
        unawaited(
          nav.pushNamed(
            widget.isGuest ? AppRoutes.login : AppRoutes.shopVerification,
          ),
        );
      case 'location_required':
        unawaited(
          nav.pushNamed(
            AppRoutes.deliveryLocation,
            arguments: {'addressId': _selectedAddressId},
          ),
        );
      case 'outside_delivery_zone':
        setState(() {
          _summary = null;
          _step = CheckoutStep.delivery;
        });
      case 'cod_limit_exceeded':
        setState(() => _step = CheckoutStep.payment);
    }
  }

  String get _title => switch (_step) {
    CheckoutStep.review => 'Review Order',
    _ => 'Checkout',
  };

  String get _ctaLabel => switch (_step) {
    CheckoutStep.delivery => 'Continue to Payment',
    CheckoutStep.payment => 'Review Order',
    CheckoutStep.review => 'Place Order',
  };

  AppButtonVariant get _ctaVariant => switch (_step) {
    CheckoutStep.delivery =>
      widget.isGuest ? AppButtonVariant.primary : AppButtonVariant.brandFilled,
    CheckoutStep.payment => AppButtonVariant.primary,
    CheckoutStep.review => AppButtonVariant.brandFilled,
  };

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.maybeOf(context);
    final cartLines = CheckoutMockData.linesFromCart(cart?.items ?? const []);
    final cartImageByProductId = <String, String>{
      for (final line in cart?.items ?? const <CartLine>[])
        if (line.imageAsset.isNotEmpty) line.productId: line.imageAsset,
    };
    final cartImageByName = <String, String>{
      for (final line in cart?.items ?? const <CartLine>[])
        if (line.imageAsset.isNotEmpty) line.name: line.imageAsset,
    };
    final lines = _summary?.items.isNotEmpty == true
        ? [
            for (final item in _summary!.items)
              CheckoutReviewLine(
                productId: item.productId,
                name: item.name,
                quantity: item.quantity,
                unitPrice: item.unitPrice,
                imageAsset: item.imageAsset.isNotEmpty
                    ? item.imageAsset
                    : (item.productId != null
                              ? cartImageByProductId[item.productId!]
                              : null) ??
                          cartImageByName[item.name] ??
                          '',
              ),
          ]
        : cartLines;
    // Totals only ever come from the server summary.
    final totals = _summary?.totals;
    CheckoutAddress? selectedAddress;
    for (final address in _addresses) {
      if (address.id == _selectedAddressId) {
        selectedAddress = address;
        break;
      }
    }
    final busy = _placing || _loadingSummary;

    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: AppBackTopBar(title: _title, onBack: _goBack),
      body: Column(
        children: [
          Expanded(
            child: switch (_step) {
              CheckoutStep.delivery => _DeliveryStep(
                isGuest: widget.isGuest,
                selectedAddressId: _selectedAddressId,
                addresses: _addresses,
                loadingAddresses: _loadingAddresses,
                addressError: _addressError,
                onRetryAddresses: _loadAddresses,
                onSelectAddress: (id) =>
                    setState(() => _selectedAddressId = id),
                onManageAddresses: () async {
                  final nav = Navigator.of(context);
                  await nav.pushNamed(AppRoutes.addresses);
                  if (!mounted) return;
                  await _loadAddresses();
                },
                onAddAddress: () async {
                  final nav = Navigator.of(context);
                  await nav.pushNamed(AppRoutes.addressForm);
                  if (!mounted) return;
                  await _loadAddresses();
                },
                attemptedSubmit: _attemptedGuestSubmit,
                nameCtrl: _nameCtrl,
                phoneCtrl: _phoneCtrl,
                emailCtrl: _emailCtrl,
                streetCtrl: _streetCtrl,
                cityCtrl: _cityCtrl,
                areaCtrl: _areaCtrl,
              ),
              CheckoutStep.payment => _PaymentStep(
                selected: _payment,
                methods: _availablePayments,
                onSelect: _onPaymentMethodSelected,
                totals: totals,
                isLoadingTotals: _loadingSummary && totals == null,
              ),
              CheckoutStep.review =>
                _loadingSummary || _summary == null
                    ? const Center(child: CircularProgressIndicator())
                    : _ReviewStep(
                        isGuest: widget.isGuest,
                        address: widget.isGuest ? null : selectedAddress,
                        guest: widget.isGuest ? _guest : null,
                        payment: _payment,
                        lines: lines,
                        totals: totals!,
                        notesCtrl: _notesCtrl,
                        onEditDelivery: () =>
                            setState(() => _step = CheckoutStep.delivery),
                        onEditPayment: () =>
                            setState(() => _step = CheckoutStep.payment),
                      ),
            },
          ),
          CheckoutStickyCta(
            label: _ctaLabel,
            variant: _ctaVariant,
            trailingIcon: Icons.arrow_forward,
            isLoading: busy,
            onPressed: busy
                ? null
                : (_step == CheckoutStep.delivery &&
                          !widget.isGuest &&
                          !_canContinueDelivery
                      ? null
                      : (_step == CheckoutStep.review &&
                                (totals == null || !totals.minOrderMet)
                            ? null
                            : _goNext)),
          ),
        ],
      ),
    );
  }
}

// ─── Delivery ───────────────────────────────────────────────────────────────

class _DeliveryStep extends StatelessWidget {
  const _DeliveryStep({
    required this.isGuest,
    required this.selectedAddressId,
    required this.addresses,
    required this.loadingAddresses,
    required this.addressError,
    required this.onRetryAddresses,
    required this.onSelectAddress,
    required this.onManageAddresses,
    required this.onAddAddress,
    required this.attemptedSubmit,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.emailCtrl,
    required this.streetCtrl,
    required this.cityCtrl,
    required this.areaCtrl,
  });

  final bool isGuest;
  final String selectedAddressId;
  final List<CheckoutAddress> addresses;
  final bool loadingAddresses;
  final String? addressError;
  final VoidCallback onRetryAddresses;
  final ValueChanged<String> onSelectAddress;
  final VoidCallback onManageAddresses;
  final VoidCallback onAddAddress;
  final bool attemptedSubmit;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController streetCtrl;
  final TextEditingController cityCtrl;
  final TextEditingController areaCtrl;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const CheckoutStepper(current: CheckoutStep.delivery),
        if (isGuest)
          _GuestDeliveryForm(
            attemptedSubmit: attemptedSubmit,
            nameCtrl: nameCtrl,
            phoneCtrl: phoneCtrl,
            emailCtrl: emailCtrl,
            streetCtrl: streetCtrl,
            cityCtrl: cityCtrl,
            areaCtrl: areaCtrl,
          )
        else
          _AuthDeliveryBody(
            selectedAddressId: selectedAddressId,
            addresses: addresses,
            loading: loadingAddresses,
            error: addressError,
            onRetry: onRetryAddresses,
            onSelectAddress: onSelectAddress,
            onManageAddresses: onManageAddresses,
            onAddAddress: onAddAddress,
          ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _AuthDeliveryBody extends StatelessWidget {
  const _AuthDeliveryBody({
    required this.selectedAddressId,
    required this.addresses,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.onSelectAddress,
    required this.onManageAddresses,
    required this.onAddAddress,
  });

  final String selectedAddressId;
  final List<CheckoutAddress> addresses;
  final bool loading;
  final String? error;
  final VoidCallback onRetry;
  final ValueChanged<String> onSelectAddress;
  final VoidCallback onManageAddresses;
  final VoidCallback onAddAddress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Select Delivery Address',
                  style: AppTypography.h4(
                    color: AppPalette.of(context).textInk,
                  ).copyWith(fontSize: 18, height: 24 / 18),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: onManageAddresses,
                child: Text(
                  'Manage',
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).brandDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Column(
                children: [
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyRegular(
                      color: AppPalette.of(context).textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(label: 'Retry', onPressed: onRetry),
                ],
              ),
            )
          else if (addresses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                'No saved addresses yet. Add one to continue.',
                style: AppTypography.bodyRegular(
                  color: AppPalette.of(context).textSecondary,
                ),
              ),
            )
          else
            for (final addr in addresses) ...[
              AddressSelectCard(
                address: addr,
                selected: addr.id == selectedAddressId,
                onTap: () => onSelectAddress(addr.id),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          OutlinedButton.icon(
            onPressed: onAddAddress,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(72),
              side: BorderSide(
                color: AppPalette.of(context).borderDefault,
                style: BorderStyle.solid,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              foregroundColor: AppPalette.of(context).brandDark,
            ),
            icon: const Icon(Icons.add, size: 16),
            label: Text(
              'Add New Address',
              style: AppTypography.bodySemibold(
                color: AppPalette.of(context).brandDark,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            decoration: BoxDecoration(
              color: AppPalette.of(context).surfaceReadonly,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 22,
                  color: AppPalette.of(context).brandPrimary,
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Standard Delivery Estimate',
                        style: AppTypography.bodySemibold(
                          color: AppPalette.of(context).textInk,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Orders placed before 2 PM are typically delivered '
                        'within 1-2 business days to your selected zone.',
                        style: AppTypography.bodyRegular(
                          color: AppPalette.of(context).textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestDeliveryForm extends StatelessWidget {
  const _GuestDeliveryForm({
    required this.attemptedSubmit,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.emailCtrl,
    required this.streetCtrl,
    required this.cityCtrl,
    required this.areaCtrl,
  });

  final bool attemptedSubmit;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController streetCtrl;
  final TextEditingController cityCtrl;
  final TextEditingController areaCtrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg + 1),
            decoration: BoxDecoration(
              color: AppPalette.of(context).surfaceMuted,
              borderRadius: AppRadius.smRadius,
              border: Border.all(color: AppPalette.of(context).borderDefault),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppPalette.of(context).brandPrimary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Save your order number as guest history is unavailable.',
                    style: AppTypography.bodyRegular(
                      color: AppPalette.of(context).textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _SectionTitle('Guest Information'),
          const SizedBox(height: AppSpacing.lg),
          AuthTextField(
            label: 'Full Name',
            requiredMark: true,
            controller: nameCtrl,
            hintText: 'e.g. John Doe',
            hasError: attemptedSubmit && nameCtrl.text.trim().isEmpty,
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthTextField(
            label: 'Phone Number',
            requiredMark: true,
            controller: phoneCtrl,
            hintText: '3XXXXXXXXX',
            keyboardType: TextInputType.phone,
            leadingIcon: null,
            helperText: 'Format: 03XXXXXXXXX (excluding leading zero)',
            hasError: attemptedSubmit && phoneCtrl.text.trim().length < 10,
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthTextField(
            label: 'Email Address (Optional)',
            controller: emailCtrl,
            hintText: 'receipts@example.com',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.xl),
          _SectionTitle('Delivery Address'),
          const SizedBox(height: AppSpacing.lg),
          AuthTextField(
            label: 'Street Address',
            requiredMark: true,
            controller: streetCtrl,
            hintText: 'Shop/House No, Street name',
            hasError: attemptedSubmit && streetCtrl.text.trim().isEmpty,
          ),
          const SizedBox(height: AppSpacing.lg),
          // Overflow-safe: stack City/Area on very narrow widths.
          LayoutBuilder(
            builder: (context, constraints) {
              final stack = constraints.maxWidth < 340;
              final city = AuthTextField(
                label: 'City (Optional)',
                controller: cityCtrl,
                hintText: 'e.g. Karachi',
              );
              final area = AuthTextField(
                label: 'Area (Optional)',
                controller: areaCtrl,
                hintText: 'e.g. Clifton',
              );
              if (stack) {
                return Column(
                  children: [
                    city,
                    const SizedBox(height: AppSpacing.lg),
                    area,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: city),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: area),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppPalette.of(context).borderDefault),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Text(
          text,
          style: AppTypography.h4(
            color: AppPalette.of(context).textInk,
          ).copyWith(fontSize: 18, height: 24 / 18),
        ),
      ),
    );
  }
}

// ─── Payment ────────────────────────────────────────────────────────────────

class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    required this.selected,
    required this.methods,
    required this.onSelect,
    required this.totals,
    this.isLoadingTotals = false,
  });

  final PaymentMethod selected;
  final List<PaymentMethod> methods;
  final ValueChanged<PaymentMethod> onSelect;
  final CheckoutTotals? totals;
  final bool isLoadingTotals;

  @override
  Widget build(BuildContext context) {
    final available = methods.isEmpty ? PaymentMethod.values : methods;
    final totals = this.totals;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const CheckoutStepper(current: CheckoutStep.payment),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment Method',
                style: AppTypography.h4(
                  color: AppPalette.of(context).textInk,
                ).copyWith(fontSize: 18, height: 24 / 18),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final method in available) ...[
                PaymentMethodCard(
                  method: method,
                  selected: selected == method,
                  onTap: () => onSelect(method),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg + 1),
                decoration: BoxDecoration(
                  color: AppPalette.of(context).surfaceReadonly,
                  borderRadius: AppRadius.smRadius,
                  border: Border.all(
                    color: AppPalette.of(context).borderDefault,
                    style: BorderStyle.solid,
                  ),
                ),
                child: isLoadingTotals
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    : totals == null
                    ? const Text('Total will be confirmed on the next step')
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _CheckoutPriceRow(
                            label: 'Subtotal',
                            value: formatRs(totals.subtotal),
                          ),
                          if (totals.delivery > 0) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _CheckoutPriceRow(
                              label: 'Delivery Fee',
                              value: totals.freeDelivery
                                  ? 'Free'
                                  : formatRs(totals.delivery),
                              valueColor: totals.freeDelivery
                                  ? AppPalette.of(context).brandDark
                                  : AppPalette.of(context).textInk,
                            ),
                          ],
                          if (totals.taxPercent > 0 || totals.tax > 0) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _CheckoutPriceRow(
                              label: totals.taxPercent > 0
                                  ? 'Tax (${formatTaxPercent(totals.taxPercent)}%)'
                                  : 'Tax',
                              value: formatRs(totals.tax, withDecimals: true),
                            ),
                          ],
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            child: Divider(
                              height: 1,
                              color: AppPalette.of(context).borderDefault,
                            ),
                          ),
                          _CheckoutPriceRow(
                            label: 'Estimated Total',
                            value: formatRs(totals.grandTotal),
                            emphasize: true,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Final total confirmed on the next step',
                            style: AppTypography.caption(
                              color: AppPalette.of(context).textSecondary,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

// ─── Review ─────────────────────────────────────────────────────────────────

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({
    required this.isGuest,
    required this.payment,
    required this.lines,
    required this.totals,
    required this.notesCtrl,
    required this.onEditDelivery,
    required this.onEditPayment,
    this.address,
    this.guest,
  });

  final bool isGuest;
  final CheckoutAddress? address;
  final GuestDeliveryForm? guest;
  final PaymentMethod payment;
  final List<CheckoutReviewLine> lines;
  final CheckoutTotals totals;
  final TextEditingController notesCtrl;
  final VoidCallback onEditDelivery;
  final VoidCallback onEditPayment;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const CheckoutStepper(current: CheckoutStep.review),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppPalette.of(context).surfaceReadonly,
                  borderRadius: AppRadius.smRadius,
                  border: Border.all(
                    color: AppPalette.of(
                      context,
                    ).brandDark.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      totals.minOrderMet
                          ? Icons.check_circle_outline
                          : Icons.info_outline,
                      size: 20,
                      color: AppPalette.of(context).brandDark,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: AppTypography.caption(
                            color: AppPalette.of(context).textInk,
                          ).copyWith(fontWeight: FontWeight.w500),
                          children: [
                            TextSpan(
                              text:
                                  'Minimum order is ${formatRs(totals.minOrderAmount)}. ',
                            ),
                            TextSpan(
                              text: totals.minOrderMet
                                  ? 'Requirement met.'
                                  : 'Add more items to continue.',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: totals.minOrderMet
                                    ? AppPalette.of(context).brandDark
                                    : AppPalette.of(context).danger,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _InfoCard(
                title: 'Delivery',
                icon: Icons.local_shipping_outlined,
                onEdit: onEditDelivery,
                child: Text(
                  isGuest
                      ? '${guest?.fullName ?? ''}\n'
                            '${guest?.street ?? ''}'
                            '${(guest?.city ?? '').isEmpty ? '' : ', ${guest!.city}'}'
                            '\n${guest?.phone ?? ''}'
                      : '${address?.label ?? ''}\n'
                            '${address?.fullAddress ?? ''}',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textInk,
                  ).copyWith(fontWeight: FontWeight.w700, height: 1.25),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _InfoCard(
                title: 'Payment',
                icon: Icons.payments_outlined,
                onEdit: onEditPayment,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).surfaceReadonly,
                    borderRadius: AppRadius.smRadius,
                    border: Border.all(
                      color: AppPalette.of(context).borderDefault,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        payment == PaymentMethod.cod
                            ? Icons.payments_outlined
                            : Icons.phone_android,
                        size: 16,
                        color: AppPalette.of(context).textInk,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          payment == PaymentMethod.cod
                              ? 'Cash on Delivery (COD)'
                              : payment.label,
                          style: AppTypography.caption(
                            color: AppPalette.of(context).textInk,
                          ).copyWith(fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _ItemsCard(lines: lines),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Order Notes (Optional)',
                style: AppTypography.caption(
                  color: AppPalette.of(context).textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: notesCtrl,
                maxLines: 3,
                style: AppTypography.bodyRegular(
                  color: AppPalette.of(context).textInk,
                ),
                decoration: InputDecoration(
                  hintText: 'e.g., Please deliver to the side loading dock...',
                  hintStyle: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textTertiary,
                  ),
                  filled: true,
                  fillColor: AppPalette.of(context).surface,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.smRadius,
                    borderSide: BorderSide(
                      color: AppPalette.of(context).borderDefault,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.smRadius,
                    borderSide: BorderSide(
                      color: AppPalette.of(context).borderDefault,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadius.smRadius,
                    borderSide: BorderSide(
                      color: AppPalette.of(context).brandDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _TotalsCard(totals: totals),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.icon,
    required this.onEdit,
    required this.child,
  });

  final String title;
  final IconData icon;
  final VoidCallback onEdit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg + 1),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppPalette.of(context).brandDark),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).textInk,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Edit',
                  style: AppTypography.caption(
                    color: AppPalette.of(context).brandDark,
                  ).copyWith(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.lines});

  final List<CheckoutReviewLine> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            color: AppPalette.of(context).surfaceReadonly,
            child: Text(
              'Items (${lines.length})',
              style: AppTypography.h4(
                color: AppPalette.of(context).textInk,
              ).copyWith(fontSize: 18, height: 24 / 18),
            ),
          ),
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: AppPalette.of(context).borderDefault),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: AppRadius.smRadius,
                    child: ColoredBox(
                      color: AppPalette.of(context).surface,
                      child: AppImage(
                        lines[i].imageAsset,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        placeholder: const SizedBox(
                          width: 64,
                          height: 64,
                          child: Icon(Icons.image_not_supported_outlined),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lines[i].name,
                          style: AppTypography.bodySemibold(
                            color: AppPalette.of(context).textInk,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Qty: ${lines[i].quantity}',
                          style: AppTypography.bodyRegular(
                            color: AppPalette.of(context).textSecondary,
                          ),
                        ),
                        if (lines[i].originalUnitPrice != null &&
                            lines[i].originalUnitPrice! > lines[i].unitPrice)
                          Text(
                            'Was ${formatRs(lines[i].originalUnitPrice!)} · Save ${formatRs((lines[i].originalUnitPrice! - lines[i].unitPrice) * lines[i].quantity)}',
                            style: AppTypography.caption(
                              color: AppPalette.of(context).success,
                            ),
                          ),
                        Text(
                          '${formatRs(lines[i].unitPrice)} / unit',
                          style: AppTypography.caption(
                            color: AppPalette.of(context).textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      formatRs(lines[i].lineTotal),
                      textAlign: TextAlign.right,
                      style:
                          AppTypography.bodySemibold(
                            color: AppPalette.of(context).textInk,
                          ).copyWith(
                            fontSize: 18,
                            height: 24 / 18,
                            fontWeight: FontWeight.w700,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.totals});

  final CheckoutTotals totals;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg + 1),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
      ),
      child: Column(
        children: [
          _CheckoutPriceRow(
            label: 'Subtotal',
            value: formatRs(totals.subtotal),
          ),
          if (totals.delivery > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _CheckoutPriceRow(
              label: 'Delivery Fee',
              value: totals.freeDelivery ? 'Free' : formatRs(totals.delivery),
              valueColor: totals.freeDelivery
                  ? AppPalette.of(context).brandDark
                  : AppPalette.of(context).textInk,
            ),
          ],
          if (totals.taxPercent > 0 || totals.tax > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _CheckoutPriceRow(
              label: totals.taxPercent > 0
                  ? 'Tax (${formatTaxPercent(totals.taxPercent)}%)'
                  : 'Tax',
              value: formatRs(totals.tax, withDecimals: true),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Divider(height: 1, color: Color(0x80BEC9C6)),
          ),
          _CheckoutPriceRow(
            label: 'Grand Total',
            value: formatRs(totals.grandTotal),
            emphasize: true,
            large: true,
          ),
        ],
      ),
    );
  }
}

class _CheckoutPriceRow extends StatelessWidget {
  const _CheckoutPriceRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasize = false,
    this.large = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasize;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final labelStyle = emphasize
        ? AppTypography.h4(
            color: AppPalette.of(context).textInk,
          ).copyWith(fontSize: large ? 18 : 16, height: 24 / (large ? 18 : 16))
        : AppTypography.bodyRegular(color: AppPalette.of(context).textInk);

    final valueStyle = emphasize
        ? (large
              ? AppTypography.h1(
                  color: AppPalette.of(context).brandDark,
                ).copyWith(fontSize: 24, height: 32 / 24)
              : AppTypography.bodySemibold(
                  color: AppPalette.of(context).brandDark,
                ).copyWith(
                  fontSize: 20,
                  height: 24 / 20,
                  fontWeight: FontWeight.w700,
                ))
        : AppTypography.bodySemibold(
            color: valueColor ?? AppPalette.of(context).textInk,
          );

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: labelStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          value,
          textAlign: TextAlign.right,
          style: valueStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
