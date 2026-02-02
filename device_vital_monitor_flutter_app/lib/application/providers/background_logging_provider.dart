import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/background_logging_service.dart';
import './vital_providers.dart';

/// Provider for background logging service
final backgroundLoggingServiceProvider = Provider<BackgroundLoggingService>((ref) {
  final loggingService = ref.watch(vitalLoggingServiceProvider);
  return BackgroundLoggingService(loggingService);
});

/// State provider to track if background logging is enabled
final backgroundLoggingEnabledProvider = StateProvider<bool>((ref) => true);
