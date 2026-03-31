import '../models/auth_credential.dart';
import '../models/auth_provider_type.dart';
import '../models/email_auth_requests.dart';
import 'email_auth_adapter.dart';

typedef EmailRequestCodeHandler =
    Future<void> Function(EmailCodeRequest request);
typedef EmailSignInHandler =
    Future<AuthCredential> Function(EmailSignInRequest request);
typedef EmailSignOutHandler = Future<void> Function();

class CallbackEmailAuthAdapter implements EmailAuthAdapter {
  CallbackEmailAuthAdapter({
    this.onRequestCode,
    required this.onSignIn,
    this.onSignOut,
  });

  final EmailRequestCodeHandler? onRequestCode;
  final EmailSignInHandler onSignIn;
  final EmailSignOutHandler? onSignOut;

  @override
  Future<void> requestVerificationCode(EmailCodeRequest request) async {
    await onRequestCode?.call(request);
  }

  @override
  Future<AuthCredential> signIn(EmailSignInRequest request) async {
    final credential = await onSignIn(request);
    if (credential.provider != AuthProviderType.email) {
      return AuthCredential(
        provider: AuthProviderType.email,
        idToken: credential.idToken,
        accessToken: credential.accessToken,
        authorizationCode: credential.authorizationCode,
        userId: credential.userId,
        email: credential.email,
        displayName: credential.displayName,
        rawData: credential.rawData,
      );
    }
    return credential;
  }

  @override
  Future<void> signOut() async {
    await onSignOut?.call();
  }
}
