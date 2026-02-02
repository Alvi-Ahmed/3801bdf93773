import '../../domain/entities/vital.dart';
import '../../domain/value_objects/battery_level.dart';
import '../../domain/value_objects/memory_usage.dart';
import '../../domain/value_objects/thermal_value.dart';

/// Model class for Vital with JSON serialization
class VitalModel extends Vital {
  const VitalModel({
    required super.deviceId,
    required super.timestamp,
    required super.thermalValue,
    required super.batteryLevel,
    required super.memoryUsage,
  });

  /// Create VitalModel from JSON
  factory VitalModel.fromJson(Map<String, dynamic> json) {
    return VitalModel(
      deviceId: json['device_id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      thermalValue: ThermalValue(json['thermal_value'] as int),
      batteryLevel: BatteryLevel(json['battery_level'] as int),
      memoryUsage: MemoryUsage(json['memory_usage'] as int),
    );
  }

  /// Convert VitalModel to JSON (using snake_case for API compatibility)
  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'timestamp': timestamp.toIso8601String(),
      'thermal_value': thermalValue.value,
      'battery_level': batteryLevel.value,
      'memory_usage': memoryUsage.value,
    };
  }

  /// Create VitalModel from Vital entity
  factory VitalModel.fromEntity(Vital vital) {
    return VitalModel(
      deviceId: vital.deviceId,
      timestamp: vital.timestamp,
      thermalValue: vital.thermalValue,
      batteryLevel: vital.batteryLevel,
      memoryUsage: vital.memoryUsage,
    );
  }
}
