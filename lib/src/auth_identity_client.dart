import 'dart:async';

import 'adapters/apple_auth_adapter.dart';
import 'adapters/email_auth_adapter.dart';
import 'adapters/google_auth_adapter.dart';
import 'adapters/guest_auth_adapter.dart';
import 'models/auth_credential.dart';
import 'models/auth_event.dart';
import 'models/auth_event_type.dart';
import 'models/auth_exception.dart';
import 'models/auth_provider_type.dart';
import 'models/email_auth_requests.dart';

/// 统一身份登录入口。
///
/// 设计目标：
/// - 只处理身份登录能力，不包含业务逻辑（路由/Toast/埋点/后端 token 策略）
/// - 通过 Adapter 适配不同平台或后端实现
/// - 提供事件流用于全局观测（调试、埋点、监控）
class AuthIdentityClient {
  AuthIdentityClient({
    this.googleAdapter,
    this.appleAdapter,
    this.guestAdapter,
    this.emailAdapter,
  });

  final GoogleAuthAdapter? googleAdapter;
  final AppleAuthAdapter? appleAdapter;
  final GuestAuthAdapter? guestAdapter;
  final EmailAuthAdapter? emailAdapter;

  final StreamController<AuthEvent> _eventController =
      StreamController<AuthEvent>.broadcast();

  /// 全局事件流（started/succeeded/failed/signOutCompleted）。
  ///
  /// 建议：
  /// - 页面级业务优先使用 signIn 方法的返回值/异常处理
  /// - events 用于全局观测和横切能力
  Stream<AuthEvent> get events => _eventController.stream;

  Future<AuthCredential> signInWithGoogle() {
    return _performSignIn(
      provider: AuthProviderType.google,
      signInAction: () async {
        final adapter = googleAdapter;
        if (adapter == null) {
          throw const AuthException(
            code: 'google_adapter_not_configured',
            message: 'GoogleAuthAdapter is not configured.',
          );
        }
        return adapter.signIn();
      },
    );
  }

  Future<AuthCredential> signInWithApple() {
    return _performSignIn(
      provider: AuthProviderType.apple,
      signInAction: () async {
        final adapter = appleAdapter;
        if (adapter == null) {
          throw const AuthException(
            code: 'apple_adapter_not_configured',
            message: 'AppleAuthAdapter is not configured.',
          );
        }
        return adapter.signIn();
      },
    );
  }

  Future<AuthCredential> signInAsGuest() {
    return _performSignIn(
      provider: AuthProviderType.guest,
      signInAction: () async {
        final adapter = guestAdapter;
        if (adapter == null) {
          throw const AuthException(
            code: 'guest_adapter_not_configured',
            message: 'GuestAuthAdapter is not configured.',
          );
        }
        return adapter.signIn();
      },
    );
  }

  Future<void> requestEmailVerificationCode(EmailCodeRequest request) async {
    final adapter = emailAdapter;
    if (adapter == null) {
      throw const AuthException(
        code: 'email_adapter_not_configured',
        message: 'EmailAuthAdapter is not configured.',
      );
    }
    await adapter.requestVerificationCode(request);
  }

  Future<AuthCredential> signInWithEmail(EmailSignInRequest request) {
    return _performSignIn(
      provider: AuthProviderType.email,
      signInAction: () async {
        final adapter = emailAdapter;
        if (adapter == null) {
          throw const AuthException(
            code: 'email_adapter_not_configured',
            message: 'EmailAuthAdapter is not configured.',
          );
        }
        return adapter.signIn(request);
      },
    );
  }

  Future<void> signOut({
    bool google = true,
    bool apple = true,
    bool guest = true,
    bool email = true,
  }) async {
    if (google) {
      await googleAdapter?.signOut();
    }
    if (apple) {
      await appleAdapter?.signOut();
    }
    if (guest) {
      await guestAdapter?.signOut();
    }
    if (email) {
      await emailAdapter?.signOut();
    }
    _emit(AuthEvent(type: AuthEventType.signOutCompleted));
  }

  Future<AuthCredential> _performSignIn({
    required AuthProviderType provider,
    required Future<AuthCredential> Function() signInAction,
  }) async {
    _emit(AuthEvent(type: AuthEventType.signInStarted, provider: provider));
    try {
      final credential = await signInAction();
      _emit(
        AuthEvent(
          type: AuthEventType.signInSucceeded,
          provider: provider,
          credential: credential,
        ),
      );
      return credential;
    } catch (error, stackTrace) {
      _emit(
        AuthEvent(
          type: AuthEventType.signInFailed,
          provider: provider,
          error: error,
          stackTrace: stackTrace,
        ),
      );
      rethrow;
    }
  }

  void _emit(AuthEvent event) {
    if (!_eventController.isClosed) {
      _eventController.add(event);
    }
  }

  Future<void> dispose() async {
    // 与 StreamController 生命周期一致，避免监听泄漏。
    await _eventController.close();
  }
}
