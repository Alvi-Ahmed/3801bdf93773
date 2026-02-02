import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/vital.dart';
import '../models/vital_model.dart';
import 'base_remote_data_source.dart';

/// Remote data source for logging vitals to backend
abstract class VitalLoggingRemoteDataSource {
  Future<void> logVital(Vital vital);
  Future<void> logVitalData({
    required String deviceId,
    required int thermalValue,
    required int batteryLevel,
    required int memoryUsage,
  });
}

class VitalLoggingRemoteDataSourceImpl extends BaseRemoteDataSource
    implements VitalLoggingRemoteDataSource {
  final http.Client client;
  final Duration timeout;

  VitalLoggingRemoteDataSourceImpl({
    required this.client,
    this.timeout = const Duration(seconds: 30),
  });

  @override
  Future<void> logVital(Vital vital) async {
    try {
      final vitalModel = VitalModel.fromEntity(vital);
      final response = await client
          .post(
            Uri.parse('${ApiConstants.baseUrl}${ApiConstants.vitalsEndpoint}'),
            headers: {
              'Content-Type': 'application/json',
              ...ApiConstants.defaultHeaders,
            },
            body: jsonEncode(vitalModel.toJson()),
          )
          .timeout(timeout);

      handleResponse(response);
    } on TimeoutException {
      throw const NetworkException(
        message: 'Request timed out while logging vital',
      );
    } on http.ClientException catch (e) {
      throw NetworkException(
        message: 'Network error while logging vital: ${e.message}',
      );
    } catch (e) {
      throw ServerException(
        message: 'Unexpected error logging vital: $e',
      );
    }
  }

  @override
  Future<void> logVitalData({
    required String deviceId,
    required int thermalValue,
    required int batteryLevel,
    required int memoryUsage,
  }) async {
    try {
      final response = await client
          .post(
            Uri.parse('${ApiConstants.baseUrl}${ApiConstants.vitalsEndpoint}'),
            headers: {
              'Content-Type': 'application/json',
              ...ApiConstants.defaultHeaders,
            },
            body: jsonEncode({
              'device_id': deviceId,
              'thermal_value': thermalValue,
              'battery_level': batteryLevel,
              'memory_usage': memoryUsage,
              'timestamp': DateTime.now().toIso8601String(),
            }),
          )
          .timeout(timeout);

      handleResponse(response);
    } on TimeoutException {
      throw const NetworkException(
        message: 'Request timed out while logging vital',
      );
    } on http.ClientException catch (e) {
      throw NetworkException(
        message: 'Network error while logging vital: ${e.message}',
      );
    } catch (e) {
      throw ServerException(
        message: 'Unexpected error logging vital: $e',
      );
    }
  }
}
