import 'dart:convert';

class AuthUser {
  AuthUser({this.id, this.name, this.email, this.role});

  final String? id;
  final String? name;
  final String? email;
  final String? role;

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'email': email, 'role': role};

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] ?? json['_id'] ?? json['userId'])?.toString(),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      role: json['role']?.toString().toLowerCase(),
    );
  }
}

class LoginResponse {
  LoginResponse({required this.accessToken, required this.user});

  final String accessToken;
  final AuthUser user;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final token = json['access_token']?.toString();
    if (token == null || token.isEmpty) {
      throw const FormatException('access_token not found in response');
    }
    return LoginResponse(
      accessToken: token,
      user: AuthUser.fromJson(_decodeJwtPayload(token)),
    );
  }

  static Map<String, dynamic> _decodeJwtPayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return {};
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }
}
