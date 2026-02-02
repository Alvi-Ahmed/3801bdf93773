import '../../domain/repositories/vital_repository.dart';

/// Infrastructure model for BatteryAnalytics
class BatteryAnalyticsModel {
  final double averageLevel;
  final int chargingCycles;
  final int timeInCriticalSeconds;
  final int timeInLowSeconds;

  const BatteryAnalyticsModel({
    required this.averageLevel,
    required this.chargingCycles,
    required this.timeInCriticalSeconds,
    required this.timeInLowSeconds,
  });

  factory BatteryAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return BatteryAnalyticsModel(
      averageLevel: (json['average_level'] as num).toDouble(),
      chargingCycles: json['charging_cycles'] as int,
      timeInCriticalSeconds: json['time_in_critical_seconds'] as int,
      timeInLowSeconds: json['time_in_low_seconds'] as int,
    );
  }

  BatteryAnalytics toDomain() {
    return BatteryAnalytics(
      averageLevel: averageLevel,
      chargingCycles: chargingCycles,
      timeInCritical: Duration(seconds: timeInCriticalSeconds),
      timeInLow: Duration(seconds: timeInLowSeconds),
    );
  }
}
