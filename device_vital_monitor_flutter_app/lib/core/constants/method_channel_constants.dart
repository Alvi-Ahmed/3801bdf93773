/// Method channel constants for platform-specific communication
class MethodChannelConstants {
  // Channel name
  static const String vitalMonitorChannel = 'com.example.device_vital_monitor/vitals';
  
  // Method names
  static const String getDeviceVitals = 'getDeviceVitals';
  static const String getThermalState = 'getThermalState';
  static const String getBatteryLevel = 'getBatteryLevel';
  static const String getMemoryUsage = 'getMemoryUsage';
}
