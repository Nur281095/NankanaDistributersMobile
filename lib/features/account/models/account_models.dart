/// Account, address, and support domain models.
library;

import '../../../core/models/app_settings.dart';
import '../../../core/models/user.dart';
import '../../cart/models/cart_models.dart';

/// Signed-in user profile shown on the Account hub header and Edit Profile
/// form.
class AccountProfile {
  const AccountProfile({
    required this.fullName,
    required this.phone,
    required this.email,
  });

  final String fullName;
  final String phone;
  final String email;

  /// First letters of up to the first two words in [fullName], uppercased.
  /// Falls back to an empty string when [fullName] is blank.
  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    if (words.length == 1) return words.first[0].toUpperCase();
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  factory AccountProfile.fromUser(User user) {
    return AccountProfile(
      fullName: user.name,
      phone: user.phone,
      email: user.email ?? '',
    );
  }
}

/// A saved delivery address (shop / godown / branch) shown in the Address
/// Book and reused by Checkout.
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.contactName,
    required this.phone,
    required this.addressBlock,
    required this.street,
    required this.city,
    required this.area,
    this.isDefault = false,
  });

  final String id;

  /// Short name e.g. "Main Shop".
  final String label;
  final String contactName;
  final String phone;

  /// Multi-line display string used by [AddressCard] (street + city/area).
  final String addressBlock;
  final String street;
  final String city;
  final String area;
  final bool isDefault;

  SavedAddress copyWith({
    String? label,
    String? contactName,
    String? phone,
    String? addressBlock,
    String? street,
    String? city,
    String? area,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id,
      label: label ?? this.label,
      contactName: contactName ?? this.contactName,
      phone: phone ?? this.phone,
      addressBlock: addressBlock ?? this.addressBlock,
      street: street ?? this.street,
      city: city ?? this.city,
      area: area ?? this.area,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

/// A single policy block (title + body) rendered on the Support screen.
class SupportPolicy {
  const SupportPolicy({required this.title, required this.body});

  final String title;
  final String body;
}

/// Business information shown on the Support screen.
class SupportInfo {
  const SupportInfo({required this.businessName, required this.policies});

  final String businessName;
  final List<SupportPolicy> policies;

  factory SupportInfo.fromSettings(AppSettings? settings) {
    final businessName = settings?.businessName.trim() ?? '';
    final deliveryFee = switch (settings) {
      null => '',
      AppSettings(:final deliveryCharges) when deliveryCharges <= 0 =>
        ' Delivery is free.',
      AppSettings(:final deliveryCharges, :final freeDeliveryMinAmount) =>
        ' Standard delivery fee is ${formatRs(deliveryCharges)} '
            '(free above ${formatRs(freeDeliveryMinAmount)}).',
    };

    return SupportInfo(
      businessName: businessName.isEmpty ? 'Al Basit Traders' : businessName,
      policies: [
        SupportPolicy(
          title: 'Delivery Policy',
          body:
              'Orders are delivered within 12–24 hours in Nankana Sahib only.'
              '$deliveryFee',
        ),
        const SupportPolicy(
          title: 'Minimum Order',
          body: 'The minimum order is PKR 1,000.',
        ),
        const SupportPolicy(
          title: 'Returns & Exchanges',
          body:
              'Damaged or incorrect items can be returned within 48 hours '
              'of delivery for a full refund or exchange.',
        ),
      ],
    );
  }
}
