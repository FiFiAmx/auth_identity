import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../models/auth_credential.dart';
import '../models/auth_exception.dart';
import '../models/auth_provider_type.dart';
import 'apple_auth_adapter.dart';

/// Apple 登录初始化配置。
///
/// Android 场景通常需要 [webAuthenticationOptions]：
/// - clientId
/// - redirectUri
class AppleSignInConfig {
  const AppleSignInConfig({
    this.scopes = const <AppleIDAuthorizationScopes>[
      AppleIDAuthorizationScopes.email,
      AppleIDAuthorizationScopes.fullName,
    ],
    this.webAuthenticationOptions,
  });

  final List<AppleIDAuthorizationScopes> scopes;
  final WebAuthenticationOptions? webAuthenticationOptions;
}

class AppleSignInAuthAdapter implements AppleAuthAdapter {
  AppleSignInAuthAdapter({this.config = const AppleSignInConfig()});

  final AppleSignInConfig config;

  @override
  Future<AuthCredential> signIn() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: config.scopes,
        webAuthenticationOptions: config.webAuthenticationOptions,
      );
      return AuthCredential(
        provider: AuthProviderType.apple,
        idToken: appleCredential.identityToken,
        authorizationCode: appleCredential.authorizationCode,
        userId: appleCredential.userIdentifier,
        email: appleCredential.email,
        displayName: _buildDisplayName(
          appleCredential.givenName,
          appleCredential.familyName,
        ),
        rawData: <String, dynamic>{
          if (appleCredential.givenName != null)
            'given_name': appleCredential.givenName!,
          if (appleCredential.familyName != null)
            'family_name': appleCredential.familyName!,
        },
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      throw AuthException(
        code: 'apple_sign_in_failed',
        message: error.message,
        cause: error,
      );
    } catch (error) {
      throw AuthException(
        code: 'apple_sign_in_unknown_error',
        message: 'Unknown error during Apple sign in.',
        cause: error,
      );
    }
  }

  @override
  Future<void> signOut() async {}

  String? _buildDisplayName(String? givenName, String? familyName) {
    final parts = <String>[
      if (givenName != null && givenName.isNotEmpty) givenName,
      if (familyName != null && familyName.isNotEmpty) familyName,
    ];
    return parts.isEmpty ? null : parts.join(' ');
  }
}
