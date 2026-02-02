import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' hide PlatformException;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/method_channel_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/value_objects/battery_level.dart';
import '../../domain/value_objects/memory_usage.dart';
import '../../domain/value_objects/thermal_value.dart';
import '../models/vital_model.dart';

import 'package:flutter/services.dart' as flutter_services;

/// Data class for passing raw platform data to isolate
class _RawVitalData {
  final int thermal;
  final int battery;
  final int memory;
  final int timestamp;
  final String deviceId;

  _RawVitalData({
    required this.thermal,
    required this.battery,
    required this.memory,
    required this.timestamp,
    required this.deviceId,
  });
}

/// Top-level function for isolate processing
/// Converts raw platform integers to domain value objects
/// 
/// This runs in a separate isolate to offload validation and object creation
/// from the main thread, preventing UI jank and frame drops.
VitalModel _processVitalDataInIsolate(_RawVitalData rawData) {
  final thermalValue = ThermalValue(rawData.thermal);
  final batteryLevel = BatteryLevel(rawData.battery);
  final memoryUsage = MemoryUsage(rawData.memory);

  return VitalModel(
    deviceId: rawData.deviceId,
    timestamp: DateTime.fromMillisecondsSinceEpoch(rawData.timestamp),
    thermalValue: thermalValue,
    batteryLevel: batteryLevel,
    memoryUsage: memoryUsage,
  );
}

/// Platform data source for device vitals using MethodChannel
/// 
/// Performance optimizations:
/// - Parallel platform calls using Future.wait() to reduce latency
/// - Isolate-based processing using compute() for value object creation
/// - Proper stream lifecycle management to prevent memory leaks
/// - Timer-based polling with automatic cleanup
abstract class VitalPlatformDataSource {
  Future<VitalModel> getDeviceVitals();
  Stream<VitalModel> watchVitals();
}

class VitalPlatformDataSourceImpl implements VitalPlatformDataSource {
  final MethodChannel _channel;
  static String? _cachedDeviceId;
  static const String _deviceIdKey = 'persistent_device_id';

  VitalPlatformDataSourceImpl({MethodChannel? channel})
      : _channel = channel ??
            const MethodChannel(MethodChannelConstants.vitalMonitorChannel);

  /// Get or generate a persistent device ID
  /// Uses SharedPreferences to store the ID across app launches
  Future<String> _getDeviceId() async {
    // Return cached ID if available
    if (_cachedDeviceId != null) {
      return _cachedDeviceId!;
    }

    final prefs = await SharedPreferences.getInstance();
    
    // Try to get existing ID
    String? storedId = prefs.getString(_deviceIdKey);
    
    if (storedId != null) {
      _cachedDeviceId = storedId;
      return storedId;
    }

    // Generate new ID based on platform and timestamp
    final platform = Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : 'unknown');
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newId = '${platform}_device_$timestamp';
    
    // Store for future use
    await prefs.setString(_deviceIdKey, newId);
    _cachedDeviceId = newId;
    
    return newId;
  }

  @override
  Future<VitalModel> getDeviceVitals() async {
    try {
      final thermalFuture = _channel.invokeMethod<int>(
        MethodChannelConstants.getThermalState,
      );
      final batteryFuture = _channel.invokeMethod<int>(
        MethodChannelConstants.getBatteryLevel,
      );
      final memoryFuture = _channel.invokeMethod<int>(
        MethodChannelConstants.getMemoryUsage,
      );

      final results = await Future.wait([
        thermalFuture,
        batteryFuture,
        memoryFuture,
      ]);

      final thermal = results[0];
      final battery = results[1];
      final memory = results[2];

      if (thermal == null || battery == null || memory == null) {
        throw const PlatformChannelException(
          message: 'One or more vital values not available from platform',
        );
      }

      // Get persistent device ID
      final deviceId = await _getDeviceId();

      final rawData = _RawVitalData(
        thermal: thermal,
        battery: battery,
        memory: memory,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        deviceId: deviceId,
      );

      return await compute(_processVitalDataInIsolate, rawData);
    } on ValidationException catch (e) {
      throw PlatformChannelException(
        message: 'Invalid vital value from platform: ${e.message}',
      );
    } on flutter_services.PlatformException catch (e) {
      throw PlatformChannelException(
        message: 'Failed to get device vitals: ${e.message}',
        code: int.tryParse(e.code),
      );
    } catch (e) {
      throw PlatformChannelException(
        message: 'Unexpected error getting device vitals: $e',
      );
    }
  }

  @override
  Stream<VitalModel> watchVitals() {
    late StreamController<VitalModel> controller;
    Timer? timer;

    controller = StreamController<VitalModel>(
      onListen: () {
        timer = Timer.periodic(const Duration(seconds: 5), (_) async {
          try {
            final vital = await getDeviceVitals();
            if (!controller.isClosed) {
              controller.add(vital);
            }
          } catch (e) {
            if (!controller.isClosed) {
              controller.addError(e);
            }
          }
        });

        getDeviceVitals().then((vital) {
          if (!controller.isClosed) {
            controller.add(vital);
          }
        }).catchError((e) {
          if (!controller.isClosed) {
            controller.addError(e);
          }
        });
      },
      onCancel: () {
        timer?.cancel();
      },
    );

    return controller.stream;
  }
}
