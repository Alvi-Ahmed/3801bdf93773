import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../domain/repositories/vital_repository.dart';
import '../infrastructure/data_sources/vital_analytics_remote_data_source.dart';
import '../infrastructure/data_sources/vital_history_remote_data_source.dart';
import '../infrastructure/data_sources/vital_logging_remote_data_source.dart';
import '../infrastructure/data_sources/vital_platform_data_source.dart';
import '../infrastructure/repositories/vital_analytics_repository_impl.dart';
import '../infrastructure/repositories/vital_history_repository_impl.dart';
import '../infrastructure/repositories/vital_logging_repository_impl.dart';
import '../infrastructure/repositories/vital_repository_impl.dart';

/// Provides a singleton HTTP client for all remote data sources
final httpClientProvider = Provider<http.Client>((ref) {
  ref.onDispose(() => ref.state.close());
  return http.Client();
});

/// Provides access to native platform MethodChannel for device vitals
final vitalPlatformDataSourceProvider = Provider<VitalPlatformDataSource>((ref) {
  return VitalPlatformDataSourceImpl();
});

/// REST API data source for logging vitals to backend
final vitalLoggingRemoteDataSourceProvider =
    Provider<VitalLoggingRemoteDataSource>((ref) {
  return VitalLoggingRemoteDataSourceImpl(
    client: ref.watch(httpClientProvider),
  );
});

/// REST API data source for fetching historical vitals from backend
final vitalHistoryRemoteDataSourceProvider =
    Provider<VitalHistoryRemoteDataSource>((ref) {
  return VitalHistoryRemoteDataSourceImpl(
    client: ref.watch(httpClientProvider),
  );
});

/// REST API data source for fetching analytics data from backend
final vitalAnalyticsRemoteDataSourceProvider =
    Provider<VitalAnalyticsRemoteDataSource>((ref) {
  return VitalAnalyticsRemoteDataSourceImpl(
    client: ref.watch(httpClientProvider),
  );
});

/// Domain repository for native platform vital operations
final deviceVitalRepositoryProvider = Provider<DeviceVitalRepository>((ref) {
  return DeviceVitalRepositoryImpl(
    platformDataSource: ref.watch(vitalPlatformDataSourceProvider),
  );
});

/// Domain repository for backend logging operations
final vitalLoggingRepositoryProvider = Provider<VitalLoggingRepository>((ref) {
  return VitalLoggingRepositoryImpl(
    remoteDataSource: ref.watch(vitalLoggingRemoteDataSourceProvider),
  );
});

/// Domain repository for historical data operations
final vitalHistoryRepositoryProvider = Provider<VitalHistoryRepository>((ref) {
  return VitalHistoryRepositoryImpl(
    remoteDataSource: ref.watch(vitalHistoryRemoteDataSourceProvider),
  );
});

/// Domain repository for analytics and insights operations
final vitalAnalyticsRepositoryProvider =
    Provider<VitalAnalyticsRepository>((ref) {
  return VitalAnalyticsRepositoryImpl(
    remoteDataSource: ref.watch(vitalAnalyticsRemoteDataSourceProvider),
  );
});
