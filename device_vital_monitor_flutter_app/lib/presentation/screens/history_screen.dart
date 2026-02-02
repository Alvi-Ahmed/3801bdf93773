import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../application/providers/vital_providers.dart';
import '../../domain/entities/vital.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late final DateTime _startDate;
  late final DateTime _endDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = now.subtract(const Duration(days: 30));
    _endDate = now;
  }

  @override
  Widget build(BuildContext context) {
    final vitalsAsync = ref.watch(vitalsInRangeProvider);
    final analyticsAsync = ref.watch(analyticsSummaryProvider((startDate: _startDate, endDate: _endDate)));
    
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Health History',
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE5E7EB)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.arrow_back, size: 18, color: Color(0xFF111827)),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton.icon(
              onPressed: () {
                ref.invalidate(vitalsInRangeProvider);
                ref.invalidate(analyticsSummaryProvider);
              },
              icon: const Text('🔄', style: TextStyle(fontSize: 13)),
              label: const Text(
                'Refresh',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6B7280),
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                  side: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(vitalsInRangeProvider);
          ref.invalidate(analyticsSummaryProvider);
        },
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    analyticsAsync.when(
                      data: (summary) => _buildAnalyticsSummary(summary),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, _) => _buildErrorCard('Analytics', error.toString()),
                    ),
                    
                    const SizedBox(height: 14),
                    
                    vitalsAsync.when(
                      data: (vitals) => _buildHistoricalData(vitals),
                      loading: () => const Column(
                        children: [
                          SizedBox(height: 40),
                          Center(child: CircularProgressIndicator()),
                          SizedBox(height: 16),
                          Text('Loading historical logs...', style: TextStyle(color: Colors.grey)),
                          SizedBox(height: 40),
                        ],
                      ),
                      error: (error, _) => _buildErrorCard('Historical Data', error.toString()),
                    ),
                  ],
                ),
              ),
            ),
           
          ],
        ),
      ),
    );
  }
  

  Widget _buildAnalyticsSummary(summary) {
    final healthStatus = summary.overallHealthScore >= 80 ? 'Stable' : 
                         summary.overallHealthScore >= 60 ? 'Fair' : 'Critical';
    final statusColor = summary.overallHealthScore >= 80 ? const Color(0xFF16A34A) : 
                        summary.overallHealthScore >= 60 ? const Color(0xFFD97706) : const Color(0xFFDC2626);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Health trends (last 30 days)',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  healthStatus,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _buildMetricCard(
                '${summary.batteryAnalytics.averageLevel.toStringAsFixed(0)}%',
                'Avg Battery',
                summary.batteryAnalytics.averageLevel > 80,
              ),
              _buildMetricCard(
                _getThermalLabel(summary.thermalAnalytics.averageValue),
                'Avg Thermal',
                summary.thermalAnalytics.averageValue < 2,
              ),
              _buildMetricCard(
                '${(summary.memoryAnalytics.averageUsage / 2048 * 100).toStringAsFixed(0)}%',
                'Avg Memory',
                summary.memoryAnalytics.averageUsage < 1500,
              ),
              _buildMetricCard(
                '${summary.overallHealthScore.toStringAsFixed(0)}%',
                'Health Score',
                summary.overallHealthScore > 75,
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildMetricCard(String value, String label, bool isGood) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB).withOpacity(0.5)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isGood ? '↗️ Good' : '↘️ Monitor',
            style: TextStyle(
              fontSize: 11,
              color: isGood ? const Color(0xFF16A34A) : const Color(0xFFD97706),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildHistoricalData(List<Vital> vitals) {
    if (vitals.isEmpty) {
      return _buildEmptyState();
    }
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFE5E7EB)),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent logs',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
                Text(
                  '${vitals.length} logs',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 400),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              itemCount: vitals.length > 20 ? 20 : vitals.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                color: Color(0xFFF3F4F6),
                indent: 58,
              ),
              itemBuilder: (context, index) {
                return _buildVitalLogCard(vitals[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildVitalLogCard(Vital vital) {
    final healthColor = _getHealthColor(vital);
    final healthIcon = _getHealthIcon(vital);
    final healthText = _getHealthText(vital);
    
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: healthColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                healthIcon,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('h:mm a, MMM d').format(vital.timestamp),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  healthText,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    _buildDetailTag('Battery ${vital.batteryLevel.value}%'),
                    _buildDetailTag('Thermal: ${_getThermalLabel(vital.thermalValue.value.toDouble())}'),
                    _buildDetailTag('Memory ${vital.memoryUsage.value.toStringAsFixed(0)} MB'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDetailTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF6B7280),
        ),
      ),
    );
  }
  
  String _getHealthText(Vital vital) {
    if (vital.batteryLevel.value < 20 || vital.thermalValue.value >= 3 || vital.memoryUsage.value > 1800) {
      return 'Critical alert detected';
    } else if (vital.batteryLevel.value < 50 || vital.thermalValue.value >= 2 || vital.memoryUsage.value > 1500) {
      return 'Warning: Check metrics';
    }
    return 'All systems healthy';
  }
  
  IconData _getHealthIcon(Vital vital) {
    if (vital.batteryLevel.value < 20 || vital.thermalValue.value >= 3 || vital.memoryUsage.value > 1800) {
      return Icons.close;
    } else if (vital.batteryLevel.value < 50 || vital.thermalValue.value >= 2 || vital.memoryUsage.value > 1500) {
      return Icons.warning;
    }
    return Icons.check;
  }
  
  Color _getHealthColor(Vital vital) {
    if (vital.batteryLevel.value < 20 || vital.thermalValue.value >= 3 || vital.memoryUsage.value > 1800) {
      return const Color(0xFFDC2626);
    } else if (vital.batteryLevel.value < 50 || vital.thermalValue.value >= 2 || vital.memoryUsage.value > 1500) {
      return const Color(0xFFD97706);
    }
    return const Color(0xFF16A34A);
  }
  
  String _getThermalLabel(double value) {
    if (value >= 3) return 'Critical';
    if (value >= 2) return 'Hot';
    if (value >= 1) return 'Warm';
    return 'Normal';
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: const Text('📋', style: TextStyle(fontSize: 48)),
            ),
            const SizedBox(height: 24),
            const Text(
              'No historical data available',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Device vitals will appear here once logged',
              style: TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildErrorCard(String title, String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 8),
              Text(
                '$title Error',
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(
              color: Colors.red[700],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
