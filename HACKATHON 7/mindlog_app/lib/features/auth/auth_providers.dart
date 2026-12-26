import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindlog_app/core/database.dart';

// ──────────────────────────────────────────────────────────
// AuthState
// ──────────────────────────────────────────────────────────

class AuthState {
  final bool isSignedIn;
  final String? userId;
  final String? email;

  const AuthState({this.isSignedIn = false, this.userId, this.email});

  AuthState copyWith({bool? isSignedIn, String? userId, String? email}) {
    return AuthState(
      isSignedIn: isSignedIn ?? this.isSignedIn,
      userId: userId ?? this.userId,
      email: email ?? this.email,
    );
  }
}

// ──────────────────────────────────────────────────────────
// AuthController — NotifierProvider for mutable auth state
// ──────────────────────────────────────────────────────────

class AuthController extends Notifier<AuthState> {
  AuthController(this._storage);

  final LocalStorage _storage;

  @override
  AuthState build() => const AuthState();

  void setSignedIn(String userId, String email) {
    _storage.setUserId(userId);
    _storage.setUserEmail(email);
    state = state.copyWith(isSignedIn: true, userId: userId, email: email);
  }

  void signOut() {
    state = const AuthState();
  }
}

final databaseProvider = Provider<LocalStorage>((ref) => LocalStorage());

final authProvider = NotifierProvider<AuthController, AuthState>(() {
  return AuthController(LocalStorage());
});

