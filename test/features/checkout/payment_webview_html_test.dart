import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/features/checkout/data/payment_webview_html.dart';

void main() {
  test('buildAutoSubmitPaymentForm escapes attributes and includes fields', () {
    final html = buildAutoSubmitPaymentForm(
      actionUrl: 'https://pay.example/post?a=1&b=2',
      fields: {
        'storeId': '12"3',
        'amount': '10.00',
      },
    );

    expect(html, contains('method="POST"'));
    expect(html, contains('action="https://pay.example/post?a=1&amp;b=2"'));
    expect(html, contains('name="storeId"'));
    expect(html, contains('value="12&quot;3"'));
    expect(html, contains('document.getElementById("gateway").submit()'));
  });

  test('isPaymentCallbackUrl detects gateway return paths', () {
    expect(
      isPaymentCallbackUrl(
        'https://nankanadistributors.com/api/v1/payments/callback/jazzcash',
      ),
      isTrue,
    );
    expect(
      isPaymentCallbackUrl(
        'https://nankanadistributors.com/payments/callback/easypaisa?x=1',
      ),
      isTrue,
    );
    expect(
      isPaymentCallbackUrl('https://sandbox.jazzcash.com.pk/CustomerPortal'),
      isFalse,
    );
  });
}
