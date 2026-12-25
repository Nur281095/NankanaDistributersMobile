import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/features/account/data/account_mock_data.dart';

void main() {
  test('address form only offers Nankana Sahib', () {
    expect(AccountMockData.cities, const ['Nankana Sahib']);
    expect(AccountMockData.serviceCity, 'Nankana Sahib');
  });
}
