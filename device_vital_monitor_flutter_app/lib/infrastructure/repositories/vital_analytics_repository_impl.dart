import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/either.dart';
import '../../domain/repositories/vital_repository.dart';
import '../data_sources/vital_analytics_remote_data_source.dart';

/// Implementation of VitalAnalyticsRepository
class VitalAnalyticsRepositoryImpl implements VitalAnalyticsRepository {
  final VitalAnalyticsRemoteDataSource _remoteDataSource;

  VitalAnalyticsRepositoryImpl({
    required VitalAnalyticsRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, VitalAnalyticsSummary>> getAnalyticsSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final summary = await _remoteDataSource.getAnalyticsSummary(
        startDate: startDate,
        endDate: endDate,
      );
      return Right(summary);
    } on NetworkException catch (e) {
      return Left(NetworkFailure.unknown(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error fetching analytics summary: $e'));
    }
  }
}
