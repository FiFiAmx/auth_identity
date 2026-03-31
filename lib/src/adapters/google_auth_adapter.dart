import '../models/auth_credential.dart';

/// Google 身份登录抽象契约。
///
/// 宿主可替换实现（官方 SDK、企业 SSO 包装等）。
abstract class GoogleAuthAdapter {
  Future<AuthCredential> signIn();
  Future<void> signOut();
}
