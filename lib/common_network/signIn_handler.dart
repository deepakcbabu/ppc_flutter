// ignore_for_file: file_names

import '/common_constants/constants.dart';
import '/common_model/ApiError.dart';
import '/common_network/auth/sign_in_request.dart';
import '/view/loginScreen/response_model/login_model.dart';
import '../utils/shared_prefs.dart';
import 'api_service.dart';

signInHandler() async {
  try {
    final mandParams = SignInRequest(
      username: SharedPrefs.username,
      password: SharedPrefs.password,
    ).toMap();

    final response = await ApiService().get(
      apiEndpoint: Endpoints.login,
      tx: TxnID.login,
      mandParams: mandParams,
      addParams: {},
    );
    final signInResponse = LoginResponse.fromJson(response);
    DateTime expiry = DateTime.parse(signInResponse.expiry);
    SharedPrefs.setToken(signInResponse.token);
    SharedPrefs.setTokenExpiryTime(expiry.millisecondsSinceEpoch);
    SharedPrefs.setLoginUsername(signInResponse.username);
  } on ApiError catch (_) {}
}
