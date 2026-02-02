import 'dart:async';
import 'dart:convert';
import 'package:workmanager/workmanager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../infrastructure/repositories/vital_logging_repository_impl.dart';
import '../../infrastructure/data_sources/vital_logging_remote_data_source.dart';
import 'vital_logging_service.dart';

/// Background task callback - reads cached vitals from SharedPreferences and sends to backend
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      print('Background task started: $task');
      
      // Read cached vitals from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final cachedVitalsJson = prefs.getString('cached_vitals');
      
      if (cachedVitalsJson == null) {
        print('No cached vitals found, skipping background log');
        return true;
      }
      
      final cachedVitals = json.decode(cachedVitalsJson) as Map<String, dynamic>;
      
      // Create HTTP client and data source
      final httpClient = http.Client();
      final loggingDataSource = VitalLoggingRemoteDataSourceImpl(client: httpClient);
      final loggingRepository = VitalLoggingRepositoryImpl(remoteDataSource: loggingDataSource);
      
      // Send cached vitals to backend
      final result = await loggingRepository.logVitals(
        deviceId: cachedVitals['deviceId'] as String,
        thermalValue: cachedVitals['thermalValue'] as int,
        batteryLevel: cachedVitals['batteryLevel'] as int,
        memoryUsage: cachedVitals['memoryUsage'] as int,
      );
      
      return result.fold(
        (failure) {
          print('Background vital logging failed: ${failure.message}');
          return false; // Retry on next run
        },
        (_) {
          print('Background vital logging successful');
          return true;
        },
      );
    } catch (e) {
      print('Background task error: $e');
      return false;
    }
  });
}

/// Service for managing foreground and background vital logging
class BackgroundLoggingService {
  static const String _taskName = 'vital_logging_task';
  static const String _uniqueName = 'vital_logger';
  
  final VitalLoggingService _loggingService;
  Timer? _foregroundTimer;

  BackgroundLoggingService(this._loggingService);

  /// Initialize WorkManager for background tasks
  Future<void> initialize() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );
  }

  /// Start periodic vital logging (1 min foreground + 15 min background)
  Future<void> startPeriodicLogging() async {
    _startForegroundTimer();
    
    // Register WorkManager for background (minimum 15 minutes on Android)
    await Workmanager().registerPeriodicTask(
      _uniqueName,
      _taskName,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
    );
    
    print('Vital logging started (15 min foreground, 15 min background)');
  }
  
  /// Start timer for logging while app is in foreground
  void _startForegroundTimer() {
    _foregroundTimer?.cancel();
    
    // Trigger immediate first log
    _logVitals();
    
    // Then log every 15 minutes
    _foregroundTimer = Timer.periodic(const Duration(minutes: 15), (timer) async {
      _logVitals();
    });
  }
  
  /// Log vitals to backend and cache for background use
  Future<void> _logVitals() async {
    print('Foreground logging triggered at ${DateTime.now()}');
    try {
      // Get current vitals first
      final vitalsResult = await _loggingService.deviceVitalRepository.getCurrentVitals();
      
      await vitalsResult.fold(
        (failure) async {
          print('Failed to get vitals: ${failure.message}');
        },
        (vital) async {
          // Cache vitals for background task
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('cached_vitals', json.encode({
            'deviceId': vital.deviceId,
            'thermalValue': vital.thermalValue.value,
            'batteryLevel': vital.batteryLevel.value,
            'memoryUsage': vital.memoryUsage.value,
          }));
          
          // Log to backend
          final result = await _loggingService.logCurrentVitals();
          result.fold(
            (failure) => print('Foreground logging failed: ${failure.message}'),
            (_) => print('Foreground logging successful'),
          );
        },
      );
    } catch (e) {
      print('Foreground logging error: $e');
    }
  }
  
  /// Get the foreground timer for manual triggering
  Timer? get foregroundTimer => _foregroundTimer;

  /// Pause foreground logging (when app goes to background)
  void pauseForegroundLogging() {
    _foregroundTimer?.cancel();
    _foregroundTimer = null;
    print('Foreground logging paused (app in background)');
  }
  
  /// Resume foreground logging (when app comes to foreground)
  void resumeForegroundLogging() {
    if (_foregroundTimer == null) {
      _startForegroundTimer();
      print('Foreground logging resumed (app in foreground)');
    }
  }

  /// Stop periodic vital logging
  Future<void> stopPeriodicLogging() async {
    _foregroundTimer?.cancel();
    _foregroundTimer = null;
    await Workmanager().cancelByUniqueName(_uniqueName);
    print('Vital logging stopped (foreground and background)');
  }

  /// Manually trigger immediate logging (for testing)
  Future<void> triggerImmediateLogging() async {
    await _logVitals();
    print('Immediate vital logging triggered');
  }
}
