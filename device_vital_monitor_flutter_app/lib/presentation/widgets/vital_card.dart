import 'package:flutter/material.dart';
import '../../domain/entities/vital.dart';
import '../../domain/services/vital_validation_service.dart';

/// Reusable card widget for displaying a single vital metric
class VitalCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const VitalCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Icon with colored background
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 32,
                color: color,
              ),
            ),
            const SizedBox(width: 16),
            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full vital display card widget (legacy, kept for compatibility)
class VitalDisplayCard extends StatelessWidget {
  final Vital vital;

  const VitalDisplayCard({super.key, required this.vital});

  @override
  Widget build(BuildContext context) {
    final validationService = VitalValidationService();
    final thermalSeverity = validationService.getThermalSeverity(vital.thermalValue);
    final batterySeverity = validationService.getBatterySeverity(vital.batteryLevel);
    final memorySeverity = validationService.getMemorySeverity(vital.memoryUsage);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Device: ${vital.deviceId}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  _formatTimestamp(vital.timestamp),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildMetricRow(
              context,
              'Thermal State',
              vital.thermalValue.severityLevel,
              _getThermalColor(thermalSeverity),
              Icons.thermostat,
            ),
            const SizedBox(height: 12),
            _buildMetricRow(
              context,
              'Battery',
              vital.batteryLevel.asPercentage,
              _getBatteryColor(batterySeverity),
              Icons.battery_std,
            ),
            const SizedBox(height: 12),
            _buildMetricRow(
              context,
              'Memory Usage',
              vital.memoryUsage.asPercentage,
              _getMemoryColor(memorySeverity),
              Icons.memory,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(
    BuildContext context,
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getThermalColor(ThermalSeverity severity) {
    switch (severity) {
      case ThermalSeverity.nominal:
        return Colors.green;
      case ThermalSeverity.fair:
        return Colors.blue;
      case ThermalSeverity.serious:
        return Colors.orange;
      case ThermalSeverity.critical:
        return Colors.red;
    }
  }

  Color _getBatteryColor(BatterySeverity severity) {
    switch (severity) {
      case BatterySeverity.good:
        return Colors.green;
      case BatterySeverity.normal:
        return Colors.blue;
      case BatterySeverity.low:
        return Colors.orange;
      case BatterySeverity.critical:
        return Colors.red;
    }
  }

  Color _getMemoryColor(MemorySeverity severity) {
    switch (severity) {
      case MemorySeverity.normal:
        return Colors.green;
      case MemorySeverity.moderate:
        return Colors.blue;
      case MemorySeverity.high:
        return Colors.orange;
      case MemorySeverity.critical:
        return Colors.red;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    return '${timestamp.day}/${timestamp.month}/${timestamp.year} '
        '${timestamp.hour.toString().padLeft(2, '0')}:'
        '${timestamp.minute.toString().padLeft(2, '0')}';
  }
}
