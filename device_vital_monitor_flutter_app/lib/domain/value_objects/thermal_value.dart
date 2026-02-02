import 'package:equatable/equatable.dart';
import '../../core/errors/exceptions.dart';

/// Value object representing thermal state of a device
/// Valid range: 0-3 (nominal, fair, serious, critical)
class ThermalValue extends Equatable {
  static const int minValue = 0;
  static const int maxValue = 3;

  final int _value;

  const ThermalValue._(this._value);

  /// Creates a ThermalValue with validation
  factory ThermalValue(int value) {
    if (value < minValue || value > maxValue) {
      throw ValidationException(
        message:
            'Thermal value must be between $minValue and $maxValue, got $value',
      );
    }
    return ThermalValue._(value);
  }

  /// Creates a ThermalValue representing nominal state (0)
  factory ThermalValue.nominal() => const ThermalValue._(0);

  /// Creates a ThermalValue representing fair state (1)
  factory ThermalValue.fair() => const ThermalValue._(1);

  /// Creates a ThermalValue representing serious state (2)
  factory ThermalValue.serious() => const ThermalValue._(2);

  /// Creates a ThermalValue representing critical state (3)
  factory ThermalValue.critical() => const ThermalValue._(3);

  /// Safe access to the raw value
  int get value => _value;

  /// Check if thermal state is nominal
  bool get isNominal => _value == 0;

  /// Check if thermal state is fair
  bool get isFair => _value == 1;

  /// Check if thermal state is serious
  bool get isSerious => _value == 2;

  /// Check if thermal state is critical
  bool get isCritical => _value == 3;

  /// Check if thermal state is normal (nominal or fair)
  bool get isNormal => _value <= 1;

  /// Get severity level as string
  String get severityLevel {
    switch (_value) {
      case 0:
        return 'Nominal';
      case 1:
        return 'Fair';
      case 2:
        return 'Serious';
      case 3:
        return 'Critical';
      default:
        return 'Unknown';
    }
  }

  @override
  List<Object?> get props => [_value];

  @override
  String toString() => 'ThermalValue($_value)';
}
