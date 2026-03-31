import '../models/auth_credential.dart';

/// 游客登录适配器契约。
///
/// 说明：
/// - 游客身份策略因项目而异（本地匿名、后端匿名账号等）
/// - 建议在宿主项目实现该接口并注入
abstract class GuestAuthAdapter {
  /// 获取游客身份凭证。
  Future<AuthCredential> signIn();

  /// 可选登出清理。
  Future<void> signOut();
}
