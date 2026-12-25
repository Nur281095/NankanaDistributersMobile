/// Builds a one-shot HTML document that POSTs [fields] to [actionUrl].
String buildAutoSubmitPaymentForm({
  required String actionUrl,
  required Map<String, String> fields,
}) {
  final buffer = StringBuffer()
    ..writeln('<!DOCTYPE html>')
    ..writeln('<html><head><meta charset="utf-8">')
    ..writeln(
      '<meta name="viewport" content="width=device-width, initial-scale=1">',
    )
    ..writeln('<title>Redirecting…</title></head><body>')
    ..writeln('<p>Redirecting to payment gateway…</p>')
    ..writeln(
      '<form id="gateway" method="POST" action="${_escapeAttr(actionUrl)}">',
    );

  for (final entry in fields.entries) {
    buffer.writeln(
      '<input type="hidden" name="${_escapeAttr(entry.key)}" '
      'value="${_escapeAttr(entry.value)}" />',
    );
  }

  buffer
    ..writeln('</form>')
    ..writeln(
      '<script>document.getElementById("gateway").submit();</script>',
    )
    ..writeln('</body></html>');

  return buffer.toString();
}

String _escapeAttr(String value) {
  return value
      .replaceAll('&', '&amp;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}

/// True when the WebView has reached a gateway return / callback URL.
bool isPaymentCallbackUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return false;
  final path = uri.path.toLowerCase();
  return path.contains('/payments/callback/') ||
      path.contains('/api/v1/payments/callback/');
}
