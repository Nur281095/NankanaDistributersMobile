import 'api_exception.dart';

/// Maps [ApiException] to UI-friendly copy for [AppToast] / [ErrorBanner].
///
/// Feature screens (Phase 1+) should prefer this over raw exception strings.
String presentApiError(Object error) {
  if (error is ApiException) {
    return error.displayMessage;
  }
  return 'Something went wrong. Please try again.';
}

/// True when the UI should navigate to the session-expired screen.
bool shouldForceReauth(Object error) {
  return error is UnauthorizedException;
}
