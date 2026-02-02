import '../entities/vital.dart';
import '../value_objects/battery_level.dart';
import '../value_objects/memory_usage.dart';
import '../value_objects/thermal_value.dart';

/// Domain service for device vital validation and analysis
class VitalValidationService {
  /// Check if thermal value is within safe range
  bool isThermalNormal(ThermalValue thermalValue) {
    return thermalValue.isNormal;
  }

  /// Check if battery level is healthy
  bool isBatteryHealthy(BatteryLevel batteryLevel) {
    return batteryLevel.isHealthy;
  }

  /// Check if memory usage is acceptable
  bool isMemoryHealthy(MemoryUsage memoryUsage) {
    return memoryUsage.isHealthy;
  }

  /// Validate if all vitals are within normal range
  bool areVitalsNormal(Vital vital) {
    return isThermalNormal(vital.thermalValue) &&
        isBatteryHealthy(vital.batteryLevel) &&
        isMemoryHealthy(vital.memoryUsage);
  }

  /// Get severity level for thermal state
  ThermalSeverity getThermalSeverity(ThermalValue thermalValue) {
    if (thermalValue.isNominal) return ThermalSeverity.nominal;
    if (thermalValue.isFair) return ThermalSeverity.fair;
    if (thermalValue.isSerious) return ThermalSeverity.serious;
    return ThermalSeverity.critical;
  }

  /// Get severity level for battery
  BatterySeverity getBatterySeverity(BatteryLevel batteryLevel) {
    if (batteryLevel.value >= 80) return BatterySeverity.good;
    if (batteryLevel.isNormal) return BatterySeverity.normal;
    if (batteryLevel.isLow) return BatterySeverity.low;
    return BatterySeverity.critical;
  }

  /// Get severity level for memory usage
  MemorySeverity getMemorySeverity(MemoryUsage memoryUsage) {
    if (memoryUsage.isNormal) return MemorySeverity.normal;
    if (memoryUsage.isModerate) return MemorySeverity.moderate;
    if (memoryUsage.isHigh) return MemorySeverity.high;
    return MemorySeverity.critical;
  }
}

/// Enum representing thermal severity levels
enum ThermalSeverity {
  nominal,
  fair,
  serious,
  critical,
}

/// Enum representing battery severity levels
enum BatterySeverity {
  good,
  normal,
  low,
  critical,
}

/// Enum representing memory usage severity levels
enum MemorySeverity {
  normal,
  moderate,
  high,
  critical,
}
