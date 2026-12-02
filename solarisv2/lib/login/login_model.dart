class LoginRequest {
  const LoginRequest({
    required this.companyCode,
    required this.username,
    required this.password,
  });

  final String companyCode;
  final String username;
  final String password;

  Map<String, dynamic> toJson() => {
        'companyCode': companyCode,
        'username': username,
        'password': password,
      };
}

class LoginResponse {
  const LoginResponse({
    required this.token,
    this.userName,
    this.phone,
  });

  final String token;
  final String? userName;
  final String? phone;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : null;

    return LoginResponse(
      token: (json['token'] ?? json['accessToken'] ?? '').toString(),
      userName: user?['name']?.toString() ?? json['name']?.toString(),
      phone: user?['phone']?.toString() ?? json['phone']?.toString(),
    );
  }
}
