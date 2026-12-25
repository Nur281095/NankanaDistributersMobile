/// Pakistani mobile: `03` + 9 digits (e.g. `03001234567`).
final RegExp pakistanPhonePattern = RegExp(r'^03[0-9]{9}$');

/// Strips spaces and dashes and rewrites +92, 92 or 0092 prefixes to 03XXXXXXXXX.
/// Anything else is returned unprefixed for [isValidPakistanPhone] to reject.
String normalizePhone(String phone) {
  final compact = phone.replaceAll(RegExp(r'[\s-]'), '');
  final match = RegExp(r'^(?:\+92|0092|92)0?(3[0-9]{9})$').firstMatch(compact);
  return match == null ? compact : '0${match[1]}';
}

bool isValidPakistanPhone(String phone) {
  return pakistanPhonePattern.hasMatch(phone.trim());
}

/// Password rule matching Laravel `Password::min(8)->letters()->numbers()`.
bool isValidAppPassword(String password) {
  if (password.length < 8) return false;
  final hasLetter = RegExp(r'[A-Za-z]').hasMatch(password);
  final hasNumber = RegExp(r'\d').hasMatch(password);
  return hasLetter && hasNumber;
}
