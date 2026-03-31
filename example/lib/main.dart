import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:auth_identity/auth_identity.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

Future<void> main() async {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auth Identity Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const AuthDemoPage(),
    );
  }
}

class AuthDemoPage extends StatefulWidget {
  const AuthDemoPage({super.key});

  @override
  State<AuthDemoPage> createState() => _AuthDemoPageState();
}

class _AuthDemoPageState extends State<AuthDemoPage> {
  // 登录插件客户端
  late final AuthIdentityClient _client;
  // 邮箱调试输入
  final TextEditingController _emailController = TextEditingController(
    text: 'demo@example.com',
  );
  final TextEditingController _codeController = TextEditingController(
    text: '123456',
  );
  final List<String> _logs = <String>[];

  @override
  void initState() {
    super.initState();

    // Android 上 Apple 登录常用的 web 配置（按实际项目替换）。
    final appleWebOptions =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? WebAuthenticationOptions(
            clientId: 'com.bytefong.aipdfcopilot.signin',
            redirectUri: Uri.parse(
              'https://bytefong-aipdfcopilot.firebaseapp.com/__/auth/handler',
            ),
          )
        : null;

    _client = AuthIdentityClient(
      googleAdapter: GoogleSignInAuthAdapter(
        config: GoogleSignInConfig(
          // Android 常用：填写 Web client id（client_type=3）
          serverClientId:
              '88655276160-4e1965snjjl6iijuqeengie2q2f70bdf.apps.googleusercontent.com',
        ),
      ),
      appleAdapter: AppleSignInAuthAdapter(
        config: AppleSignInConfig(webAuthenticationOptions: appleWebOptions),
      ),
      guestAdapter: CallbackGuestAuthAdapter(
        // 示例里使用 mock guest；生产环境建议替换成后端匿名登录。
        onSignIn: () async {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          return const AuthCredential(
            provider: AuthProviderType.guest,
            userId: 'guest-demo-001',
            displayName: 'Guest User',
          );
        },
      ),
      emailAdapter: CallbackEmailAuthAdapter(
        // 示例里使用 mock email；生产环境建议替换成后端邮箱接口。
        onRequestCode: (request) async {
          await Future<void>.delayed(const Duration(milliseconds: 350));
          _appendLog('mock backend sent code to ${request.email}');
        },
        onSignIn: (request) async {
          await Future<void>.delayed(const Duration(milliseconds: 400));
          return AuthCredential(
            provider: AuthProviderType.email,
            userId: 'email-demo-001',
            email: request.email,
            displayName: 'Email User',
            rawData: <String, dynamic>{'inputCode': request.code},
          );
        },
      ),
    );

    // 统一监听插件事件，用于全局观测。
    _client.events.listen((event) {
      final provider = event.provider?.name ?? 'all';
      _appendLog('event=${event.type.name}, provider=$provider');
      if (event.error != null) {
        _appendLog('error=${event.error}');
      }
      if (event.credential != null) {
        _appendLog(
          'credential userId=${event.credential?.userId} email=${event.credential?.email}',
        );
      }
    });
  }

  void _appendLog(String message) {
    setState(() {
      _logs.insert(0, '${DateTime.now().toIso8601String()}  $message');
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _client.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    // 统一捕获异常，避免页面报错中断。
    try {
      await action();
    } catch (error) {
      _appendLog('caught error: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auth Identity Example')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton(
                    onPressed: () => _run(() async {
                      await _client.signInWithGoogle();
                    }),
                    child: const Text('Google'),
                  ),
                  FilledButton(
                    onPressed: () => _run(() async {
                      await _client.signInWithApple();
                    }),
                    child: const Text('Apple'),
                  ),
                  FilledButton(
                    onPressed: () => _run(() async {
                      await _client.signInAsGuest();
                    }),
                    child: const Text('Guest'),
                  ),
                  FilledButton.tonal(
                    onPressed: () => _run(() async {
                      await _client.signOut();
                    }),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Email',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _codeController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Code',
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  OutlinedButton(
                    onPressed: () => _run(() async {
                      await _client.requestEmailVerificationCode(
                        EmailCodeRequest(email: _emailController.text.trim()),
                      );
                    }),
                    child: const Text('Request Email Code'),
                  ),
                  OutlinedButton(
                    onPressed: () => _run(() async {
                      await _client.signInWithEmail(
                        EmailSignInRequest(
                          email: _emailController.text.trim(),
                          code: _codeController.text.trim(),
                        ),
                      );
                    }),
                    child: const Text('Sign in with Email'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Logs'),
              const SizedBox(height: 4),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: ListView.builder(
                    itemCount: _logs.length,
                    itemBuilder: (context, index) {
                      return Text(
                        _logs[index],
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
