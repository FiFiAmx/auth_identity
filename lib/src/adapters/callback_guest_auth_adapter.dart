import '../models/auth_credential.dart';
import '../models/auth_provider_type.dart';
import 'guest_auth_adapter.dart';

typedef GuestSignInHandler = Future<AuthCredential> Function();
typedef GuestSignOutHandler = Future<void> Function();

class CallbackGuestAuthAdapter implements GuestAuthAdapter {
  CallbackGuestAuthAdapter({required this.onSignIn, this.onSignOut});

  final GuestSignInHandler onSignIn;
  final GuestSignOutHandler? onSignOut;

  @override
  Future<AuthCredential> signIn() async {
    final credential = await onSignIn();
    if (credential.provider != AuthProviderType.guest) {
      return AuthCredential(
        provider: AuthProviderType.guest,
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
