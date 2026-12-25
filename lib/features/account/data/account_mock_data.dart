import '../models/account_models.dart';

/// Static mock data for the Account and Address Book screens.
abstract final class AccountMockData {
  static const AccountProfile profile = AccountProfile(
    fullName: 'Rizwan Ahmed',
    phone: '0300 1234567',
    email: 'rizwan@example.com',
  );

  static const List<SavedAddress> addresses = [
    SavedAddress(
      id: 'addr-main-shop',
      label: 'Main Shop',
      contactName: 'Rizwan Ahmed',
      phone: '0300 1234567',
      addressBlock: 'Shop #12, Anarkali Bazaar,\nLahore, Punjab',
      street: 'Shop #12, Anarkali Bazaar',
      city: 'Lahore',
      area: 'Anarkali',
      isDefault: true,
    ),
    SavedAddress(
      id: 'addr-godown-south',
      label: 'Godown South',
      contactName: 'Rizwan Ahmed',
      phone: '0300 1234567',
      addressBlock:
          'Warehouse #4, Multan Road Industrial Area,\nLahore, Punjab',
      street: 'Warehouse #4, Multan Road Industrial Area',
      city: 'Lahore',
      area: 'Multan Road',
    ),
    SavedAddress(
      id: 'addr-branch-2',
      label: 'Branch 2 - Multan Rd',
      contactName: 'Rizwan Ahmed',
      phone: '0321 9876543',
      addressBlock: 'Shop #7, Chowk Yateem Khana,\nMultan, Punjab',
      street: 'Shop #7, Chowk Yateem Khana',
      city: 'Multan',
      area: 'Chowk Yateem Khana',
    ),
  ];

  /// Empty-state helper for the Address Book QA preview.
  static const List<SavedAddress> emptyAddresses = [];

  /// Cities offered in the Address Form city dropdown.
  static const String serviceCity = 'Nankana Sahib';
  static const List<String> cities = [serviceCity];
}
