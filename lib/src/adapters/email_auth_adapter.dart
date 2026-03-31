import '../models/auth_credential.dart';
import '../models/email_auth_requests.dart';

/// 邮箱登录适配器契约。
///
/// 注意：
/// - 邮箱验证码发送、邮箱登录通常是后端强绑定能力
/// - 推荐在宿主项目实现该接口（而不是写死在插件）
abstract class EmailAuthAdapter {
  /// 请求发送邮箱验证码。
  Future<void> requestVerificationCode(EmailCodeRequest request);

  /// 使用邮箱验证码或密码完成身份登录，返回标准化凭证。
  Future<AuthCredential> signIn(EmailSignInRequest request);

  /// 可选登出清理（由宿主自行决定需要清理什么状态）。
  Future<void> signOut();
}
