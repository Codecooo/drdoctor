import 'package:dio/dio.dart';

/// Normalized error representation for DrDoctor API and network failures.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;

  factory ApiException.fromDioException(DioException error) {
    final response = error.response;
    if (response == null) {
      return ApiException(
        message: switch (error.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout =>
            'Request timed out. Check your connection and try again.',
          DioExceptionType.connectionError =>
            'Unable to reach the DrDoctor server.',
          DioExceptionType.cancel => 'Request was cancelled.',
          _ => 'Network error occurred. Please try again.',
        },
        isNetworkError: true,
      );
    }

    final statusCode = response.statusCode;
    final data = response.data;
    String message = 'Request failed ($statusCode).';
    final parsedFieldErrors = <String, List<String>>{};

    if (data is Map<String, dynamic>) {
      final rawErrors = data['errors'];
      if (rawErrors is Map) {
        for (final entry in rawErrors.entries) {
          final key = entry.key.toString();
          final value = entry.value;
          if (value is List) {
            parsedFieldErrors[key] = value.map((e) => e.toString()).toList();
          } else if (value != null) {
            parsedFieldErrors[key] = [value.toString()];
          }
        }
      }

      final detail = data['detail']?.toString().trim();
      final title = data['title']?.toString().trim();
      if (detail != null && detail.isNotEmpty) {
        message = detail;
      } else if (parsedFieldErrors.isNotEmpty) {
        message = parsedFieldErrors.values.expand((e) => e).first;
      } else if (title != null && title.isNotEmpty) {
        message = title;
      }
    }

    if (statusCode == 401 && message.startsWith('Request failed')) {
      message = 'Authentication required. Please log in.';
    } else if (statusCode == 403 && message.startsWith('Request failed')) {
      message = 'You do not have permission to perform this action.';
    } else if (statusCode == 404 && message.startsWith('Request failed')) {
      message = 'The requested resource was not found.';
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      fieldErrors: parsedFieldErrors,
    );
  }

  @override
  String toString() => message;
}
