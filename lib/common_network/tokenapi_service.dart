import 'dart:convert' show jsonDecode;
import 'package:http/http.dart';
import '/common_constants/commonstring.dart';
import '/common_model/ApiError.dart';

class TokenApiService {
  Map<String, dynamic> handleResponse(Response response) {
    final String jsonString = response.body;
    final jsonDecodedData = jsonDecode(jsonString);
    try {
      if (response.statusCode == 200) {
        final Map<String, dynamic>? apiResponeContext =
            jsonDecodedData['ApiResponse']['ApiResponseContext'];
        if (apiResponeContext != null) {
          if (apiResponeContext['status'].toLowerCase() == "success") {
            final Map<String, dynamic> respData =
                jsonDecodedData['ApiResponse']['ApiResponseData'];
            return respData;
          } else {
            final List<dynamic>? apiErrors =
                jsonDecodedData['ApiResponse']['ApiErrors'];
            if (apiErrors != null) {
              List<String> errors = [];
              for (var error in apiErrors) {
                errors.add(error['detailmsg']);
              }
              throw ApiError(
                  error: CommonString.unknownErrorMsg,
                  code: '500',
                  details: errors.toString());
            } else {
              throw ApiError(
                  error: CommonString.unknownErrorMsg,
                  code: '500',
                  details: 'Internal server error.');
            }
          }
        } else {
          throw ApiError(
              error: CommonString.unknownErrorMsg,
              code: '500',
              details: 'Internal server error.');
        }
      } else if (response.statusCode == 401) {
        throw ApiError(
            error: CommonString.unknownErrorMsg,
            code: '401',
            details: 'Unauthorized.');
      } else if (response.statusCode == 500) {
        throw ApiError(
            error: CommonString.unknownErrorMsg,
            code: '500',
            details: 'Internal server error.');
      }
    } catch (e) {
      throw ApiError(
          error: CommonString.unknownErrorMsg, code: "", details: e.toString());
    }
    return {};
  }
}
