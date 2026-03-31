class EmailCodeRequest {
  const EmailCodeRequest({
    required this.email,
    this.extra = const <String, dynamic>{},
  });

  final String email;
  final Map<String, dynamic> extra;
}

class EmailSignInRequest {
  EmailSignInRequest({
    required this.email,
    this.code,
    this.password,
    this.extra = const <String, dynamic>{},
  }) : assert(
         (code != null && code != '') || (password != null && password != ''),
         'Either code or password must be provided.',
       );

  final String email;
  final String? code;
  final String? password;
  final Map<String, dynamic> extra;
}
