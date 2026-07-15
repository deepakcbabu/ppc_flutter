// ignore_for_file: public_member_api_docs, sort_constructors_first

import '/common_constants/api_keys.dart';

class AuthResponse {
  final String username;
  final String token;
  final String expiry;

  AuthResponse({
    required this.username,
    required this.token,
    required this.expiry,
  });

  factory AuthResponse.fromMap(Map<String, dynamic> map) {
    return AuthResponse(
      username: map[ApiKeys.username] ?? '',
      token: map[ApiKeys.token] ?? '',
      expiry: map[ApiKeys.expiry] ?? '',
    );
  }

  @override
  String toString() {
    return 'AuthResponse(username: $username, expiry: $expiry)';
  }
}
