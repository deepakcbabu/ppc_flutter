// ignore_for_file: avoid_print, no_leading_underscores_for_local_identifiers, prefer_interpolation_to_compose_strings

import 'dart:convert';
import 'dart:developer';
import 'package:suja_flutter/common_config/app_setting_stage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:suja_flutter/common_network/signIn_handler.dart';
import '/common_config/app_setting_dev.dart';
import '/common_config/app_setting_prod.dart';
import '/common_config/app_setting_uat.dart';
import '/common_constants/commonstring.dart';
import '/common_constants/constants.dart';
import '/common_network/tokenapi_service.dart';
import '../common_model/ApiError.dart';
import '../utils/shared_prefs.dart';

enum AppMode { dev, prod, stage, uat }

class ApiService {
  final appSettingsDev = AppSettingDev();
  final appSettingsUat = AppSettingUat();
  final appSettingsProd = AppSettingProd();
  final appSettingsStage = AppSettingStage();
  final username = SharedPrefs.username;
  DateTime? datenow = DateTime.now();
  dynamic appSettings;

  ApiService() {
    AppMode appMode = AppMode.uat;
    switch (appMode) {
      case AppMode.dev:
        appSettings = appSettingsDev;
        break;
      case AppMode.uat:
        appSettings = appSettingsUat;
        break;
      case AppMode.prod:
        appSettings = appSettingsProd;
        break;
      case AppMode.stage:
        appSettings = appSettingsStage;
        break;
    }
  }

  /// This will return a time difference between the expiry time and the current time in minutes.
  ///
  Future<int> _timeDifferenceInMinutes() async {
    // Converting epoch to DateTime format.
    final DateTime expiryTime = DateTime.fromMillisecondsSinceEpoch(
        await SharedPrefs.getTokenExpiryTime());
    return expiryTime.difference(DateTime.now()).inMinutes;
  }
  // Due to JWT - changing this method and move this code to new method, so that no need to change in all places.

  Future<Map<String, dynamic>> get({
    required String apiEndpoint,
    required String tx,
    required Map<String, dynamic> mandParams,
    Map<String, dynamic>? addParams,
  }) async {
    bool isSignInRequest = tx == TxnID.login;
    int timeDifference = await _timeDifferenceInMinutes();
    bool _checkRefreshCondition(int difference) {
      return !isSignInRequest && timeDifference <= difference;
    }

    Future<Map<String, dynamic>> requestObject = sendRequest(
      apiEndpoint: apiEndpoint,
      tx: tx,
      mandParams: mandParams,
      addParams: addParams,
    );
    // If token is expired, calling signin API to generate new token.
    // If token is about to expired, refreshing the token using refresh token API.
    // To minimize the maximum hit to the database handling in two different ways.
    // (signin request hits the table, where flutter build appbundle --analyze-size --target-platform=android-arm64refresh token is only handled by spring boot).
    if (_checkRefreshCondition(0)) {
      await signInHandler();
      return requestObject;
    } else if (_checkRefreshCondition(5)) {
      handleRefreshToken(
        {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'token': await SharedPrefs.getToken(),
          'applicationId': '${appSettings.applicationId}',
        },
        {},
      );
      return requestObject;
    } else {
      return requestObject;
    }
  }

  Future<Map<String, dynamic>> sendRequest({
    required String apiEndpoint,
    required String tx,
    required Map<String, dynamic> mandParams,
    Map<String, dynamic>? addParams,
  }) async {
    // final prefs = await SharedPreferences.getInstance();
    String? username = SharedPrefs.username;
    log('$username+datausernames');
    final Map<String, dynamic> requestBody = {
      "ApiRequest": {
        "ApiContext": {
          ApiKeys.application: "CREST",
          ApiKeys.applicationId: "123456789",
          ApiKeys.txnId: tx,
          // ApiKeys.tenantId: "suja-uat",
         // ApiKeys.tenantId: "xmplar",
          ApiKeys.tenantId: "sujauat",
          ApiKeys.txprotocol: "SYNC",
          ApiKeys.username: username.toString(),
          ApiKeys.securityKey: "XYZMSJCH7675BFHFG",
          ApiKeys.version: "1.0",
          ApiKeys.createdOn: DateFormat("yyyy-MM-dd hh:mm:ss").format(datenow!),
          ApiKeys.correlationId: "ABCD-12345"
        },
        "ApiMandatoryParams": mandParams,
        "ApiAdditionalParams": addParams,
      },
    };
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'token': await SharedPrefs.getToken(),
      'applicationId': '${appSettings.applicationId}',
    };
    final uri = Uri(
    //  port: appSettings.port,
      host: appSettings.host,
      path: apiEndpoint,
      scheme: appSettings.scheme,
    );
    http.Response resp;
    try {
      resp = await http.post(
        uri,
        headers: headers,
        body: json.encode(requestBody),
      );
    } catch (e) {
      throw ApiError(
          error: "Something went wrong.",
          code: "",
          details: "Unable to Communicate");
    }
    final decodedJson = json.decode(resp.body) as Map<String, dynamic>;
    log(decodedJson.toString());
    final apiResponse = decodedJson['ApiResponse'] as Map<String, dynamic>;
    final apiResponseContext =
        apiResponse['ApiResponseContext'] as Map<String, dynamic>;
    if (apiResponseContext['status'] == 'error') {
      String? code;
      try {
        code = apiResponse['ApiErrors']['code'];
      } catch (_) {
        code = null;
      }
      if (code != null) {
        final apiError = apiResponse['ApiErrors'] as Map<String, dynamic>;
        throw ApiError(
          error: apiError['shortmsg'].isEmpty
              ? CommonString.unknownErrorMsg
              : apiError['shortmsg'],
          code: apiError['code'].toString(),
          details: apiError['detailmsg'] ?? '',
        );
      }
      final apiError = apiResponse['ApiErrors'][0] as Map<String, dynamic>;
      throw ApiError(
        error: apiError['shortmsg'].isEmpty
            ? CommonString.unknownErrorMsg
            : apiError['shortmsg'],
        code: apiError['code'].toString(),
        details: apiError['detailmsg'] ?? '',
      );
    } else if (apiResponseContext['status'] == 'success') {
      return apiResponse['ApiResponseData'] as Map<String, dynamic>;
    }
    return {};
  }

  handleRefreshToken(final Map<String, String> headerMap,
      final Map<String, dynamic> requestBody) async {
    final String requestURL = Endpoints.refreshToken;
    final uri = Uri(
    //   port: appSettings.port,
      host: appSettings.host,
      path: requestURL,
      scheme: appSettings.scheme,
    );
    final TokenApiService apiResponseHandler = TokenApiService();
    final serverResponse = await http.post(uri,
        headers: headerMap, body: json.encode(requestBody));
    try {
      Map<String, dynamic> reponseMap =
          apiResponseHandler.handleResponse(serverResponse);
      if (reponseMap.isNotEmpty) {
        final String token = reponseMap[ApiKeys.token];
        DateTime tokenExpiryDate = DateTime.now();
        String tokenExpiryString = reponseMap[ApiKeys.expiry];
        if (tokenExpiryString.isNotEmpty) {
          tokenExpiryDate = DateTime.parse(tokenExpiryString);
        }
        SharedPrefs.setToken(token);
        SharedPrefs.setTokenExpiryTime(tokenExpiryDate.millisecondsSinceEpoch);
      }
    } catch (e) {
      throw ApiError(
          error: CommonString.unknownErrorMsg, code: "", details: e.toString());
    }
  }
}
