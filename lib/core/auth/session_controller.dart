import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import 'token_storage.dart';

/// High-level auth session state for routing and interceptors.
enum SessionStatus {
  /// Token not yet loaded from secure storage.
  unknown,

  /// No Bearer token — guest browsing allowed.
  guest,

  /// Valid token present (optionally with cached [SessionState.user]).
  authenticated,

  /// Server returned 401 — force re-login.
  expired,
}

class SessionState {
  const SessionState({
    required this.status,
    this.token,
    this.user,
  });

  final SessionStatus status;
  final String? token;
  final User? user;

  bool get isAuthenticated =>
      status == SessionStatus.authenticated && token != null;

  bool get isGuest =>
      status == SessionStatus.guest || status == SessionStatus.unknown;

  bool get isExpired => status == SessionStatus.expired;

  SessionState copyWith({
    SessionStatus? status,
    String? token,
    User? user,
    bool clearToken = false,
    bool clearUser = false,
  }) {
    return SessionState(
      status: status ?? this.status,
      token: clearToken ? null : (token ?? this.token),
      user: clearUser ? null : (user ?? this.user),
    );
  }
}

/// Owns the in-memory session and syncs it with [TokenStorage].
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState(status: SessionStatus.unknown);

  TokenStorage get _storage => ref.read(tokenStorageProvider);

  /// Load token from secure storage on app start.
  Future<void> restore() async {
    final token = await _storage.readToken();
    if (token == null || token.isEmpty) {
      state = const SessionState(status: SessionStatus.guest);
      return;
    }
    state = SessionState(status: SessionStatus.authenticated, token: token);
  }

  Future<void> setAuthenticated(String token, {User? user}) async {
    await _storage.writeToken(token);
    state = SessionState(
      status: SessionStatus.authenticated,
      token: token,
      user: user,
    );
  }

  void setUser(User user) {
    if (!state.isAuthenticated) return;
    state = state.copyWith(user: user);
  }

  Future<void> clear({required bool expired}) async {
    await _storage.clearToken();
    state = SessionState(
      status: expired ? SessionStatus.expired : SessionStatus.guest,
    );
  }

  /// Called by the Dio auth interceptor on HTTP 401.
  Future<void> markExpired() async {
    if (state.status == SessionStatus.expired) return;
    await clear(expired: true);
  }

  String? get bearerToken => state.token;
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return SecureTokenStorage();
});

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);
