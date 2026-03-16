import 'package:edu_management/register.dart';


class UserSession {
  final String accessToken;
  final String userId;
  final String email;
  final String? name;
  final String? pictureUrl;
  final DateTime expiresAt;
  final bool isNewUser;

  const UserSession({
    required this.accessToken,
    required this.userId,
    required this.email,
    this.name,
    this.pictureUrl,
    required this.expiresAt,
    this.isNewUser = false,
  });

  factory UserSession.fromJson(Map<String, dynamic> j) => UserSession(
        accessToken: j['access_token'] as String,
        userId:      j['user_id']      as String,
        email:       j['email']        as String,
        name:        j['name']         as String?,
        pictureUrl:  j['picture_url']  as String?,
        expiresAt:   DateTime.parse(j['expires_at'] as String),
        isNewUser:   j['is_new_user']  as bool? ?? false,
      );

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'user_id':      userId,
        'email':        email,
        'name':         name,
        'picture_url':  pictureUrl,
        'expires_at':   expiresAt.toIso8601String(),
        'is_new_user':  isNewUser,
      };
}

class AuthService {
  final _networkApi = NetworkApi();
  static const _sessionKey = 'user_session';

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  Future<void> init() async {
    Logger.log(name: 'AuthService', 'Initializing Google Sign-In');
    await _googleSignIn.initialize(serverClientId: dotenv.env['GOOGLE_WEB_CLIENT_ID']);
    Logger.log(name: 'AuthService', 'Google Sign-In initialized');
  }

  Future<void> saveSession(Map<String, dynamic> session) async {
    await StorageLocal.storeData(_sessionKey, jsonEncode(session));
  }

  Future<UserSession?> loadSession() async {
    final raw = await StorageLocal.getData(_sessionKey);
    if (raw == null) return null;
    try {
      final session = UserSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (session.isExpired) {
        await clearSession();
        return null;
      }
      return session;
    } catch (_) {
      await clearSession();
      return null;
    }
  }

  Future<void> clearSession() async {
    await StorageLocal.removeStore(_sessionKey);
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    final GoogleSignInAccount account = await _googleSignIn.authenticate();

    final GoogleSignInAuthentication auth = account.authentication;
    final String? idToken = auth.idToken;

    if (idToken == null) {
      throw Exception(
        'Google Sign-In did not return an ID token. '
        'Make sure serverClientId is set to your Web OAuth Client ID.',
      );
    }

    try {
      final response = await _networkApi.post(
        '/auth/google',
        data: {'id_token': idToken},
      );
      final session = response.data as Map<String, dynamic>;
      Logger.log(name: 'AuthService', 'Google Sign-In successful : $session');

      await saveSession(session);
      return session;
    } on DioException catch (e) {
      final msg = (e.response?.data as Map?)?['detail'] ?? e.message ?? 'Sign-in failed';
      throw Exception(msg);
    }
  }

  Future<void> linkGoogle(String bearerToken) async {
    final GoogleSignInAccount account = await _googleSignIn.authenticate();

    final auth    = account.authentication;
    final idToken = auth.idToken;
    if (idToken == null) throw Exception('No ID token returned');

    try {
      await _networkApi.post(
        '/auth/google/link',
        data: {'id_token': idToken},
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
      );
    } on DioException catch (e) {
      final msg = (e.response?.data as Map?)?['detail'] ?? e.message ?? 'Link failed';
      throw Exception(msg);
    }
  }

  // ── Unlink Google ─────────────────────────────────────────
  Future<void> unlinkGoogle(String bearerToken) async {
    try {
      await _networkApi.delete(
        '/auth/google/unlink',
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
      );
    } on DioException catch (e) {
      final msg = (e.response?.data as Map?)?['detail'] ?? e.message ?? 'Unlink failed';
      throw Exception(msg);
    }
  }

  // ── Sign out (local + Google session) ─────────────────────
  Future<void> signOut({String? bearerToken}) async {
    // Revoke school token on server
    if (bearerToken != null) {
      try {
        await _networkApi.post(
          '/auth/logout',
          options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
        );
      } catch (_) {}
    }
    // Disconnect Google (clears cached account)
    await _googleSignIn.signOut();
    await clearSession();
  }

  // ── Email login (existing endpoint) ───────────────────────
  Future<UserSession> signInWithEmail(String email, String password) async {
    try {
      final response = await _networkApi.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      final data = response.data as Map<String, dynamic>;
      final session = UserSession(
        accessToken: data['access_token'] as String,
        userId:      (data['user'] as Map?)?['id']    as String? ?? '',
        email:       (data['user'] as Map?)?['email'] as String? ?? email,
        expiresAt:   DateTime.now().add(const Duration(days: 7)),
      );
      await saveSession(data);
      return session;
    } on DioException catch (e) {
      final msg = (e.response?.data as Map?)?['detail'] ?? e.message ?? 'Login failed';
      throw Exception(msg);
    }
  }
}

class CancelledByUser implements Exception {
  const CancelledByUser();
  @override
  String toString() => 'Sign-in cancelled';
}

bool isCancelledByUser(Object e) => e is CancelledByUser;