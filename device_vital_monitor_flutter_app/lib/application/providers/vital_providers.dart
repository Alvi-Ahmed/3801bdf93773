import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/dependency_injection.dart';
import '../services/device_vital_service.dart';
import '../services/vital_logging_service.dart';
import '../services/vital_history_service.dart';
import '../services/vital_analytics_service.dart';

/// Provider for DeviceVitalService
final deviceVitalServiceProvider = Provider<DeviceVitalService>((ref) {
  return DeviceVitalService(ref.watch(deviceVitalRepositoryProvider));
});

/// Provider for VitalLoggingService
/// 
/// Manages backend logging operations.
/// Dependencies: VitalLoggingRepository, DeviceVitalRepository
final vitalLoggingServiceProvider = Provider<VitalLoggingService>((ref) {
  return VitalLoggingService(
    ref.watch(vitalLoggingRepositoryProvider),
    ref.watch(deviceVitalRepositoryProvider),
  );
});

/// Provider for VitalHistoryService
final vitalHistoryServiceProvider = Provider<VitalHistoryService>((ref) {
  return VitalHistoryService(ref.watch(vitalHistoryRepositoryProvider));
});

/// Provider for VitalAnalyticsService
final vitalAnalyticsServiceProvider = Provider<VitalAnalyticsService>((ref) {
  return VitalAnalyticsService(ref.watch(vitalAnalyticsRepositoryProvider));
});

/// Stream provider for real-time vital updates that auto-updates every 5 seconds
final vitalsStreamProvider = StreamProvider((ref) {
  final service = ref.watch(deviceVitalServiceProvider);
  
  return service.watchVitals().map((result) {
    return result.fold(
      (failure) => throw Exception(failure.message),
      (vital) => vital,
    );
  });
});

/// Provider for vitals in date range
final vitalsInRangeProvider = FutureProvider(
  (ref) async {
    final service = ref.watch(vitalHistoryServiceProvider);
    final result = await service.getVitalsInRange();
    
    return result.fold(
      (failure) => throw Exception(failure.message),
      (vitals) => vitals,
    );
  },
);

/// Provider for analytics summary
final analyticsSummaryProvider = FutureProvider.family(
  (ref, ({DateTime startDate, DateTime endDate}) params) async {
    final service = ref.watch(vitalAnalyticsServiceProvider);
    final result = await service.getAnalyticsSummary(
      startDate: params.startDate,
      endDate: params.endDate,
    );
    
    return result.fold(
      (failure) => throw Exception(failure.message),
      (summary) => summary,
    );
  },
);


