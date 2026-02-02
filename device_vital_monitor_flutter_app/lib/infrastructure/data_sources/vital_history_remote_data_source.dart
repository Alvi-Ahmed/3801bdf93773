import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../../core/errors/exceptions.dart';
import '../models/vital_model.dart';
import 'base_remote_data_source.dart';

/// Remote data source for fetching historical vitals from backend
abstract class VitalHistoryRemoteDataSource {
  Future<List<VitalModel>> getVitalsInRange();
}

class VitalHistoryRemoteDataSourceImpl extends BaseRemoteDataSource
    implements VitalHistoryRemoteDataSource {
  final http.Client client;
  final Duration timeout;

  VitalHistoryRemoteDataSourceImpl({
    required this.client,
    this.timeout = const Duration(seconds: 30),
  });

  @override
  Future<List<VitalModel>> getVitalsInRange({String? deviceId}) async {
    try {
      final queryParams = <String, String>{};
      
      if (deviceId != null) {
        queryParams['deviceId'] = deviceId;
      }
      
      final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.vitalsEndpoint}')
          .replace(queryParameters: queryParams.isEmpty ? null : queryParams);

      final response = await client
          .get(uri, headers: ApiConstants.defaultHeaders)
          .timeout(timeout);

      handleResponse(response);

      final vitalsJson = jsonDecode(response.body) as List<dynamic>;

      return vitalsJson
          .map((json) => VitalModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw const NetworkException(
        message: 'Request timed out while fetching vitals in range',
      );
    } on http.ClientException catch (e) {
      throw NetworkException(
        message: 'Network error while fetching vitals in range: ${e.message}',
      );
    } catch (e) {
      throw ServerException(
        message: 'Unexpected error fetching vitals in range: $e',
      );
    }
  }
}
