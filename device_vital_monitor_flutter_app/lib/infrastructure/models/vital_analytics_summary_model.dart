import '../../domain/repositories/vital_repository.dart';
import 'battery_analytics_model.dart';
import 'memory_analytics_model.dart';
import 'thermal_analytics_model.dart';

/// Infrastructure model for VitalAnalyticsSummary
class VitalAnalyticsSummaryModel {
  final ThermalAnalyticsModel thermalAnalytics;
  final BatteryAnalyticsModel batteryAnalytics;
  final MemoryAnalyticsModel memoryAnalytics;
  final String startDate;
  final String endDate;
  final int totalDataPoints;
  final double overallHealthScore;

  const VitalAnalyticsSummaryModel({
    required this.thermalAnalytics,
    required this.batteryAnalytics,
    required this.memoryAnalytics,
    required this.startDate,
    required this.endDate,
    required this.totalDataPoints,
    required this.overallHealthScore,
  });

  factory VitalAnalyticsSummaryModel.fromJson(Map<String, dynamic> json) {
    return VitalAnalyticsSummaryModel(
      thermalAnalytics: ThermalAnalyticsModel.fromJson(
        json['thermal_analytics'] as Map<String, dynamic>,
      ),
      batteryAnalytics: BatteryAnalyticsModel.fromJson(
        json['battery_analytics'] as Map<String, dynamic>,
      ),
      memoryAnalytics: MemoryAnalyticsModel.fromJson(
        json['memory_analytics'] as Map<String, dynamic>,
      ),
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
      totalDataPoints: json['total_data_points'] as int,
      overallHealthScore: (json['overall_health_score'] as num).toDouble(),
    );
  }

  VitalAnalyticsSummary toDomain() {
    return VitalAnalyticsSummary(
      thermalAnalytics: thermalAnalytics.toDomain(),
      batteryAnalytics: batteryAnalytics.toDomain(),
      memoryAnalytics: memoryAnalytics.toDomain(),
      startDate: DateTime.parse(startDate),
      endDate: DateTime.parse(endDate),
      totalDataPoints: totalDataPoints,
      overallHealthScore: overallHealthScore,
    );
  }
}
