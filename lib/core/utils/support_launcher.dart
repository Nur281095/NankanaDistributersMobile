import 'package:url_launcher/url_launcher.dart';

/// Opens phone / WhatsApp / email for customer support contacts.
abstract final class SupportLauncher {
  /// Official support WhatsApp shown to customers.
  static const defaultWhatsapp = '+923331777958';

  static Future<bool> call(String phone) async {
    final digits = digitsOnly(phone);
    if (digits.isEmpty) return false;
    final dialNumber = phone.trimLeft().startsWith('+') ? '+$digits' : digits;
    return _launch(Uri(scheme: 'tel', path: dialNumber));
  }

  static Future<bool> whatsapp(String phoneOrWaMe) async {
    final international = internationalDigits(phoneOrWaMe);
    if (international == null) return false;

    // Opens the installed app (WhatsApp or WhatsApp Business).
    final openedApp = await _launch(
      Uri.parse('whatsapp://send?phone=$international'),
    );
    if (openedApp) return true;

    // No app: same browser page as api.whatsapp.com "Chat on WhatsApp".
    return _launch(
      Uri.parse('https://api.whatsapp.com/send?phone=$international'),
    );
  }

  static Future<bool> email(String address) async {
    final trimmed = address.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) return false;
    return _launch(Uri(scheme: 'mailto', path: trimmed));
  }

  static String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  /// Pakistan local numbers (`03…`) become `92…`. Already-international
  /// numbers are left as digits only.
  static String? internationalDigits(String phoneOrWaMe) {
    final digits = digitsOnly(phoneOrWaMe);
    if (digits.isEmpty) return null;
    if (digits.startsWith('0')) return '92${digits.substring(1)}';
    return digits;
  }

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
