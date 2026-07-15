import '/common_constants/api_keys.dart';

class SignInRequest {
  final String username;
  final String password;

  SignInRequest({
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toMap() {
    return {
      ApiKeys.username: username,
      ApiKeys.password: password,
    };
  }
}
