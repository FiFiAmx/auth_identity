import 'auth_provider_type.dart';

class AuthCredential {
  const AuthCredential({
    required this.provider,
    this.idToken,
    this.accessToken,
    this.authorizationCode,
    this.userId,
    this.email,
    this.displayName,
    this.avatarUrl,
    this.rawData = const <String, dynamic>{},
  });

  final AuthProviderType provider;
  final String? idToken;
  final String? accessToken;
  final String? authorizationCode;
  final String? userId;
  final String? email;
  final String? displayName;
  final String? avatarUrl;
  final Map<String, dynamic> rawData;
}
