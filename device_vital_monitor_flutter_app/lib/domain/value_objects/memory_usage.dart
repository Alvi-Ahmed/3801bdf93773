import 'package:equatable/equatable.dart';
import '../../core/errors/exceptions.dart';

/// Value object representing memory usage as a percentage
/// Valid range: 0-100
class MemoryUsage extends Equatable {
  static const int minValue = 0;
  static const int maxValue = 100;

  final int _value;

  const MemoryUsage._(this._value);

  /// Creates a MemoryUsage with validation
  factory MemoryUsage(int value) {
    if (value < minValue || value > maxValue) {
      throw ValidationException(
        message:
            'Memory usage must be between $minValue and $maxValue, got $value',
      );
    }
    return MemoryUsage._(value);
  }

  /// Creates a MemoryUsage representing full utilization (100%)
  factory MemoryUsage.full() => const MemoryUsage._(100);

  /// Creates a MemoryUsage representing no utilization (0%)
  factory MemoryUsage.empty() => const MemoryUsage._(0);

  /// Safe access to the raw value
  int get value => _value;

  /// Check if memory usage is critical (above 90%)
  bool get isCritical => _value > 90;

  /// Check if memory usage is high (above 75%)
  bool get isHigh => _value > 75;

  /// Check if memory usage is moderate (50-75%)
  bool get isModerate => _value >= 50 && _value <= 75;

  /// Check if memory usage is normal (below 50%)
  bool get isNormal => _value < 50;

  /// Check if memory usage is healthy (below 75%)
  bool get isHealthy => _value <= 75;

  /// Get memory status as string
  String get status {
    if (_value > 90) return 'Critical';
    if (_value > 75) return 'High';
    if (_value >= 50) return 'Moderate';
    return 'Normal';
  }

  /// Get memory usage as percentage string
  String get asPercentage => '$_value%';

  @override
  List<Object?> get props => [_value];

  @override
  String toString() => 'MemoryUsage($_value%)';
}
