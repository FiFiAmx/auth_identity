import 'auth_credential.dart';
import 'auth_event_type.dart';
import 'auth_provider_type.dart';

class AuthEvent {
  AuthEvent({
    required this.type,
    this.provider,
    this.credential,
    this.error,
    this.stackTrace,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  final AuthEventType type;
  final AuthProviderType? provider;
  final AuthCredential? credential;
  final Object? error;
  final StackTrace? stackTrace;
  final DateTime timestamp;
}
