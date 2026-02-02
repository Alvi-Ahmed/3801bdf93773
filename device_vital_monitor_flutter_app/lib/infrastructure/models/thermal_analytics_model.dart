import '../../domain/repositories/vital_repository.dart';

/// Infrastructure model for ThermalAnalytics
class ThermalAnalyticsModel {
  final double averageValue;
  final int maxValue;
  final int minValue;
  final Map<String, dynamic> distribution;
  final int totalReadings;
  final double criticalPercentage;

  const ThermalAnalyticsModel({
    required this.averageValue,
    required this.maxValue,
    required this.minValue,
    required this.distribution,
    required this.totalReadings,
    required this.criticalPercentage,
  });

  factory ThermalAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return ThermalAnalyticsModel(
      averageValue: (json['average_value'] as num).toDouble(),
      maxValue: json['max_value'] as int,
      minValue: json['min_value'] as int,
      distribution: json['distribution'] as Map<String, dynamic>,
      totalReadings: json['total_readings'] as int,
      criticalPercentage: (json['critical_percentage'] as num).toDouble(),
    );
  }

  ThermalAnalytics toDomain() {
    // Convert string keys to int keys for domain entity
    final distributionMap = <int, int>{};
    distribution.forEach((key, value) {
      distributionMap[int.parse(key)] = value as int;
    });

    return ThermalAnalytics(
      averageValue: averageValue,
      maxValue: maxValue,
      minValue: minValue,
      distribution: distributionMap,
      totalReadings: totalReadings,
      criticalPercentage: criticalPercentage,
    );
  }
}
