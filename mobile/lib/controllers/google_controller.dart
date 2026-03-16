// lib/services/auth_notifier.dart
//
// Drop-in ChangeNotifier for managing auth state.
// Works with Provider, but the pattern is the same for Riverpod/BLoC.
//
// Usage (main.dart):
//   ChangeNotifierProvider(
//     create: (_) => AuthNotifier(baseUrl: 'http://localhost:8000')..init(),
//   )
//
// Usage (widget):
//   final auth = context.watch<AuthNotifier>();
//   if (auth.isLoading) return CircularProgressIndicator();
//   if (auth.session != null) return HomeScreen();
//   return LoginScreen();

import 'package:edu_management/register.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

mixin GoogleAuthMixin on ChangeNotifier {
  final bool _googleLoading = false;
  bool get googleLoading => _googleLoading;

  String? _googleError;
  String? get googleError => _googleError;

  void clearGoogleError() {
    _googleError = null;
    notifyListeners();
  }
}

class AuthNotifier extends ChangeNotifier with GoogleAuthMixin {
  final AuthService _service = getIt<AuthService>();

  AuthStatus  _status  = AuthStatus.unknown;
  UserSession? _session;
  String?      _error;
  bool         _loading = false;

  AuthStatus   get status   => _status;
  UserSession? get session  => _session;
  String?      get error    => _error;
  bool         get isLoading => _loading;
  bool         get isAuthed  => _status == AuthStatus.authenticated;

  String? get token => _session?.accessToken;

  // ── Restore persisted session on app start ────────────────
  Future<void> init() async {
    final saved = await _service.loadSession();
    if (saved != null) {
      _session = saved;
      _status  = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // ── Google sign-in ────────────────────────────────────────
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    try {
      _session = UserSession.fromJson(await _service.signInWithGoogle());
      _status  = AuthStatus.authenticated;
      _error   = null;
      notifyListeners();
      return true;
    } catch (e) {
      if (!isCancelledByUser(e)) _error = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Email sign-in ─────────────────────────────────────────
  Future<bool> signInWithEmail(String email, String password) async {
    _setLoading(true);
    try {
      _session = await _service.signInWithEmail(email, password);
      _status  = AuthStatus.authenticated;
      _error   = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error  = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Sign out ──────────────────────────────────────────────
  Future<void> signOut() async {
    await _service.signOut(bearerToken: _session?.accessToken);
    _session = null;
    _status  = AuthStatus.unauthenticated;
    _error   = null;
    notifyListeners();
  }

  // ── Link / unlink Google (from profile screen) ────────────
  Future<String?> linkGoogle() async {
    if (token == null) return 'Not authenticated';
    try {
      await _service.linkGoogle(token!);
      return null; // success
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> unlinkGoogle() async {
    if (token == null) return 'Not authenticated';
    try {
      await _service.unlinkGoogle(token!);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  void clearError() { _error = null; notifyListeners(); }

  void _setLoading(bool v) { _loading = v; notifyListeners(); }
}