import '../device/device_id_provider.dart';
import '../models/auth_credential.dart';
import '../models/auth_provider_type.dart';
import 'guest_auth_adapter.dart';

/// 基于设备唯一标识的游客登录适配器。
class DeviceIdGuestAuthAdapter implements GuestAuthAdapter {
  DeviceIdGuestAuthAdapter({this.displayName = 'Guest'});

  final String displayName;

  @override
  Future<AuthCredential> signIn() async {
    final deviceId = await DeviceIdProvider.getDeviceId();
    return AuthCredential(
      provider: AuthProviderType.guest,
      userId: deviceId,
      displayName: displayName,
    );
  }

  @override
  Future<void> signOut() async {}
}
