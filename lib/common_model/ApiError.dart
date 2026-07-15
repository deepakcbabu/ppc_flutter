// ignore_for_file: file_names

class ApiError implements Exception {
  final String error;
  final String code;

  final String details;

  ApiError({
    required this.error,
    required this.code,
    required this.details,
  });

  @override
  String toString() {
    return 'ApiError{message: $error, code: $code, details: $details}';
  }
}
