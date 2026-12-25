import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/models/app_settings.dart';

void main() {
  group('AppSettings.fromJson', () {
    test('parses full public settings payload', () {
      final settings = AppSettings.fromJson({
        'business_name': 'Al Basit Traders',
        'currency': 'PKR',
        'free_delivery_min_amount': 999,
        'delivery_charges': 150,
        'min_order_amount': 0,
        'order_cancel_limit_minutes': 5,
        'cod_enabled': true,
        'jazzcash_enabled': false,
        'easypaisa_enabled': 0,
        'support_phone': '03001234567',
        'support_whatsapp': '923001234567',
        'support_email': 'support@nankanadistributors.com',
        'customer_areas': [
          {'value': 'guru-bazar', 'label': 'Guru Bazar'},
          {'value': 'railway-road', 'label': 'Railway Road'},
        ],
      });

      expect(settings.businessName, 'Al Basit Traders');
      expect(settings.currency, 'PKR');
      expect(settings.freeDeliveryMinAmount, 999);
      expect(settings.deliveryCharges, 150);
      expect(settings.taxPercent, 0.5);
      expect(settings.orderCancelLimitMinutes, 5);
      expect(settings.codEnabled, isTrue);
      expect(settings.jazzcashEnabled, isFalse);
      expect(settings.easypaisaEnabled, isFalse);
      expect(settings.supportEmail, contains('@'));
      expect(settings.customerAreas, [
        (value: 'guru-bazar', label: 'Guru Bazar'),
        (value: 'railway-road', label: 'Railway Road'),
      ]);
      expect(
        AppSettings.fromJson(settings.toJson()).customerAreas,
        settings.customerAreas,
      );
    });

    test('keeps a zero delivery fee and parses the tax percent', () {
      final settings = AppSettings.fromJson({
        'delivery_charges': 0,
        'tax_percent': '0.50',
      });

      expect(settings.deliveryCharges, 0);
      expect(settings.taxPercent, 0.5);
      expect(settings.freeDeliveryMinAmount, 1000);
      expect(settings.customerAreas, isEmpty);
    });

    test('coerces string numbers and bool flags', () {
      final settings = AppSettings.fromJson({
        'business_name': 'Nankana',
        'currency': 'PKR',
        'free_delivery_min_amount': '999.50',
        'delivery_charges': '150',
        'min_order_amount': '100',
        'order_cancel_limit_minutes': '5',
        'cod_enabled': '1',
        'jazzcash_enabled': 'true',
        'easypaisa_enabled': 'false',
        'support_phone': '',
        'support_whatsapp': '',
        'support_email': '',
      });

      expect(settings.freeDeliveryMinAmount, 999.5);
      expect(settings.codEnabled, isTrue);
      expect(settings.jazzcashEnabled, isTrue);
      expect(settings.easypaisaEnabled, isFalse);
    });
  });
}
