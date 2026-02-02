import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/errors/exceptions.dart';

/// Base class for all remote data sources providing common HTTP response handling
abstract class BaseRemoteDataSource {
  /// Handle HTTP response and throw appropriate exceptions for error status codes
  void handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    String errorMessage;
    try {
      final errorData = jsonDecode(response.body) as Map<String, dynamic>;
      errorMessage = errorData['message'] as String? ??
          errorData['error'] as String? ??
          'Unknown error';
    } catch (_) {
      errorMessage = response.body;
    }

    switch (response.statusCode) {
      case 400:
        throw ValidationException(
          message: 'Invalid request: $errorMessage',
          code: response.statusCode,
        );
      case 401:
        throw ServerException(
          message: 'Unauthorized: $errorMessage',
          code: response.statusCode,
        );
      case 403:
        throw ServerException(
          message: 'Forbidden: $errorMessage',
          code: response.statusCode,
        );
      case 404:
        throw ServerException(
          message: 'Not found: $errorMessage',
          code: response.statusCode,
        );
      case 500:
      case 502:
      case 503:
        throw ServerException(
          message: 'Server error: $errorMessage',
          code: response.statusCode,
        );
      default:
        throw ServerException(
          message: 'HTTP ${response.statusCode}: $errorMessage',
          code: response.statusCode,
        );
    }
  }
}
