import 'package:equatable/equatable.dart';
import '../value_objects/battery_level.dart';
import '../value_objects/memory_usage.dart';
import '../value_objects/thermal_value.dart';

/// Entity representing a device vital measurement
class Vital extends Equatable {
  final String deviceId;
  final DateTime timestamp;
  final ThermalValue thermalValue;
  final BatteryLevel batteryLevel;
  final MemoryUsage memoryUsage;

  const Vital({
    required this.deviceId,
    required this.timestamp,
    required this.thermalValue,
    required this.batteryLevel,
    required this.memoryUsage,
  });

  @override
  List<Object?> get props => [deviceId, timestamp, thermalValue, batteryLevel, memoryUsage];
}
