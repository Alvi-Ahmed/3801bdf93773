import '../../domain/repositories/vital_repository.dart';

/// Infrastructure model for MemoryAnalytics
class MemoryAnalyticsModel {
  final double averageUsage;
  final int memorySpikes;
  final int timeInCriticalSeconds;
  final int timeInHighSeconds;

  const MemoryAnalyticsModel({
    required this.averageUsage,
    required this.memorySpikes,
    required this.timeInCriticalSeconds,
    required this.timeInHighSeconds,
  });

  factory MemoryAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return MemoryAnalyticsModel(
      averageUsage: (json['average_usage'] as num).toDouble(),
      memorySpikes: json['memory_spikes'] as int,
      timeInCriticalSeconds: json['time_in_critical_seconds'] as int,
      timeInHighSeconds: json['time_in_high_seconds'] as int,
    );
  }

  MemoryAnalytics toDomain() {
    return MemoryAnalytics(
      averageUsage: averageUsage,
      memorySpikes: memorySpikes,
      timeInCritical: Duration(seconds: timeInCriticalSeconds),
      timeInHigh: Duration(seconds: timeInHighSeconds),
    );
  }
}
