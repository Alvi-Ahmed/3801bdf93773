import 'package:equatable/equatable.dart';
import '../../core/errors/exceptions.dart';

/// Value object representing battery level as a percentage
/// Valid range: 0-100
class BatteryLevel extends Equatable {
  static const int minValue = 0;
  static const int maxValue = 100;

  final int _value;

  const BatteryLevel._(this._value);

  /// Creates a BatteryLevel with validation
  factory BatteryLevel(int value) {
    if (value < minValue || value > maxValue) {
      throw ValidationException(
        message:
            'Battery level must be between $minValue and $maxValue, got $value',
      );
    }
    return BatteryLevel._(value);
  }

  /// Creates a BatteryLevel representing full charge (100%)
  factory BatteryLevel.full() => const BatteryLevel._(100);

  /// Creates a BatteryLevel representing empty (0%)
  factory BatteryLevel.empty() => const BatteryLevel._(0);

  /// Safe access to the raw value
  int get value => _value;

  /// Check if battery is critically low (below 10%)
  bool get isCritical => _value < 10;

  /// Check if battery is low (below 20%)
  bool get isLow => _value < 20;

  /// Check if battery is normal (20-50%)
  bool get isNormal => _value >= 20 && _value < 50;

  /// Check if battery is good (50% or above)
  bool get isGood => _value >= 50;

  /// Check if battery is healthy (above 20%)
  bool get isHealthy => _value >= 20;

  /// Get battery status as string
  String get status {
    if (_value >= 50) return 'Good';
    if (_value >= 20) return 'Normal';
    if (_value >= 10) return 'Low';
    return 'Critical';
  }

  /// Get battery level as percentage string
  String get asPercentage => '$_value%';

  @override
  List<Object?> get props => [_value];

  @override
  String toString() => 'BatteryLevel($_value%)';
}
