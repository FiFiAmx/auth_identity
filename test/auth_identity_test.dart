import 'package:flutter_test/flutter_test.dart';

import 'package:auth_identity/auth_identity.dart';

void main() {
  test('emits sign in events for guest adapter', () async {
    final client = AuthIdentityClient(
      guestAdapter: CallbackGuestAuthAdapter(
        onSignIn: () async => const AuthCredential(
          provider: AuthProviderType.guest,
          userId: 'guest-001',
        ),
      ),
    );

    final events = <AuthEvent>[];
    final subscription = client.events.listen(events.add);

    final credential = await client.signInAsGuest();
    await Future<void>.delayed(Duration.zero);

    expect(credential.provider, AuthProviderType.guest);
    expect(events.length, 2);
    expect(events[0].type, AuthEventType.signInStarted);
    expect(events[1].type, AuthEventType.signInSucceeded);
    expect(events[1].credential?.userId, 'guest-001');

    await subscription.cancel();
    await client.dispose();
  });

  test('throws when email adapter is missing', () async {
    final client = AuthIdentityClient();
    expect(
      () => client.signInWithEmail(
        EmailSignInRequest(email: 'a@b.com', code: '123456'),
      ),
      throwsA(isA<AuthException>()),
    );

    await client.dispose();
  });
}
