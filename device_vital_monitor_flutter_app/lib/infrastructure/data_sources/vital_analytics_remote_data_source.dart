import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/repositories/vital_repository.dart';
import '../models/vital_analytics_summary_model.dart';
import 'base_remote_data_source.dart';

/// Remote data source for fetching analytics data from backend
abstract class VitalAnalyticsRemoteDataSource {
  Future<VitalAnalyticsSummary> getAnalyticsSummary({
    required DateTime startDate,
    required DateTime endDate,
    String? deviceId,
  });
}

class VitalAnalyticsRemoteDataSourceImpl extends BaseRemoteDataSource
    implements VitalAnalyticsRemoteDataSource {
  final http.Client client;
  final Duration timeout;

  VitalAnalyticsRemoteDataSourceImpl({
    required this.client,
    this.timeout = const Duration(seconds: 30),
  });

  @override
  Future<VitalAnalyticsSummary> getAnalyticsSummary({
    required DateTime startDate,
    required DateTime endDate,
    String? deviceId,
  }) async {
    final data = await _fetchAnalyticsData(startDate, endDate, deviceId: deviceId);
    
    final model = VitalAnalyticsSummaryModel.fromJson(data);
    return model.toDomain();
  }

  /// Shared method to fetch analytics data from the API (called once per request)
  Future<Map<String, dynamic>> _fetchAnalyticsData(
    DateTime startDate,
    DateTime endDate, {
    String? deviceId,
  }) async {
    try {
      final queryParams = {
        'start': startDate.toIso8601String(),
        'end': endDate.toIso8601String(),
      };
      
      if (deviceId != null) {
        queryParams['deviceId'] = deviceId;
      }
      
      final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.analyticsEndpoint}')
          .replace(queryParameters: queryParams);

      final response = await client
          .get(uri, headers: ApiConstants.defaultHeaders)
          .timeout(timeout);

      handleResponse(response);

      final body = response.body;
      if (body.isEmpty) {
        throw const ServerException(message: 'Empty response from analytics endpoint');
      }

      final data = jsonDecode(body);
      if (data == null) {
        throw const ServerException(message: 'Null response from analytics endpoint');
      }

      return data as Map<String, dynamic>;
    } on TimeoutException {
      throw const NetworkException(
        message: 'Request timed out while fetching analytics data',
      );
    } on http.ClientException catch (e) {
      throw NetworkException(
        message: 'Network error while fetching analytics data: ${e.message}',
      );
    } catch (e) {
      throw ServerException(
        message: 'Unexpected error fetching analytics data: $e',
      );
    }
  }
}
