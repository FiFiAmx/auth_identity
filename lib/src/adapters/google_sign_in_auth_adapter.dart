import 'package:google_sign_in/google_sign_in.dart';

import '../models/auth_credential.dart';
import '../models/auth_exception.dart';
import '../models/auth_provider_type.dart';
import 'google_auth_adapter.dart';

/// Google 登录初始化配置。
///
/// Android 场景常见配置：
/// - [serverClientId] 使用 OAuth Web client id（client_type=3）
class GoogleSignInConfig {
  const GoogleSignInConfig({this.clientId, this.serverClientId});

  final String? clientId;
  final String? serverClientId;
}

class GoogleSignInAuthAdapter implements GoogleAuthAdapter {
  GoogleSignInAuthAdapter({
    GoogleSignIn? googleSignIn,
    this.config = const GoogleSignInConfig(),
  }) : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final GoogleSignIn _googleSignIn;
  final GoogleSignInConfig config;
  bool _isInitialized = false;

  Future<void> _ensureInitialized() async {
    if (_isInitialized) {
      return;
    }
    await _googleSignIn.initialize(
      clientId: config.clientId,
      serverClientId: config.serverClientId,
    );
    _isInitialized = true;
  }

  @override
  Future<AuthCredential> signIn() async {
    try {
      await _ensureInitialized();
      final account = await _googleSignIn.authenticate(
        scopeHint: const ['email'],
      );
      final auth = account.authentication;
      return AuthCredential(
        provider: AuthProviderType.google,
        idToken: auth.idToken,
        userId: account.id,
        email: account.email,
        displayName: account.displayName,
        avatarUrl: account.photoUrl,
        rawData: <String, dynamic>{
          if (account.photoUrl != null) 'avatar_url': account.photoUrl,
        },
      );
    } on GoogleSignInException catch (error) {
      throw AuthException(
        code: 'google_sign_in_failed',
        message: error.description ?? 'Google sign in failed.',
        cause: error,
      );
    } catch (error) {
      throw AuthException(
        code: 'google_sign_in_unknown_error',
        message: 'Unknown error during Google sign in.',
        cause: error,
      );
    }
  }

  @override
  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }
}
