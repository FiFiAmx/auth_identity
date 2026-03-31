# auth_identity

一个面向 Flutter 的通用身份登录包（与具体业务解耦）。

这个包只关注“身份登录能力”，包括：

- Google 登录
- Apple 登录
- Guest（游客）登录
- Email 登录抽象（具体后端请求由宿主项目实现）

> 包内**不包含业务逻辑**：不处理路由跳转、不弹 Toast、不做埋点、不定义后端 token 交换策略。

## 功能特性

- 统一凭证模型：`AuthCredential`
- 统一事件流：`AuthEvent`
- Adapter 架构：方便多项目复用
- 内置 SDK 适配器：Google / Apple
- 提供 Callback 适配器：Guest / Email（便于宿主快速接入）

## 安装

```yaml
dependencies:
  auth_identity:
    path: packages/auth_identity
```

## 设计边界（非常重要）

- **插件负责**：身份登录能力 + 统一事件流
- **宿主项目负责**：路由、Toast、埋点、后端 token 交换、接口细节

这样可以最大化复用，避免把业务绑死在插件里。

## 快速接入

```dart
final client = AuthIdentityClient(
  googleAdapter: GoogleSignInAuthAdapter(),
  appleAdapter: AppleSignInAuthAdapter(
    config: AppleSignInConfig(
      // 仅在 Android/Web 的 Apple 登录链路需要时设置
      webAuthenticationOptions: null,
    ),
  ),
  guestAdapter: CallbackGuestAuthAdapter(
    onSignIn: () async => const AuthCredential(
      provider: AuthProviderType.guest,
      userId: 'guest-user-id',
    ),
  ),
  emailAdapter: CallbackEmailAuthAdapter(
    onRequestCode: (request) async {
      // 宿主项目调用后端：发送邮箱验证码
    },
    onSignIn: (request) async {
      // 宿主项目调用后端：邮箱登录
      return const AuthCredential(
        provider: AuthProviderType.email,
        userId: 'email-user-id',
      );
    },
  ),
);

// 可选：全局监听事件（日志/埋点/调试）
final sub = client.events.listen((event) {
  // 例如：记录 event.type、provider、error
});

// 推荐：页面逻辑优先直接调用并处理返回值/异常
await client.signInWithGoogle();
await client.requestEmailVerificationCode(
  const EmailCodeRequest(email: 'dev@example.com'),
);
await client.signInWithEmail(
  EmailSignInRequest(email: 'dev@example.com', code: '123456'),
);

await sub.cancel();
await client.dispose();
```

## `events.listen` 和直接调用怎么选？

推荐组合方式：

- **直接调用（`await signIn...`）**：处理页面级逻辑  
  例如按钮 loading、页面内错误展示、局部状态更新
- **统一监听（`events.listen`）**：处理全局横切能力  
  例如日志、埋点、监控、调试面板

这套模式在多项目复用时最稳。

## Guest / Email 接口实现写在哪里？

建议：

- **接口定义留在插件里**（已提供）
  - `GuestAuthAdapter`
  - `EmailAuthAdapter`
- **具体实现写在宿主项目里**
  - 例如：
    - `lib/auth/adapters/app_guest_auth_adapter.dart`
    - `lib/auth/adapters/app_email_auth_adapter.dart`

如果多个项目后端协议完全一致，再把“具体实现”抽成第二个共享包。

## Email 登录契约（后端相关）

插件只定义契约，不定义后端协议：

- `requestVerificationCode(EmailCodeRequest)`
- `signIn(EmailSignInRequest)`

宿主项目负责：

- 请求地址
- 请求参数
- 错误码处理
- 返回映射到 `AuthCredential`

## 平台配置说明

Google / Apple 的平台配置由宿主项目完成：

- Android / iOS 工程配置
- Apple Sign-In capability 与 redirect 配置

Android Google 登录常见注意点：

- `serverClientId` 通常必填
- 使用 OAuth Web client id（`client_type=3`）

## 示例工程

可运行示例见 `example/`，包含：

- Google / Apple / Guest / Email 调试入口
- 事件流日志面板
- Guest / Email 的 mock 实现示例
