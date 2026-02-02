import 'package:equatable/equatable.dart';

/// Base sealed class for all failures in the application
/// Use pattern matching to handle different failure types
sealed class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}



/// Failure when platform-specific features are unavailable
final class PlatformUnavailable extends Failure {
  final String feature;
  final String platform;

  const PlatformUnavailable({
    required this.feature,
    required this.platform,
    String? message,
  }) : super(
          message: message ?? 
              'Feature "$feature" is not available on $platform platform',
        );

  @override
  List<Object?> get props => [feature, platform, message, code];
}

/// Failure related to network connectivity or communication
final class NetworkFailure extends Failure {
  final NetworkFailureType type;

  NetworkFailure({
    required this.type,
    String? message,
    super.code,
  }) : super(
          message: message ?? type.defaultMessage,
        );

  NetworkFailure.noConnection()
      : this(
          type: NetworkFailureType.noConnection,
          message: 'No internet connection available',
        );

  NetworkFailure.timeout()
      : this(
          type: NetworkFailureType.timeout,
          message: 'Network request timed out',
        );

  NetworkFailure.serverError({int? code})
      : this(
          type: NetworkFailureType.serverError,
          message: 'Server error occurred',
          code: code,
        );

  NetworkFailure.unknown({String? message})
      : this(
          type: NetworkFailureType.unknown,
          message: message ?? 'Unknown network error',
        );

  @override
  List<Object?> get props => [type, message, code];
}

/// Types of network failures
enum NetworkFailureType {
  noConnection('No internet connection'),
  timeout('Request timed out'),
  serverError('Server error'),
  unknown('Unknown network error');

  final String defaultMessage;
  const NetworkFailureType(this.defaultMessage);
}

// ============================================================================
// Infrastructure-Level Failures
// ============================================================================

/// Server-related failures (HTTP errors, API failures)
final class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    super.code,
  });
}

/// Cache-related failures (local storage errors)
final class CacheFailure extends Failure {
  const CacheFailure({
    required super.message,
    super.code,
  });
}

/// Platform channel failures (for MethodChannel communication)
final class PlatformChannelFailure extends Failure {
  const PlatformChannelFailure({
    required super.message,
    super.code,
  });
}

/// General validation failures
final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.code,
  });
}

// ============================================================================
// Failure Extensions for Pattern Matching
// ============================================================================

extension FailureExtensions on Failure {
  /// Check if this is a domain-level failure
  bool get isDomainFailure => 
      this is PlatformUnavailable;

  /// Check if this is a network-related failure
  bool get isNetworkFailure => this is NetworkFailure;

  /// Check if this is an infrastructure failure
  bool get isInfrastructureFailure =>
      this is ServerFailure || 
      this is CacheFailure || 
      this is PlatformChannelFailure;

  /// Get user-friendly error message
  String get userMessage {
    return switch (this) {
      
      PlatformUnavailable() => 'This feature is not available on your device.',
      NetworkFailure(type: NetworkFailureType.noConnection) => 
          'No internet connection. Please check your network.',
      NetworkFailure(type: NetworkFailureType.timeout) => 
          'Request took too long. Please try again.',
      NetworkFailure() => 'Network error occurred. Please try again.',
      ServerFailure() => 'Server error. Please try again later.',
      PlatformChannelFailure() => 'Device feature unavailable.',
      _ => 'An error occurred. Please try again.',
    };
  }
}
