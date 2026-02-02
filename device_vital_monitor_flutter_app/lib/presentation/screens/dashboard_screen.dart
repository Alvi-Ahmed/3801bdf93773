import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers/vital_providers.dart';
import '../widgets/vital_card.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

/// Dashboard screen displaying real-time device vitals with auto-updates
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vitalsAsync = ref.watch(vitalsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Vital Monitor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'View History',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HistoryScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withValues(alpha: 0.5),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'LIVE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: vitalsAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading vitals...'),
            ],
          ),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error Loading Vitals',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.invalidate(vitalsStreamProvider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (vital) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: Colors.green.withValues(alpha: 0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Icon(Icons.autorenew, color: Colors.green.shade700, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Auto-updating every 5 seconds',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          _formatDateTime(DateTime.now()),
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                VitalCard(
                  title: 'Thermal State',
                  value: vital.thermalValue.severityLevel,
                  subtitle: 'Level ${vital.thermalValue.value}',
                  icon: Icons.thermostat,
                  color: _getThermalColor(vital.thermalValue.value),
                ),
                const SizedBox(height: 16),

                VitalCard(
                  title: 'Battery Level',
                  value: vital.batteryLevel.asPercentage,
                  subtitle: vital.batteryLevel.status,
                  icon: _getBatteryIcon(vital.batteryLevel.value),
                  color: _getBatteryColor(vital.batteryLevel.value),
                ),
                const SizedBox(height: 16),

                VitalCard(
                  title: 'Memory Usage',
                  value: vital.memoryUsage.asPercentage,
                  subtitle: vital.memoryUsage.status,
                  icon: Icons.memory,
                  color: _getMemoryColor(vital.memoryUsage.value),
                ),
                const SizedBox(height: 32),

                ElevatedButton.icon(
                  onPressed: () => _logCurrentVitals(context, ref),
                  icon: const Icon(Icons.cloud_upload),
                  label: const Text('Log Status'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
                const SizedBox(height: 16),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Device Information',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow('Device ID', vital.deviceId),
                        _buildInfoRow(
                          'Timestamp',
                          _formatDateTime(vital.timestamp),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Logs current vitals to backend and shows feedback
  Future<void> _logCurrentVitals(BuildContext context, WidgetRef ref) async {
    final vitalsAsync = ref.read(vitalsStreamProvider);
    final vital = vitalsAsync.valueOrNull;
    
    if (vital == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No vitals available to log'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            SizedBox(width: 16),
            Text('Logging vitals...'),
          ],
        ),
        duration: Duration(seconds: 30),
      ),
    );

    final loggingService = ref.read(vitalLoggingServiceProvider);
    final result = await loggingService.logCurrentVitals();

    if (context.mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error, color: Colors.white),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text('Failed to log vitals: ${failure.message}'),
                  ),
                ],
              ),
              backgroundColor: Colors.red,
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () => _logCurrentVitals(context, ref),
              ),
            ),
          );
        },
        (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 16),
                  Text('Vitals logged successfully!'),
                ],
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        },
      );
    }
  }

  /// Helper method to build info rows
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  /// Format DateTime to readable string
  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}:'
        '${dateTime.second.toString().padLeft(2, '0')}';
  }

  /// Get color for thermal state
  Color _getThermalColor(int value) {
    switch (value) {
      case 0:
        return Colors.green;
      case 1:
        return Colors.orange;
      case 2:
        return Colors.deepOrange;
      case 3:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Get color for battery level
  Color _getBatteryColor(int value) {
    if (value >= 50) return Colors.green;
    if (value >= 20) return Colors.orange;
    if (value >= 10) return Colors.deepOrange;
    return Colors.red;
  }

  /// Get battery icon based on level
  IconData _getBatteryIcon(int value) {
    if (value >= 90) return Icons.battery_full;
    if (value >= 60) return Icons.battery_5_bar;
    if (value >= 40) return Icons.battery_3_bar;
    if (value >= 20) return Icons.battery_2_bar;
    return Icons.battery_alert;
  }

  /// Get color for memory usage
  Color _getMemoryColor(int value) {
    if (value > 90) return Colors.red;
    if (value > 75) return Colors.deepOrange;
    if (value >= 50) return Colors.orange;
    return Colors.green;
  }
}
