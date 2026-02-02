import '../entities/vital.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/either.dart';

/// Repository interface for retrieving current device vitals from native platform
abstract class DeviceVitalRepository {
  /// Get current device vitals from the native platform
  Future<Either<Failure, Vital>> getCurrentVitals();

  /// Stream of real-time vital updates from the native platform
  Stream<Either<Failure, Vital>> watchVitals();
}

/// Repository interface for logging device vitals to backend
abstract class VitalLoggingRepository {
  /// Log a single vital measurement to the backend
  Future<Either<Failure, void>> logVital(Vital vital);
  
  /// Log vitals with explicit parameters (for background tasks)
  Future<Either<Failure, void>> logVitals({
    required String deviceId,
    required int thermalValue,
    required int batteryLevel,
    required int memoryUsage,
  });
}

/// Repository interface for fetching historical vitals
abstract class VitalHistoryRepository {
  /// Get vitals within a date range
  Future<Either<Failure, List<Vital>>> getVitalsInRange();
}

/// Repository interface for fetching analytics data
abstract class VitalAnalyticsRepository {
  /// Get comprehensive analytics summary
  Future<Either<Failure, VitalAnalyticsSummary>> getAnalyticsSummary({
    required DateTime startDate,
    required DateTime endDate,
  });
}

/// Analytics data for thermal state
class ThermalAnalytics {
  final double averageValue;
  final int maxValue;
  final int minValue;
  final Map<int, int> distribution; // Map of thermal value to count
  final int totalReadings;
  final double criticalPercentage;

  const ThermalAnalytics({
    required this.averageValue,
    required this.maxValue,
    required this.minValue,
    required this.distribution,
    required this.totalReadings,
    required this.criticalPercentage,
  });
}

/// Analytics data for battery level
class BatteryAnalytics {
  final double averageLevel;
  final int chargingCycles;
  final Duration timeInCritical;
  final Duration timeInLow;

  const BatteryAnalytics({
    required this.averageLevel,
    required this.chargingCycles,
    required this.timeInCritical,
    required this.timeInLow,
  });
}

/// Analytics data for memory usage
class MemoryAnalytics {
  final double averageUsage;
  final int memorySpikes;
  final Duration timeInCritical;
  final Duration timeInHigh;

  const MemoryAnalytics({
    required this.averageUsage,
    required this.memorySpikes,
    required this.timeInCritical,
    required this.timeInHigh,
  });
}

/// Comprehensive analytics summary
class VitalAnalyticsSummary {
  final ThermalAnalytics thermalAnalytics;
  final BatteryAnalytics batteryAnalytics;
  final MemoryAnalytics memoryAnalytics;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDataPoints;
  final double overallHealthScore;

  const VitalAnalyticsSummary({
    required this.thermalAnalytics,
    required this.batteryAnalytics,
    required this.memoryAnalytics,
    required this.startDate,
    required this.endDate,
    required this.totalDataPoints,
    required this.overallHealthScore,
  });
}
